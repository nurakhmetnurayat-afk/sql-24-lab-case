-- 1. Filmderdin kassalyq jiuny
select
    f.film_id,
    f.atauy as film_atauy,
    f.jas_shekteui,
    count(bl.bilet_id) as satylghan_bilet_sany,
    sum(bl.songy_baga) as kassalyq_jiyn,
    round(
        100.0 * sum(bl.songy_baga) / nullif(sum(sum(bl.songy_baga)) over (), 0),
        2
    ) as jalpy_tustegi_ules_paiyz
from filmder f
left join seanstard s on s.film_id = f.film_id
left join biletter bl on bl.seans_id = s.seans_id and bl.bilet_kuii in ('satyldy', 'paidalandy')
group by f.film_id, f.atauy, f.jas_shekteui
order by kassalyq_jiyn desc nulls last;

-- 2. Zaldardyn toltyrylu paiyzy
select
    k.atauy as kinoteatr_atauy,
    z.atauy as zal_atauy,
    z.zal_formaty,
    count(distinct s.seans_id) as seans_sany,
    coalesce(sum(z.oryn_sany), 0) as jalpy_oryn_syiymdylyghy,
    count(bl.bilet_id) filter (where bl.bilet_kuii in ('satyldy', 'paidalandy')) as tolen_oryn_sany,
    round(
        100.0 * count(bl.bilet_id) filter (where bl.bilet_kuii in ('satyldy', 'paidalandy'))
        / nullif(sum(z.oryn_sany), 0),
        2
    ) as toltyrylu_paiyzy
from kinoteatrlar k
join zaldar z on z.kinoteatr_id = k.kinoteatr_id
left join seanstard s on s.zal_id = z.zal_id and s.kuii <> 'boldyrylmady'
left join biletter bl on bl.seans_id = s.seans_id
group by k.kinoteatr_id, k.atauy, z.zal_id, z.atauy, z.zal_formaty
order by toltyrylu_paiyzy desc nulls last;

-- 3. En tanymal seans uaqyttary
select
    extract(hour from s.bastalu_uaqyty)::int as seans_saghaty,
    to_char(s.bastalu_uaqyty, 'HH24:00') || ' - ' || lpad((extract(hour from s.bastalu_uaqyty)::int + 1)::text, 2, '0') || ':00' as uaqyt_aralyghy,
    count(distinct s.seans_id) as seans_sany,
    count(bl.bilet_id) filter (where bl.bilet_kuii in ('satyldy', 'paidalandy')) as satylghan_bilet_sany,
    coalesce(sum(bl.songy_baga) filter (where bl.bilet_kuii in ('satyldy', 'paidalandy')), 0) as tusim
from seanstard s
left join biletter bl on bl.seans_id = s.seans_id
where s.kuii <> 'boldyrylmady'
group by extract(hour from s.bastalu_uaqyty), to_char(s.bastalu_uaqyty, 'HH24:00')
order by satylghan_bilet_sany desc, seans_saghaty asc;

-- 1. Jana seans quru
insert into seanstard (film_id, zal_id, qurastyrgan_qyzmetker, bastalu_uaqyty, ayaqtalu_uaqyty, bilet_bagasy, kuii)
values (
    1,
    1,
    1,
    timestamp '2026-11-26 19:00:00',
    timestamp '2026-11-26 21:15:00',
    2400.00,
    'josparlanghan'
);

-- 2. Belgili bir seansta bos oryndardy tabu (mysaly, seans_id = 1)
select
    o.oryn_id,
    o.qatar_nomeri,
    o.oryn_nomeri,
    o.oryn_sanaty,
    o.baga_koeffisienti
from oryndar o
join zaldar z on z.zal_id = o.zal_id
join seanstard s on s.zal_id = z.zal_id
where s.seans_id = 1
  and not exists (
      select 1
      from biletter bl
      where bl.seans_id = s.seans_id
        and bl.oryn_id = o.oryn_id
        and bl.bilet_kuii in ('brondalghan', 'satyldy', 'paidalandy')
  )
order by o.qatar_nomeri, o.oryn_nomeri;

-- 3. Oryndardy tandau, jenildik qoldanu jane brondau tranzaksiiasy
begin;

with jana_bron as (
    insert into brondar (
        bron_kody, klient_id, seans_id, jenildik_id, qyzmet_korsetken_id,
        kuii, aralyq_soma, jenildik_soma, jalpy_soma, brondalghan_uaqyty, bitu_uaqyty
    )
    values (
        'BR-TEST-9001', 1, 1, 1, 1,
        'brondalghan', 0, 0, 0, current_timestamp, current_timestamp + interval '15 minutes'
    )
    returning bron_id, seans_id, jenildik_id
),
jana_biletter as (
    insert into biletter (bron_id, seans_id, oryn_id, bilet_turi_id, songy_baga, bilet_kuii)
    select
        jb.bron_id,
        jb.seans_id,
        tandau.oryn_id,
        tandau.bilet_turi_id,
        round(s.bilet_bagasy * o.baga_koeffisienti * bt.baga_koeffisienti, 2),
        'brondalghan'
    from jana_bron jb
    join seanstard s on s.seans_id = jb.seans_id
    cross join (
        values (1, 1), (2, 2) -- (oryn_id, bilet_turi_id): 1=eresek, 2=student
    ) as tandau(oryn_id, bilet_turi_id)
    join oryndar o on o.oryn_id = tandau.oryn_id
    join bilet_turleri bt on bt.bilet_turi_id = tandau.bilet_turi_id
    returning bron_id, songy_baga
),
eseptelgen_soma as (
    select
        b.bron_id,
        coalesce(sum(jbl.songy_baga), 0) as aralyq,
        case
            when j.jenildik_id is null then 0
            when j.jenildik_turi = 'paiyz' then round(coalesce(sum(jbl.songy_baga), 0) * j.molsheri / 100.0, 2)
            else least(coalesce(sum(jbl.songy_baga), 0), j.molsheri)
        end as jenildik
    from brondar b
    join jana_biletter jbl on jbl.bron_id = b.bron_id
    left join jenildikter j on j.jenildik_id = b.jenildik_id
        and j.belsendi = true
        and current_date between j.bastalu_kuni and j.ayaqtalu_kuni
    where b.bron_id = (select bron_id from jana_bron)
    group by b.bron_id, j.jenildik_id, j.jenildik_turi, j.molsheri
)
update brondar b
set aralyq_soma = es.aralyq,
    jenildik_soma = es.jenildik,
    jalpy_soma = greatest(es.aralyq - es.jenildik, 0)
from eseptelgen_soma es
where b.bron_id = es.bron_id;

commit;

-- 4. Toiem jasau jane biletti satu ('satyldy') kuiine auystyru
begin;

insert into tolemder (bron_id, tolem_adisi, soma, kuii, tranzaksiia_nomeri, tolengen_uaqyty)
select
    b.bron_id,
    'kaspi_qr',
    b.jalpy_soma,
    'tolendi',
    'TXN-' || b.bron_kody,
    current_timestamp
from brondar b
where b.bron_kody = 'BR-TEST-9001'
  and b.kuii = 'brondalghan';

update brondar
set kuii = 'tolendi'
where bron_kody = 'BR-TEST-9001'
  and kuii = 'brondalghan';

update biletter bl
set bilet_kuii = 'satyldy'
from brondar b
where bl.bron_id = b.bron_id
  and b.bron_kody = 'BR-TEST-9001';

commit;