# ДЗ3. Цены за первое полугодие 2026

Категорийный менеджер видит, как менялись цены по категориям, какие товары подешевели сильнее всего и как часто менялась их цена.

[663 события](data) из `ods.events` [ДЗ2](https://github.com/Kur4g1n/hse-de-hw2) → PostgreSQL `mart.daily_prices` → [Grafana](http://127.0.0.1:3000/d/prices/prices).

В таблице 60 товаров из шести категорий, по строке на товар и день. Цена в рублях действует до следующего события. Дни до первой цены пропускаем. Изменение считаем ко вчерашней цене, в первый день оно равно нулю. В таблице Grafana показаны число ненулевых изменений и их сумма. Среднюю берём по всем выбранным строкам, на графике отдельно за каждый день по категории.

Нужен Docker с Compose. База и дашборд настроятся автоматически.

```sh
cp .env.example .env
docker-compose up -d --wait
for part in base late late; do
  docker-compose exec -T db psql -U postgres -f /sql/load.sql < data/$part.csv
done
docker-compose exec -T db psql -U postgres -c "select round(avg(price), 2) from mart.daily_prices where category = 'vegetables'"
docker-compose exec -T db psql -U postgres -a -f /sql/plan.sql
```

Таблица позволяет [пересчитывать](sql/load.sql) только затронутые товары. [Проверки](sql/check.sql) сверяют ключи, категории, цены и изменения с ODS. [19 опоздавших событий](evidence/load.log) обновили 121 строку из 10 860. Повтор не изменил ни одной строки.

Фильтры по категории и товару действуют на все четыре карточки. Средняя по [всем товарам](evidence/all.png) равна 259,43 ₽, по [овощам](evidence/vegetables.png) 163,27 ₽. Обе совпали с SQL.

В ключе `(sku, day)` товар стоит первым для поиска по фильтру. На одной и той же копии витрины [запрос по товару](evidence/plan.log) обратился к 6 блокам вместо 128 при ключе `(day, sku)`.
