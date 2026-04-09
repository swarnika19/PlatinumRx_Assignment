select
b.user_id,
b.room_no
from bookings b
where b.booking_date = (
select max(b2.booking_date) 
from bookings b2
where b2.user_id = b.user_id
);

select
b.booking_id,
sum(bc.item_quantity * i.item_rate) as total_bill_amount
from bookings b
join booking_commercials bc on b.booking_id = bc.booking_id
join items i on bc.item_id = i.item_id
where date(b.booking_date) between '2021-11-01' and '2021-11-30' 
group by b.booking_id;

select
bc.bill_id,
sum(bc.item_quantity * i.item_rate) as bill_amount
from booking_commercials bc
join items i on bc.item_id = i.item_id
where date(bc.bill_date) between '2021-10-01' and '2021-10-31'
group by bc.bill_id
having sum(bc.item_quantity * i.item_rate) > 1000;

with monthly_items as (
select
month(bc.bill_date) as month_no,
i.item_name,
sum(bc.item_quantity) as total_qty
from booking_commercials bc
join items i on bc.item_id = i.item_id
where year(bc.bill_date) = 2021
group by month(bc.bill_date), i.item_name
)
select *
from (
select *,
rank() over (partition by month_no order by total_qty desc) as rnk_desc, 
rank() over (partition by month_no order by total_qty asc) as rnk_asc 
from monthly_items
) x
where rnk_desc = 1 or rnk_asc = 1 
order by month_no; 

with bill_values as (
select
u.user_id,
bc.bill_id,
month(bc.bill_date) as month_no,
sum(bc.item_quantity * i.item_rate) as bill_amount
from booking_commercials bc
join bookings b on bc.booking_id = b.booking_id
join users u on b.user_id = u.user_id
join items i on bc.item_id = i.item_id
where year(bc.bill_date) = 2021
group by u.user_id, bc.bill_id, month(bc.bill_date)
)
select *
from (
select *,
dense_rank() over (partition by month_no order by bill_amount desc) as rnk 
from bill_values
) t
where rnk = 2 
order by month_no;