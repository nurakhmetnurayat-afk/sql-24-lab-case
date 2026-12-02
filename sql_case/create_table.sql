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