create database tennis_analytics;
use tennis_analytics;

create table categories (
    category_id varchar(50) primary key,
    category_name varchar(100)
);

create table competitions (
    competition_id varchar(50) primary key,
    competition_name varchar(100),
    parent_id varchar(50),
    type varchar(20),
    gender varchar(10),
    category_id varchar(50),
    foreign key (category_id) references categories(category_id)
);

create table complexes (
    complex_id varchar(50) primary key,
    complex_name varchar(100)
);

create table venues (
    venue_id varchar(50) primary key,
    venue_name varchar(100),
    city_name varchar(100),
    country_name varchar(100),
    country_code char(3),
    timezone varchar(100),
    complex_id varchar(50),
    foreign key (complex_id) references complexes(complex_id)
);

create table seasons (
    season_id varchar(50) primary key,
    season_name varchar(100),
    year varchar(10),
    competition_id varchar(50),
    foreign key (competition_id) references competitions(competition_id)
);

select * from seasons limit 10;
select * from categories limit 10;
select * from competitions limit 10;
select * from complexes limit 10;
select * from venues limit 10;
select distinct category_name from categories;

select c.competition_name, cg.category_name
from competitions c
join categories cg
on c.category_id = cg.category_id;

select cg.category_name, count(c.competition_id) as total_competitions
from categories cg
join competitions c
on cg.category_id = c.category_id
group by cg.category_name;

select competition_name
from competitions
where type = 'doubles';

select c.competition_name
from competitions c
join categories cg
on c.category_id = cg.category_id
where cg.category_name = 'ITF Men';

select p.competition_name as parent_competition, c.competition_name as sub_competition
from competitions c
join competitions p
on c.parent_id = p.competition_id;

select cg.category_name, c.type, count(*) as total
from competitions c
join categories cg
on c.category_id = cg.category_id
group by cg.category_name, c.type
order by cg.category_name;

select competition_name
from competitions
where parent_id is null;

select v.venue_name, c.complex_name
from venues v
join complexes c
on v.complex_id = c.complex_id;

select c.complex_name, count(v.venue_id) as total_venues
from complexes c
join venues v
on c.complex_id = v.complex_id
group by c.complex_name;

select venue_name, city_name, timezone
from venues
where country_name = 'chile';

select venue_name, timezone
from venues;

select c.complex_name, count(v.venue_id) as venue_count
from complexes c
join venues v
on c.complex_id = v.complex_id
group by c.complex_name
having venue_count > 1;

select country_name, count(*) as total_venues
from venues
group by country_name
order by total_venues;

select v.venue_name
from venues v
join complexes c
on v.complex_id = c.complex_id
where c.complex_name = 'nacional';

select s.season_name, s.year, c.competition_name
from seasons s
join competitions c
on s.competition_id = c.competition_id;

select c.competition_name, count(s.season_id) as total_seasons
from competitions c
left join seasons s
on c.competition_id = s.competition_id
group by c.competition_name;

select season_name, competition_id
from seasons
where year = '2023';

select year, count(*) as total_seasons
from seasons
group by year
order by year;

select season_name, year
from seasons
where competition_id = 'sr:competition:38405';
