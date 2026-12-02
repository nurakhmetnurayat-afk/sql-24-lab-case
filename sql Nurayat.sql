--1
select product_name, price, stock, price * 1.12 as new_price
from products
where price between 100000 and 700000 and rating > 4.0
order by price desc
limit 15;

--2
select *,
  case 
    when price >= 500000 then 'Қымбат'
    when price between 200000 and 499999 then 'Орташа'
    else 'Арзан'
  end as price_category
from products
where rating > 3.5
order by price asc;

--3
select full_name, city
from customers
where city in ('Алматы', 'Астана', 'Шымкент') and full_name like 'A%'
order by city, full_name;

--4
select order_id, customer_id, status, total_amountз
from orders
where total_amount between 100000 and 1000000 and status <> 'Cancelled'
order by total_amount desc;

--5
select category_id, 
       count(*) as product_count, 
       avg(price) as avg_price, 
       max(price) as max_price, 
       min(price) as min_price
from products
group by category_id
having avg(price) > 100000;



































--6
select supplier_id, 
       count(*) as product_count, 
       sum(stock) as total_stock, 
       avg(rating) as avg_rating
from products
group by supplier_id
having count(*) > 3;

--7
select order_id, total_amount, 
       case status
         when 'Delivered' then 'Жеткізілді'
         when 'Shipped' then 'Жолда'
         when 'Processing' then 'Өңделуде'
         when 'Cancelled' then 'Бас тартылды'
         else 'Белгісіз'
       end as status_translated
from orders
where total_amount > 200000;

--8
select payment_method, 
       count(*) as payment_count, 
       sum(amount) as total_amount, 
       avg(amount) as avg_amount
from payments
group by payment_method
having sum(amount) > 500000;

--9
select product_name, stock, rating,
       case 
         when stock = 0 then 'Жоқ'
         when stock < 10 then 'Аз'
         when stock <= 50 then 'Жеткілікті'
         else 'Көп'
       end as stock_status
from products
where stock > 0;

--10
select customer_id, 
       count(*) as order_count, 
       sum(total_amount) as total_spent, 
       avg(total_amount) as avg_spent
from orders
group by customer_id
having count(*) >= 2;

--11
select c.full_name, c.city, o.order_id, o.total_amount
from customers c
inner join orders o on c.customer_id = o.customer_id
where o.total_amount > 300000 and o.status <> 'Cancelled';

--12
select c.full_name, o.order_id, o.status
from customers c
left join orders o on c.customer_id = o.customer_id;

--13
select p.product_name, p.price, p.category_id
from products p
inner join categories cat on p.category_id = cat.category_id
where p.price > 200000
order by p.price desc;

--14
update products
set price = price * 1.15
where rating > 4.5 and price < 300000;

--15
alter table products add column price_category varchar(50);

update products
set price_category = case
  when price >= 500000 then 'Қымбат'
  when price >= 200000 then 'Орташа'
  else 'Арзан'
end;

--16
select c.full_name, c.city, 
       count(o.order_id) as order_count, 
       sum(o.total_amount) as total_spent, 
       avg(o.total_amount) as avg_spent
from customers c
inner join orders o on c.customer_id = o.customer_id
where c.city in ('Алматы', 'Астана', 'Шымкент')
group by c.customer_id, c.full_name, c.city
having count(o.order_id) >= 2
order by total_spent desc;

--17
select cat.category_id, 
       count(distinct p.product_id) as product_count, 
       sum(oi.quantity) as total_sold_quantity, 
       sum(oi.quantity * oi.price) as total_sales_amount, 
       avg(p.price) as avg_product_price
from categories cat
left join products p on cat.category_id = p.category_id
left join order_items oi on p.product_id = oi.product_id
group by cat.category_id
having sum(oi.quantity * oi.price) > 500000;

--18
select p.product_name, p.price, 
       sum(oi.quantity) as total_sold, 
       sum(oi.quantity * p.price) as total_sales_amount,
       min(oi.quantity) as min_sold_quantity
from products p
inner join order_items oi on p.product_id = oi.product_id
where p.price > 100000
group by p.product_id, p.product_name, p.price
having sum(oi.quantity) > 5;

--19
select o.order_id, o.status, o.total_amount, p.amount as payment_amount, p.payment_method
from orders o
inner join payments p on o.order_id = p.order_id
where p.amount > 100000 and o.status <> 'Cancelled'
order by p.amount desc;

--20
select c.customer_id, c.full_name, c.city
from customers c
left join orders o on c.customer_id = o.customer_id
where o.order_id is null;

--21
select cat.category_id, cat.category_name
from categories cat
left join products p on cat.category_id = p.category_id
where p.product_id is null;

--22
select p.product_name, p.price
from products p
left join order_items oi on p.product_id = oi.product_id
where oi.order_id is null;

--23
select s.supplier_id, 
       count(distinct p.product_id) as product_count, 
       sum(oi.quantity) as total_sold_quantity, 
       sum(oi.quantity * oi.price) as total_sales_amount
from suppliers s
inner join products p on s.supplier_id = p.supplier_id
inner join order_items oi on p.product_id = oi.product_id
group by s.supplier_id
having sum(oi.quantity * oi.price) > 1000000;

--24
select c.customer_id, c.full_name, count(o.order_id) as order_count
from customers c
inner join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.full_name
having count(o.order_id) > 3
order by order_count desc
limit 10;

--25
select o.order_id, 
       group_concat(p.product_name) as product_names, 
       max(p.price) as max_price, 
       min(p.price) as min_price, 
       avg(p.price) as avg_price
from orders o
inner join order_items oi on o.order_id = oi.order_id
inner join products p on oi.product_id = p.product_id
group by o.order_id
having count(distinct p.product_id) >= 2;

--26
select c.customer_id, c.full_name, sum(o.total_amount) as total_spent,
       case
         when sum(o.total_amount) >= 1000000 then 'VIP'
         when sum(o.total_amount) >= 500000 then 'Белсенді'
         else 'Қарапайым'
       end as customer_category
from customers c
inner join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.full_name
having sum(o.total_amount) > 100000;

--27
select p.payment_method, 
       count(*) as payment_count, 
       sum(p.amount) as total_amount, 
       max(p.amount) as max_payment, 
       avg(p.amount) as avg_payment
from payments p
group by p.payment_method
having count(*) > 2 and sum(p.amount) > 300000;

--28
select product_name, price, rating, stock,
       case
         when price >= 500000 then price * 0.9
         else price * 0.95
       end as discounted_price
from products
where price between 200000 and 800000 and rating > 4.0 and stock > 0
order by discounted_price asc;

--29
select c.full_name, 
       count(distinct o.order_id) as order_count, 
       sum(p.amount) as total_payment_amount, 
       avg(p.amount) as avg_payment_amount
from customers c
inner join orders o on c.customer_id = o.customer_id
inner join payments p on o.order_id = p.order_id
group by c.customer_id, c.full_name
having sum(p.amount) > 500000;

--30
select categories.category_id, 
       count(products.product_id) as product_count, 
       coalesce(avg(products.price), 0) as avg_price, 
       coalesce(max(products.price), 0) as max_price
from products
right join categories cat on products.category_id = cat.category_id
group by categories.category_id;

SELECT
    c.full_name,
    c.city,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.quantity) AS total_items,
    SUM(oi.quantity * p.price) AS total_spent,
    SUM(oi.quantity * p.price) * 1.0 / COUNT(DISTINCT o.order_id) AS avg_order_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE c.city IN ('Алматы', 'Астана', 'Шымкент')
GROUP BY c.customer_id, c.full_name, c.city
HAVING COUNT(DISTINCT o.order_id) >= 2
   AND SUM(oi.quantity * p.price) > 500000;


SELECT
    cat.category_name,
    COUNT(DISTINCT p.product_id) AS product_count,
    SUM(oi.quantity) AS total_sold_quantity,
    SUM(oi.quantity * oi.unit_price) AS total_sales_amount,
    AVG(oi.unit_price) AS avg_selling_price,
    CASE
        WHEN SUM(oi.quantity * oi.unit_price) >= 2000000 THEN 'Жоғары'
        WHEN SUM(oi.quantity * oi.unit_price) >= 1000000 THEN 'Орташа'
        ELSE 'Төмен'
    END AS sales_efficiency
FROM categories cat
JOIN products p ON cat.category_id = p.category_id
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY cat.category_id, cat.category_name
HAVING SUM(oi.quantity) > 5;

SELECT
    s.supplier_id,
    s.supplier_name,
    COUNT(DISTINCT p.product_id) AS product_count,
    AVG(p.rating) AS avg_rating,
    SUM(oi.quantity) AS total_sold_quantity,
    SUM(oi.quantity * oi.unit_price) AS total_sales_amount,
    CASE
        WHEN AVG(p.rating) > 4.5 THEN 'Үздік'
        WHEN AVG(p.rating) > 4.0 THEN 'Жақсы'
        ELSE 'Орташа'
    END AS rating_tier
FROM suppliers s
JOIN products p ON s.supplier_id = p.supplier_id
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY s.supplier_id, s.supplier_name
HAVING SUM(oi.quantity * oi.unit_price) > 500000;

SELECT
    c.full_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_order_amount,
    COALESCE(AVG(o.total_amount), 0) AS avg_order_amount,
    CASE
        WHEN COUNT(o.order_id) >= 5 THEN 'Өте белсенді'
        WHEN COUNT(o.order_id) >= 2 THEN 'Белсенді'
        ELSE 'Белсенді емес'
    END AS activity_status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COALESCE(SUM(o.total_amount), 0) > 0
ORDER BY order_count DESC;

SELECT
    o.order_id,
    o.total_amount AS order_amount,
    COALESCE(SUM(p.amount), 0) AS total_paid_amount,
    COUNT(p.payment_id) AS payment_count,
    CASE
        WHEN COALESCE(SUM(p.amount), 0) = o.total_amount THEN 'Толық төленген'
        WHEN COALESCE(SUM(p.amount), 0) < o.total_amount THEN 'Толық төленбеген'
        ELSE 'Артық төленген'
    END AS payment_status
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY o.order_id, o.total_amount
HAVING COALESCE(SUM(p.amount), 0) <> o.total_amount;

SELECT
    p.product_name,
    p.price,
    COALESCE(SUM(oi.quantity), 0) AS sold_quantity,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS sales_amount,
    CASE
        WHEN COALESCE(SUM(oi.quantity), 0) > 20 THEN 'Өте жақсы'
        WHEN COALESCE(SUM(oi.quantity), 0) BETWEEN 1 AND 20 THEN 'Сатылып жатыр'
        ELSE 'Сатылмаған'
    END AS sales_status
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.price
ORDER BY sold_quantity DESC;

SELECT
    p.product_name,
    p.category_id,
    p.supplier_id,
    p.price,
    SUM(oi.quantity) AS sold_quantity,
    SUM(oi.quantity * oi.unit_price) AS sales_amount
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
JOIN order_items oi ON p.product_id = oi.product_id
WHERE p.price > 100000
GROUP BY p.product_id, p.product_name, p.category_id, p.supplier_id, p.price
HAVING SUM(oi.quantity) > 2
ORDER BY sales_amount DESC;

SELECT
    c.customer_id,
    c.full_name,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.quantity * oi.unit_price) AS total_order_amount,
    SUM(oi.quantity * oi.unit_price) * 1.0 / COUNT(DISTINCT o.order_id) AS avg_order_amount,
    SUM(oi.quantity) AS total_items
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(DISTINCT o.order_id) >= 3
   AND (SUM(oi.quantity * oi.unit_price) * 1.0 / COUNT(DISTINCT o.order_id)) > 200000;

SELECT
    o.order_id,
    c.full_name,
    c.city,
    o.status,
    o.total_amount AS order_amount,
    SUM(p.amount) AS payment_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN payments p ON o.order_id = p.order_id
WHERE c.city IN ('Алматы', 'Астана')
  AND o.total_amount > 200000
  AND o.status <> 'Cancelled'
GROUP BY o.order_id, c.full_name, c.city, o.status, o.total_amount
HAVING SUM(p.amount) > 100000;

SELECT
    c.full_name,
    c.city,
    o.order_id,
    p.product_name,
    p.category_id,
    p.price,
    oi.quantity,
    (oi.quantity * oi.unit_price) AS sales_amount,
    CASE
        WHEN (oi.quantity * oi.unit_price) >= 500000 THEN 'Үлкен сатылым'
        WHEN (oi.quantity * oi.unit_price) >= 200000 THEN 'Орташа сатылым'
        ELSE 'Кіші сатылым'
    END AS sale_size
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
WHERE p.price > 100000
  AND c.city IN ('Алматы', 'Астана', 'Шымкент')
  AND oi.quantity > 1
ORDER BY sales_amount DESC;

SELECT
    c.customer_id,
    c.full_name,
    o.order_id,
    o.total_amount,
    CASE
        WHEN c.customer_id IS NOT NULL AND o.order_id IS NULL THEN 'Тапсырыс жасамаған'
        WHEN c.customer_id IS NOT NULL AND o.order_id IS NOT NULL THEN 'Тапсырыс бар'
        WHEN c.customer_id IS NULL AND o.order_id IS NOT NULL THEN 'Клиент табылмады'
    END AS record_status
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id;

SELECT
    cat.category_id,
    p.product_name,
    p.price
FROM categories cat
FULL OUTER JOIN products p ON cat.category_id = p.category_id
WHERE cat.category_id IS NULL
   OR p.product_id IS NULL;

SELECT
    o.order_id,
    o.total_amount AS order_amount,
    pay.payment_id,
    pay.amount AS payment_amount,
    CASE
        WHEN o.order_id IS NOT NULL AND pay.payment_id IS NULL THEN 'Төлемі жоқ'
        WHEN o.order_id IS NULL AND pay.payment_id IS NOT NULL THEN 'Тапсырысы жоқ'
        ELSE 'Екі жақта да сәйкес жазба бар'
    END AS match_status
FROM orders o
FULL OUTER JOIN payments pay ON o.order_id = pay.order_id;

SELECT
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_order_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) >= 2
   AND COALESCE(SUM(o.total_amount), 0) > 500000;

SELECT
    cat.category_id,
    cat.category_name,
    COUNT(p.product_id) AS product_count,
    AVG(p.price) AS avg_price,
    MAX(p.price) AS max_price
FROM products p
RIGHT JOIN categories cat ON p.category_id = cat.category_id
GROUP BY cat.category_id, cat.category_name
HAVING COUNT(p.product_id) > 2;

SELECT
    c.customer_id,
    c.full_name,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.quantity) AS total_items,
    SUM(oi.quantity * p.price) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(DISTINCT o.order_id) > 2
   AND SUM(oi.quantity) > 5
   AND SUM(oi.quantity * p.price) > 500000;

SELECT
    c.customer_id,
    c.full_name,
    COUNT(DISTINCT o.order_id) AS order_count,
    COALESCE(SUM(DISTINCT o.total_amount), 0) AS total_order_amount,
    COALESCE(SUM(pay.amount), 0) AS total_payment_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN payments pay ON o.order_id = pay.order_id
GROUP BY c.customer_id, c.full_name;

SELECT
    p.product_name,
    p.category_id,
    p.supplier_id,
    p.price,
    p.rating
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
INNER JOIN suppliers s ON p.supplier_id = s.supplier_id
WHERE p.price > 200000
  AND p.rating > 4.0
ORDER BY p.price DESC;

SELECT
    c.customer_id,
    c.full_name,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.quantity) AS total_items,
    SUM(oi.quantity * p.price) AS total_sales_amount,
    MAX(p.price) AS max_product_price
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(DISTINCT o.order_id) > 2
   AND SUM(oi.quantity * p.price) > 1000000;

SELECT
    c.full_name,
    c.city,
    o.order_id,
    o.status,
    p.product_name,
    p.category_id,
    p.supplier_id,
    p.price,
    oi.quantity,
    (oi.quantity * p.price) AS sales_amount,
    pay.payment_method,
    pay.amount AS payment_amount,
    CASE
        WHEN (oi.quantity * p.price) >= 500000 THEN 'Жоғары'
        WHEN (oi.quantity * p.price) >= 200000 THEN 'Орташа'
        ELSE 'Төмен'
    END AS sales_level
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
JOIN payments pay ON o.order_id = pay.order_id
WHERE c.city IN ('Алматы', 'Астана')
  AND p.price > 100000
  AND o.status <> 'Cancelled'
  AND (oi.quantity * p.price) > 200000
ORDER BY sales_amount DESC;

-- 1. kinoteatrlar
create table kinoteatrlar (
    kinoteatr_id serial primary key,
    atauy varchar(120) not null unique,
    qalasy varchar(80) not null default 'Almaty',
    mekenjai varchar(255) not null,
    telefon varchar(30),
    belsendi boolean not null default true,
    qurylgan_uaqyty timestamp not null default current_timestamp
);

-- 2. zaldar
create table zaldar (
    zal_id serial primary key,
    kinoteatr_id int not null references kinoteatrlar(kinoteatr_id) on delete cascade,
    atauy varchar(80) not null,
    zal_formaty varchar(30) not null default '2D'
        check (zal_formaty in ('2D', '3D', 'IMAX', 'VIP', 'Dolby Atmos')),
    oryn_sany int not null check (oryn_sany > 0),
    belsendi boolean not null default true,
    unique (kinoteatr_id, atauy)
);

-- 3. oryndar
create table oryndar (
    oryn_id serial primary key,
    zal_id int not null references zaldar(zal_id) on delete cascade,
    qatar_nomeri int not null check (qatar_nomeri > 0),
    oryn_nomeri int not null check (oryn_nomeri > 0),
    oryn_sanaty varchar(20) not null default 'standart'
        check (oryn_sanaty in ('standart', 'komfort', 'vip', 'juptyq')),
    baga_koeffisienti numeric(4,2) not null default 1.00 check (baga_koeffisienti >= 0.50),
    unique (zal_id, qatar_nomeri, oryn_nomeri)
);

-- 4. janrlar
create table janrlar (
    janr_id serial primary key,
    atauy varchar(60) not null unique,
    sipattamasy varchar(255)
);

-- 5. filmder
create table filmder (
    film_id serial primary key,
    atauy varchar(180) not null,
    tupdama_atauy varchar(180),
    uzaktygy_minut int not null check (uzaktygy_minut > 0 and uzaktygy_minut <= 600),
    jas_shekteui varchar(10) not null check (jas_shekteui in ('0+', '6+', '12+', '16+', '18+')),
    shygarylym_kuni date not null,
    rejisseri varchar(120),
    baza_bagasy numeric(10,2) not null check (baza_bagasy > 0),
    belsendi boolean not null default true
);

-- 6. film_janrlary (m:m aralys keste)
create table film_janrlary (
    film_id int not null references filmder(film_id) on delete cascade,
    janr_id int not null references janrlar(janr_id) on delete cascade,
    negizgi_janr boolean not null default false,
    primary key (film_id, janr_id)
);

-- 7. qyzmetkerler
create table qyzmetkerler (
    qyzmetker_id serial primary key,
    kinoteatr_id int not null references kinoteatrlar(kinoteatr_id),
    tolyq_aty varchar(140) not null,
    lauazymy varchar(60) not null check (lauazymy in ('Kassir', 'Menedjer', 'Administrator', 'Tehnik')),
    email varchar(120) not null unique,
    telefon varchar(30) not null unique,
    jumyska_kirgen_kuni date not null default current_date,
    jalakysy numeric(10,2) not null check (jalakysy > 0),
    belsendi boolean not null default true
);

-- 8. seanstard
create table seanstard (
    seans_id serial primary key,
    film_id int not null references filmder(film_id),
    zal_id int not null references zaldar(zal_id),
    qurastyrgan_qyzmetker int references qyzmetkerler(qyzmetker_id),
    bastalu_uaqyty timestamp not null,
    ayaqtalu_uaqyty timestamp not null,
    bilet_bagasy numeric(10,2) not null check (bilet_bagasy > 0),
    kuii varchar(20) not null default 'josparlanghan'
        check (kuii in ('josparlanghan', 'otude', 'ayaqtaldy', 'boldyrylmady')),
    check (ayaqtalu_uaqyty > bastalu_uaqyty)
);

-- 9. klientter
create table klientter (
    klient_id serial primary key,
    tolyq_aty varchar(140) not null,
    email varchar(120) not null unique,
    telefon varchar(30) not null unique,
    tugan_kuni date,
    bonus_upai int not null default 0 check (bonus_upai >= 0),
    tirkelgen_uaqyty timestamp not null default current_timestamp
);

-- 10. bilet_turleri
create table bilet_turleri (
    bilet_turi_id serial primary key,
    kody varchar(20) not null unique,
    atauy varchar(80) not null,
    baga_koeffisienti numeric(4,2) not null default 1.00 check (baga_koeffisienti > 0 and baga_koeffisienti <= 2.00)
);

-- 11. jenildikter
create table jenildikter (
    jenildik_id serial primary key,
    kody varchar(30) not null unique,
    atauy varchar(120) not null,
    jenildik_turi varchar(15) not null check (jenildik_turi in ('paiyz', 'belgilengen')),
    molsheri numeric(10,2) not null check (molsheri > 0),
    bastalu_kuni date not null,
    ayaqtalu_kuni date not null,
    belsendi boolean not null default true,
    check (ayaqtalu_kuni >= bastalu_kuni),
    check (jenildik_turi <> 'paiyz' or molsheri <= 100)
);

-- 12. brondar
create table brondar (
    bron_id serial primary key,
    bron_kody varchar(24) not null unique,
    klient_id int not null references klientter(klient_id),
    seans_id int not null references seanstard(seans_id),
    jenildik_id int references jenildikter(jenildik_id),
    qyzmet_korsetken_id int references qyzmetkerler(qyzmetker_id),
    kuii varchar(20) not null default 'brondalghan'
        check (kuii in ('brondalghan', 'tolendi', 'boldyrylmady', 'merzimi_otti')),
    aralyq_soma numeric(10,2) not null default 0 check (aralyq_soma >= 0),
    jenildik_soma numeric(10,2) not null default 0 check (jenildik_soma >= 0),
    jalpy_soma numeric(10,2) not null default 0 check (jalpy_soma >= 0),
    brondalghan_uaqyty timestamp not null default current_timestamp,
    bitu_uaqyty timestamp not null
);

-- 13. biletter
create table biletter (
    bilet_id serial primary key,
    bron_id int not null references brondar(bron_id) on delete cascade,
    seans_id int not null references seanstard(seans_id),
    oryn_id int not null references oryndar(oryn_id),
    bilet_turi_id int not null references bilet_turleri(bilet_turi_id),
    songy_baga numeric(10,2) not null check (songy_baga >= 0),
    bilet_kuii varchar(20) not null default 'brondalghan'
        check (bilet_kuii in ('brondalghan', 'satyldy', 'qaitaryldy', 'paidalandy')),
    shygarylghan_uaqyty timestamp not null default current_timestamp
);

create unique index uq_belsendi_seans_oryn
on biletter (seans_id, oryn_id)
where bilet_kuii in ('brondalghan', 'satyldy', 'paidalandy');

-- 14. tolemder
create table tolemder (
    tolem_id serial primary key,
    bron_id int not null references brondar(bron_id),
    tolem_adisi varchar(25) not null
        check (tolem_adisi in ('karta', 'kaspi_qr', 'qolma_qol', 'apple_pay', 'bonus')),
    soma numeric(10,2) not null check (soma > 0),
    kuii varchar(20) not null default 'kutilude'
        check (kuii in ('kutilude', 'tolendi', 'qate', 'qaitaryldy')),
    tranzaksiia_nomeri varchar(80) not null unique,
    tolengen_uaqyty timestamp
);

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






















