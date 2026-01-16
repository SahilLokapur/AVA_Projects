CREATE DATABASE Uber_db;
use Uber_db;
CREATE TABLE uber_request_data (
    Request_id INT,
    Pickup_point VARCHAR(20),
    Driver_id INT,
    status VARCHAR(20),
    Request_timestamp datetime,
    Drop_timestamp datetime 
);
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Uber Request Data.csv'
INTO TABLE uber_request_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@Request_id, @Pickup_point, @Driver_id, @status, @Request_ts, @Drop_ts)
SET
Request_id = @Request_id,
Pickup_point = @Pickup_point,
Driver_id =
    CASE
        WHEN TRIM(UPPER(REPLACE(@Driver_id, '\r', ''))) IN ('NA', '') THEN NULL
        ELSE @Driver_id
    END,
status = @status,
Request_timestamp =STR_TO_DATE(NULLIF(REPLACE(TRIM(@Request_ts), '\r', ''), 'NA'),'%d/%m/%y %H:%i'),
Drop_timestamp =STR_TO_DATE(NULLIF(REPLACE(TRIM(@Drop_ts), '\r', ''), 'NA'),'%d/%m/%y %H:%i');

select count(*) as total_request
from uber_request_data;

select status, count(*) as total_requests
from uber_request_data
group by status;

select pickup_point, count(*) as total_requests
from uber_request_data
group by pickup_point;

select pickup_point, status, count(*) as total_requests
from uber_request_data
group by pickup_point, status
order by pickup_point;

select date(request_timestamp) as request_date, count(*) as total_requests
from uber_request_data
group by request_date
order by request_date;

select avg(timestampdiff(minute, request_timestamp, drop_timestamp)) as avg_trip_minutes
from uber_request_data
where status = 'trip completed';

select pickup_point,
       avg(timestampdiff(minute, request_timestamp, drop_timestamp)) as avg_trip_minutes
from uber_request_data
where status = 'trip completed'
group by pickup_point;

select driver_id, count(*) as completed_trips
from uber_request_data
where status = 'trip completed'
group by driver_id
order by completed_trips desc;


