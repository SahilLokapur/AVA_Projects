create database stock_market_analysis;
use stock_market_analysis;

create table stock_prices (
    stock_name varchar(50),
    date date,
    closing_price decimal(10,2)
);

load data infile 'c:/programdata/mysql/mysql server 8.0/uploads/eicher motors.csv'
into table stock_prices
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
  @date,
  @open_price,
  @high_price,
  @low_price,
  @close_price,
  @wap,
  @shares,
  @trades,
  @turnover,
  @deliverable_qty,
  @deli_pct,
  @spread_hl,
  @spread_co
)
set
  stock_name = 'eicher motors',
  date = str_to_date(@date, '%d-%m-%y'),
  closing_price = @close_price;

load data infile 'c:/programdata/mysql/mysql server 8.0/uploads/bajaj auto.csv'
into table stock_prices
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
  @date,
  @open_price,
  @high_price,
  @low_price,
  @close_price,
  @wap,
  @shares,
  @trades,
  @turnover,
  @deliverable_qty,
  @deli_pct,
  @spread_hl,
  @spread_co
)
set
  stock_name = 'bajaj auto',
  date = str_to_date(@date, '%d-%m-%y'),
  closing_price = @close_price;

load data infile 'c:/programdata/mysql/mysql server 8.0/uploads/tcs.csv'
into table stock_prices
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
  @date,
  @open_price,
  @high_price,
  @low_price,
  @close_price,
  @wap,
  @shares,
  @trades,
  @turnover,
  @deliverable_qty,
  @deli_pct,
  @spread_hl,
  @spread_co
)
set
  stock_name = 'tcs',
  date = str_to_date(@date, '%d-%m-%y'),
  closing_price = @close_price;

load data infile 'c:/programdata/mysql/mysql server 8.0/uploads/tvs motors.csv'
into table stock_prices
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
  @date,
  @open_price,
  @high_price,
  @low_price,
  @close_price,
  @wap,
  @shares,
  @trades,
  @turnover,
  @deliverable_qty,
  @deli_pct,
  @spread_hl,
  @spread_co
)
set
  stock_name = 'tvs motors',
  date = str_to_date(@date, '%d-%m-%y'),
  closing_price = @close_price;

load data infile 'c:/programdata/mysql/mysql server 8.0/uploads/hero motocorp.csv'
into table stock_prices
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
  @date,
  @open_price,
  @high_price,
  @low_price,
  @close_price,
  @wap,
  @shares,
  @trades,
  @turnover,
  @deliverable_qty,
  @deli_pct,
  @spread_hl,
  @spread_co
)
set
  stock_name = 'hero motocorp',
  date = str_to_date(@date, '%d-%m-%y'),
  closing_price = @close_price;

load data infile 'c:/programdata/mysql/mysql server 8.0/uploads/infosys.csv'
into table stock_prices
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
  @date,
  @open_price,
  @high_price,
  @low_price,
  @close_price,
  @wap,
  @shares,
  @trades,
  @turnover,
  @deliverable_qty,
  @deli_pct,
  @spread_hl,
  @spread_co
)
set
  stock_name = 'infosys',
  date = str_to_date(@date, '%d-%m-%y'),
  closing_price = @close_price;

select stock_name, count(*)
from stock_prices
group by stock_name;

delete from stock_prices
where date is null
   or closing_price is null;

select
    stock_name,
    (max(case when date = '2018-07-31' then closing_price end) - max(case when date = '2015-01-01' then closing_price end))
    /
    max(case when date = '2015-01-01' then closing_price end) * 100
    as percentage_change
from stock_prices
group by stock_name;

with ma_20 as (
    select stock_name, date, closing_price,
           avg(closing_price) over (partition by stock_name order by date rows between 19 preceding and current row) as ma_20
    from stock_prices
)
select stock_name, date, closing_price,round(ma_20, 2) as ma_20,
       case
           when closing_price > ma_20 then 'buy'
           when closing_price < ma_20 then 'sell'
           else 'hold'
       end as trend_20_day
from ma_20
where date = '2018-07-31'
order by stock_name;

select stock_name,max(closing_price) as max_price,min(closing_price) as min_price
from stock_prices
group by stock_name;

select stock_name,
       sum(sig = 'buy')  as buy_count,
       sum(sig = 'sell') as sell_count
from (
    select stock_name,
           case
               when closing_price > avg(closing_price) over (partition by stock_name order by date) then 'buy'
               when closing_price < avg(closing_price) over (partition by stock_name order by date) then 'sell'
           end as sig
    from stock_prices
) t
group by stock_name;
