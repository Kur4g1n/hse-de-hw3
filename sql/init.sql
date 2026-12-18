create schema ods;
create schema mart;

create table ods.events (
    batch text not null,
    sku text not null check (sku <> ''),
    price numeric not null check (price > 0),
    valid_from date not null,
    category text not null check (category = split_part(sku, '_', 1)),
    primary key (sku, valid_from)
);

create table mart.daily_prices (
    sku text not null,
    category text not null,
    day date not null,
    price numeric not null check (price > 0),
    change numeric not null,
    primary key (sku, day)
);

\getenv password GRAFANA_PASSWORD
create role grafana login password :'password';
grant usage on schema mart to grafana;
grant select on mart.daily_prices to grafana;
