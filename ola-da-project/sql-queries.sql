create database ola_project;
use ola_project;
select * from bookings;

-- to show all the successful bookings
select * from bookings 
where Booking_Status = 'Success' ;

-- get the average ride distance for each vehicle type
select avg(Ride_Distance) as avg_ride_dist, Vehicle_Type 
from bookings
group by Vehicle_Type;

-- get the total number of cancelled rides by each reason
select count(*) as cancel_count , Booking_Status as cancel_reason
from bookings
where Booking_Status != 'Success'
group by cancel_reason;

-- top 5 customers with highest booking
select Customer_ID, count(*) as ride_count
from bookings
group by Customer_ID 
order by ride_count desc
limit 5;

-- number of rides cancelled by drivers due to each issue
select count(*) as cancel_count, Canceled_Rides_by_Driver as reason
from bookings
where Booking_Status = 'Canceled by Driver'
group by reason
order by cancel_count asc;

-- max and min driver rating for prime sedan
select max(Driver_Ratings) as max_rating , min(Driver_Ratings) as min_rating 
from bookings
where Vehicle_Type = 'Prime Sedan';

-- rides with upi payment
select * from bookings
where Payment_Method = 'UPI';

-- average customer rating per vehicle type rounded to 3
select Vehicle_Type, round(avg(Customer_Rating), 3) as avg_rating
from bookings
group by Vehicle_Type
order by avg_rating desc;

-- total booking value of rides that completed successfully wrt to vehicle type
select Vehicle_Type , sum(Booking_Value) as total_booking_val
from bookings
where Incomplete_Rides = 'No'
group by Vehicle_Type
order by total_booking_val desc;

-- all incomplete rides with their reason
select Booking_ID , Customer_ID, Incomplete_Rides_Reason
from bookings
where Incomplete_Rides != 'No'
order by Booking_ID asc;

-- identify peak booking hour for each vehicle --
SELECT Vehicle_Type, booking_hour, total_bookings
FROM (
    SELECT 
        Vehicle_Type, 
        HOUR(Time) AS booking_hour, 
        COUNT(*) AS total_bookings
    FROM bookings
    WHERE Booking_Status = 'Success'
    GROUP BY Vehicle_Type, booking_hour
) t
WHERE (Vehicle_Type, total_bookings) IN (
    SELECT Vehicle_Type, MAX(total_bookings)
    FROM (
        SELECT 
            Vehicle_Type, 
            HOUR(Time) AS booking_hour, 
            COUNT(*) AS total_bookings
        FROM bookings
        WHERE Booking_Status = 'Success'
        GROUP BY Vehicle_Type, booking_hour
    ) x
    GROUP BY Vehicle_Type
);

-- driver performance vs cancellations (Calculate the cancellation rate (cancellations by driver / total rides) for each vehicle type and rank based on lowest to highest cancellation rate.)
select Vehicle_Type as driver_type, count(*) as total_rides, count(Canceled_Rides_by_Driver) as canceled_rides, (count(Canceled_Rides_by_Driver) / count(*))*100 as cancellation_rate
from bookings
group by Vehicle_Type
order by cancellation_rate desc;


-- Revenue trend analysis: Calculate the monthly total booking value for successful rides and identify the top 5 months with highest revenue. (but this data is only of july)
select month(Date) as booking_month, sum(Booking_Value) as booking_value
from bookings
where Booking_Status = 'Success'
group by booking_month
order by booking_value
limit 5; -- query is correct

-- Customer loyalty check: List customers who have booked more than 2 rides and have an average customer rating greater than 3.5.
select Customer_ID, count(*) as rides_count, avg(Customer_Rating) as avg_rating
from bookings
group by Customer_ID
having count(Customer_ID) >= 2 and avg(Customer_Rating) >= 3.5
order by rides_count desc, avg_rating asc;

-- Operational efficiency: Compare average V_TAT (Vehicle Turnaround Time) and C_TAT (Customer Turnaround Time) for each vehicle type and find where delays are the highest.
select Vehicle_Type, avg(V_TAT) as avg_vtat, avg(C_TAT) as avg_ctat, (avg(V_TAT) - avg(C_TAT)) as tat_gap
from bookings
group by Vehicle_Type;


