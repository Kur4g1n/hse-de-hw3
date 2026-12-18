do $$
begin
    if not exists (select from mart.daily_prices) or exists (
        select sku, day from mart.daily_prices
        group by sku, day
        having count(*) <> 1 or count(price) <> 1
    ) then
        raise exception 'Missing prices or duplicate keys';
    end if;

    if exists (
        with expected as (
            select distinct on (sku, day) sku, day, price, category
            from ods.events
            join (select date '2026-01-01' + i as day from generate_series(0, 180) i) days
              on valid_from <= day
            order by sku, day, valid_from desc
        )
        select from expected e
        full join mart.daily_prices d using (sku, day)
        left join expected prev on prev.sku = e.sku and prev.day = e.day - 1
        where (d.category, d.price) is distinct from (e.category, e.price)
           or d.change is distinct from coalesce(e.price - prev.price, 0)
    ) then
        raise exception 'Daily prices, changes or categories disagree with ODS';
    end if;
end $$;
\echo Categories, prices, changes and keys OK
