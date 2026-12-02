insert into kinoteatrlar (atauy, qalasy, mekenjai, telefon) values
('Kinoplex Esentai', 'Almaty', 'Al-Farabi dangyly, 77/8', '+7 727 300 10 01'),
('Kinoplex Mega Park', 'Almaty', 'Seifullin dangyly, 483', '+7 727 300 10 02'),
('Kinoplex Keruen', 'Astana', 'Dostyq koshesi, 9', '+7 717 200 20 01'),
('Kinoplex Shymkent Plaza', 'Shymkent', 'Tauke han dangyly, 7', '+7 725 200 30 01');

insert into janrlar (atauy, sipattamasy) values
('Ekshen', 'Dinamikalyq jane oqighagha bai filmder'),
('Drama', 'Teren psihologiyalyq jane omirlik siujetter'),
('Komediia', 'Konil koteretin jane iumorlyq tuynndylar'),
('Fantastika', 'Gylymi jane futuristik alemdar'),
('Triller', 'Shielenisti jane kutpegen burylystary bar filmder'),
('Animasiia', 'Otbasylyq jane balaqailargha arnalghan multfilmder'),
('Tarihi', 'Tarihi oqighalar men tulghalar turaly'),
('Shytyrman oqigha', 'Saiyahat jane qauip-qaterge toly oqighalar');

insert into bilet_turleri (kody, atauy, baga_koeffisienti) values
('ERESEK', 'Eresek', 1.00),
('STUDENT', 'Student', 0.80),
('BALAQAI', 'Balaqai (6-12 jas)', 0.65),
('ZEINETKER', 'Zeinetker', 0.75);

insert into jenildikter (kody, atauy, jenildik_turi, molsheri, bastalu_kuni, ayaqtalu_kuni, belsendi) values
('PREMIERA10', 'Premiera aptalyghy 10% jenildik', 'paiyz', 10.00, '2026-01-01', '2026-12-31', true),
('STUDENT15', 'Studenttik aptalyq -15%', 'paiyz', 15.00, '2026-01-01', '2026-12-31', true),
('OTBASY500', 'Otbasylyq brongha 500 tg', 'belgilengen', 500.00, '2026-01-01', '2026-12-31', true),
('VIP20', 'VIP zalgha 20% jenildik', 'paiyz', 20.00, '2026-01-01', '2026-12-31', true),
('TANGY300', 'Tanghy seansqa 300 tg', 'belgilengen', 300.00, '2026-01-01', '2026-12-31', true);

insert into filmder (atauy, tupdama_atauy, uzaktygy_minut, jas_shekteui, shygarylym_kuni, rejisseri, baza_bagasy) values
('Dala tynysy', 'Breath of the Steppe', 132, '12+', '2026-09-15', 'A. Sataev', 2200.00),
('Galaktika shegi', 'Edge of the Galaxy', 148, '12+', '2026-10-01', 'D. Vilnev', 2500.00),
('Kolenkedegi iz', 'Trace in the Shadow', 118, '16+', '2026-10-10', 'K. Nolan', 2300.00),
('Kulki terapiiasy', 'Comedy Therapy', 102, '16+', '2026-10-18', 'N. Qurmanbekov', 2000.00),
('Siqyrly orman', 'Enchanted Forest', 96, '6+', '2026-10-22', 'P. Dokter', 1900.00),
('Uly Jibek joly', 'Great Silk Road', 155, '12+', '2026-11-01', 'R. Abdirashev', 2400.00),
('Tungi ekspress', 'Night Express', 112, '16+', '2026-11-05', 'D. Fincher', 2200.00),
('Aspan qalasy', 'City in the Sky', 127, '12+', '2026-11-08', 'M. Sinkai', 2300.00),
('Keshki kezdesu', 'Evening Rendezvous', 108, '16+', '2026-11-10', 'G. Gervig', 2100.00),
('Temir qamal', 'Iron Fortress', 138, '18+', '2026-11-12', 'Dj. Miller', 2400.00),
('Dostar alemi', 'World of Friends', 94, '0+', '2026-11-14', 'B. Berd', 1800.00),
('Songhy missiia', 'Final Mission', 141, '16+', '2026-11-16', 'K. Makkuorri', 2500.00);

insert into film_janrlary (film_id, janr_id, negizgi_janr)
select f.film_id, j.janr_id, (row_number() over (partition by f.film_id order by j.janr_id) = 1)
from filmder f
cross join lateral (
    select janr_id
    from janrlar
    order by ((f.film_id * 3 + janr_id) % 8)
    limit 2
) j;

insert into zaldar (kinoteatr_id, atauy, zal_formaty, oryn_sany)
select
    k.kinoteatr_id,
    'Zal #' || z_san,
    case z_san
        when 1 then '2D'
        when 2 then 'IMAX'
        else 'VIP'
    end,
    case z_san
        when 1 then 80
        when 2 then 100
        else 40
    end
from kinoteatrlar k
cross join generate_series(1, 3) as z_san;

insert into oryndar (zal_id, qatar_nomeri, oryn_nomeri, oryn_sanaty, baga_koeffisienti)
select
    z.zal_id,
    q_san,
    o_san,
    case
        when z.zal_formaty = 'VIP' then 'vip'
        when q_san >= 4 then 'komfort'
        else 'standart'
    end,
    case
        when z.zal_formaty = 'VIP' then 1.50
        when q_san >= 4 then 1.20
        else 1.00
    end
from zaldar z
cross join generate_series(1, 5) as q_san
cross join generate_series(1, 10) as o_san;

update zaldar z
set oryn_sany = (select count(*) from oryndar o where o.zal_id = z.zal_id);

insert into qyzmetkerler (kinoteatr_id, tolyq_aty, lauazymy, email, telefon, jumyska_kirgen_kuni, jalakysy)
select
    ((i - 1) % 4) + 1,
    'Qyzmetker ' || i || ' ' || (array['Nurlanov','Sarsenov','Omarov','Tolegenov','Ahmetov'])[((i - 1) % 5) + 1],
    (array['Kassir','Kassir','Menedjer','Administrator','Tehnik'])[((i - 1) % 5) + 1],
    'emp' || i || '@kinoplex.kz',
    '+7 701 500 ' || lpad((1000 + i)::text, 4, '0'),
    date '2024-01-10' + (i * 15),
    case ((i - 1) % 5)
        when 0 then 220000.00
        when 1 then 220000.00
        when 2 then 380000.00
        when 3 then 320000.00
        else 290000.00
    end
from generate_series(1, 30) as i;

insert into klientter (tolyq_aty, email, telefon, tugan_kuni, bonus_upai, tirkelgen_uaqyty)
select
    (array['Aidos','Arujan','Daniiar','Madina','Ernar','Alina','Sanjar','Dinara','Bekzat','Asel'])[((i - 1) % 10) + 1]
    || ' ' ||
    (array['Serikuly','Maratqyzy','Talghatuly','Bolatqyzy','Qanatuly','Erlanqyzy'])[((i - 1) % 6) + 1],
    'klient' || i || '@mail.kz',
    '+7 707 800 ' || lpad((1000 + i)::text, 4, '0'),
    date '1988-01-01' + ((i * 47) % 5000),
    (i * 50) % 2500,
    timestamp '2026-08-01 10:00:00' + (i || ' hours')::interval
from generate_series(1, 180) as i;

insert into seanstard (film_id, zal_id, qurastyrgan_qyzmetker, bastalu_uaqyty, ayaqtalu_uaqyty, bilet_bagasy, kuii)
select
    ((i - 1) % 12) + 1,
    ((i - 1) % 12) + 1,
    ((i - 1) % 30) + 1,
    timestamp '2026-11-01 10:00:00'
        + ((i / 4) || ' days')::interval
        + ((array[10, 13, 16, 19, 21, 23])[((i - 1) % 6) + 1] || ' hours')::interval,
    timestamp '2026-11-01 10:00:00'
        + ((i / 4) || ' days')::interval
        + ((array[10, 13, 16, 19, 21, 23])[((i - 1) % 6) + 1] || ' hours')::interval
        + interval '2 hours 10 minutes',
    f.baza_bagasy + (((i % 4) * 200))::numeric(10,2),
    case when i <= 90 then 'ayaqtaldy' else 'josparlanghan' end
from generate_series(1, 120) as i
join filmder f on f.film_id = ((i - 1) % 12) + 1;

insert into brondar (
    bron_kody, klient_id, seans_id, jenildik_id, qyzmet_korsetken_id,
    kuii, aralyq_soma, jenildik_soma, jalpy_soma, brondalghan_uaqyty, bitu_uaqyty
)
select
    'BR-2026-' || lpad(i::text, 5, '0'),
    ((i * 7) % 180) + 1,
    ((i * 3) % 120) + 1,
    case when i % 3 = 0 then ((i % 5) + 1) else null end,
    ((i * 5) % 30) + 1,
    case
        when i % 10 = 0 then 'boldyrylmady'
        when i % 15 = 0 then 'brondalghan'
        else 'tolendi'
    end,
    0, 0, 0,
    timestamp '2026-11-01 09:00:00' + (i || ' hours')::interval,
    timestamp '2026-11-01 09:15:00' + (i || ' hours')::interval
from generate_series(1, 450) as i;

insert into biletter (bron_id, seans_id, oryn_id, bilet_turi_id, songy_baga, bilet_kuii)
select
    b.bron_id,
    b.seans_id,
    o.oryn_id,
    ((b.bron_id + qadam) % 4) + 1,
    round(s.bilet_bagasy * o.baga_koeffisienti * bt.baga_koeffisienti, 2),
    case b.kuii
        when 'tolendi' then case when s.kuii = 'ayaqtaldy' then 'paidalandy' else 'satyldy' end
        when 'brondalghan' then 'brondalghan'
        else 'qaitaryldy'
    end
from brondar b
join seanstard s on s.seans_id = b.seans_id
cross join generate_series(1, 2) as qadam
join lateral (
    select oy.oryn_id, oy.baga_koeffisienti
    from oryndar oy
    where oy.zal_id = s.zal_id
    order by ((b.bron_id * 11 + qadam * 7 + oy.oryn_id) % 50)
    limit 1
) o on true
join bilet_turleri bt on bt.bilet_turi_id = (((b.bron_id + qadam) % 4) + 1)
on conflict do nothing;

with bilet_esepteu as (
    select
        b.bron_id,
        coalesce(sum(bl.songy_baga), 0) as aralyq,
        case
            when j.jenildik_id is null then 0
            when j.jenildik_turi = 'paiyz' then round(coalesce(sum(bl.songy_baga), 0) * j.molsheri / 100.0, 2)
            else least(coalesce(sum(bl.songy_baga), 0), j.molsheri)
        end as jenildik
    from brondar b
    left join biletter bl on bl.bron_id = b.bron_id and bl.bilet_kuii <> 'qaitaryldy'
    left join jenildikter j on j.jenildik_id = b.jenildik_id
    group by b.bron_id, j.jenildik_id, j.jenildik_turi, j.molsheri
)
update brondar b
set aralyq_soma = be.aralyq,
    jenildik_soma = be.jenildik,
    jalpy_soma = greatest(be.aralyq - be.jenildik, 0)
from bilet_esepteu be
where b.bron_id = be.bron_id;

insert into tolemder (bron_id, tolem_adisi, soma, kuii, tranzaksiia_nomeri, tolengen_uaqyty)
select
    b.bron_id,
    (array['kaspi_qr', 'karta', 'apple_pay', 'qolma_qol', 'bonus'])[(b.bron_id % 5) + 1],
    greatest(b.jalpy_soma, 100.00),
    case b.kuii
        when 'tolendi' then 'tolendi'
        when 'boldyrylmady' then 'qaitaryldy'
        else 'kutilude'
    end,
    'TXN-' || b.bron_kody,
    case when b.kuii in ('tolendi', 'boldyrylmady') then b.brondalghan_uaqyty + interval '3 minutes' else null end
from brondar b;