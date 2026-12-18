\set ON_ERROR_STOP on
begin;
create temp table incoming (like ods.events) on commit drop;
\copy incoming from pstdin csv header

create temp table changed on commit drop as
with updates as (
    insert into ods.events as e
    select * from incoming
    on conflict (sku, valid_from) do update
    set price = excluded.price, batch = excluded.batch
    where e.price <> excluded.price
    returning sku
)
select distinct sku from updates;

with periods as (
    select sku, price, valid_from,
           lead(valid_from) over (partition by sku order by valid_from) as valid_to
    from ods.events join changed using (sku)
), daily as (
    select sku, day, price
    from periods
    join (select date '2026-01-01' + i as day from generate_series(0, 13) i) days
      on day >= valid_from and (day < valid_to or valid_to is null)
)
insert into mart.daily_prices as d
select sku, day, price, price - lag(price, 1, price) over (partition by sku order by day)
from daily
on conflict (sku, day) do update
set price = excluded.price, change = excluded.change
where (d.price, d.change) <> (excluded.price, excluded.change)
returning *;

\ir check.sql
commit;
