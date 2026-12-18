\set ON_ERROR_STOP on
create temp table prices as
select * from mart.daily_prices;
analyze prices;

alter table prices add primary key (day, sku);
explain (analyze, buffers, timing off)
select avg(price) from prices where sku = 'tea';

alter table prices drop constraint prices_pkey;
alter table prices add primary key (sku, day);
explain (analyze, buffers, timing off)
select avg(price) from prices where sku = 'tea';
