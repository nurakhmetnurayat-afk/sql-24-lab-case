--1. сеанс бағасының деңгейін CASE арқылы анықтау және зал форматымен
--байланыстыруseanstard және zaldar кестелерін біріктіріп, зал атауын, зал форматын, сеанстың басталу уақытын, билет бағасын және CASE арқылы баға категориясын шығар:
select
    z.atauy as zal_atauy,
    z.zal_formaty,
    s.bastalu_uaqyty,
    s.bilet_bagasy,
    case
        when s.bilet_bagasy >= 3000 then 'Қымбат'
        when s.bilet_bagasy between 2000 and 2999 then 'Орташа'
        else 'Арзан'
    end as baga_kategoriiasy
from seanstard s
inner join zaldar z on z.zal_id = s.zal_id
where s.kuii <> 'boldyrylmady'
order by s.bilet_bagasy desc;

--2. Жанрлар бойынша сатылған билеттер статистикасы (GROUP BY және HAVING)janrlar, film_janrlary, filmder, seanstard және biletter кестелерін байланыстырып, әр жанр бойынша:
select
    j.atauy as janr_atauy,
    count(bl.bilet_id) as satylghan_bilet_sany,
    coalesce(sum(bl.songy_baga), 0) as jalpy_tusim
from janrlar j
left join film_janrlary fj on fj.janr_id = j.janr_id
left join filmder f on f.film_id = fj.film_id
left join seanstard s on s.film_id = f.film_id
left join biletter bl on bl.seans_id = s.seans_id
    and bl.bilet_kuii in ('satyldy', 'paidalandy')
group by j.janr_id, j.atauy
having coalesce(sum(bl.songy_baga), 0) > 50000
order by jalpy_tusim desc;

--3. Бірде-бір бронь жасамаған клиенттерді табу (LEFT JOIN + IS NULL)klientter және brondar кестелерін LEFT JOIN арқылы біріктіріп, әлі бірде-бір рет бронь жасамаған клиенттердің klient_id, tolyq_aty, email және bonus_upai бағандарын шығар. Нәтижені klient_id бойынша өсу ретімен сұрыпта.
select
    k.klient_id,
    k.tolyq_aty,
    k.email,
    k.bonus_upai
from klientter k
left join brondar b on b.klient_id = k.klient_id
where b.bron_id is null
order by k.klient_id asc;

--4. Клиенттердің белсенділік деңгейін CASE арқылы бағалауklientter және brondar кестелерін біріктіріп, әр клиент бойынша:
select
    k.tolyq_aty,
    count(b.bron_id) as bron_sany,
    coalesce(sum(b.jalpy_soma) filter (where b.kuii = 'tolendi'), 0) as tolengen_soma,
    case
        when count(b.bron_id) >= 5 then 'Өте белсенді'
        when count(b.bron_id) between 2 and 4 then 'Белсенді'
        else 'Сирек'
    end as belsendilik_kuii
from klientter k
inner join brondar b on b.klient_id = k.klient_id
group by k.klient_id, k.tolyq_aty
having count(b.bron_id) >= 1
order by tolengen_soma desc;

--5. Қызметкерлердің жалақысын лауазымы бойынша UPDATE + CASE арқылы көтеруqyzmetkerler кестесіндегі белсенді (belsendi = true) қызметкерлердің жалақысын (jalakysy) UPDATE және CASE арқылы өзгерт:
update qyzmetkerler
set jalakysy = round(
    case lauazymy
        when 'Kassir' then jalakysy * 1.10
        when 'Tehnik' then jalakysy * 1.08
        when 'Administrator' then jalakysy * 1.05
        when 'Menedjer' then jalakysy * 1.05
        else jalakysy
    end,
    2
)
where belsendi = true;











