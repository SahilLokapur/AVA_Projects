create database Strava_Health;
use Strava_Health;
create table daily_activity (
    id bigint,
    activity_date date,
    total_steps int,
    total_distance float,
    very_active_minutes int,
    sedentary_minutes int,
    calories int
);
create table daily_calories (
    id bigint,
    activity_day date,
    calories int
);

load data infile
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/dailyActivity_merged.csv'
into table daily_activity
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id,
    @activity_date,
    total_steps,
    total_distance,
    @tracker_distance,
    @logged_activities_distance,
    @very_active_distance,
    @moderately_active_distance,
    @light_active_distance,
    @sedentary_active_distance,
    very_active_minutes,
    @fairly_active_minutes,
    @lightly_active_minutes,
    sedentary_minutes,
    calories
)
set activity_date = str_to_date(@activity_date, '%m/%d/%Y');

load data infile
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/dailyCalories_merged.csv'
into table daily_calories
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id, @activity_day, calories)
set activity_day = str_to_date(@activity_day, '%m/%d/%Y');

select * from daily_activity;
select * from daily_calories;

select round(avg(total_steps),0) as avg_steps,round(avg(calories), 0) as avg_calories
from daily_activity;

select total_steps,calories
from daily_activity
limit 5;

select activity_date,total_steps
from daily_activity
order by total_steps desc
limit 5;

select id,round(avg(calories), 0) as avg_calories
from daily_calories
group by id
order by avg_calories desc;

select very_active_minutes,calories
from daily_activity
where very_active_minutes > 0
order by calories desc
limit 5;

select a.activity_date,a.total_steps,c.calories
from daily_activity a
join daily_calories c
on a.id = c.id
and a.activity_date = c.activity_day;

