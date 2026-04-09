select
sales_channel,
sum(amount) as revenue
from clinic_sales
where year(datetime) = 2021
group by sales_channel;

select
uid,
sum(amount) as total_spent
from clinic_sales
where year(datetime) = 2021
group by uid
order by total_spent desc
limit 10;

with monthly_revenue as (
select month(datetime) as month_no, sum(amount) as revenue
from clinic_sales
where year(datetime) = 2021
group by month(datetime)
),
monthly_expense as (
select month(datetime) as month_no, sum(amount) as expense
from expenses
where year(datetime) = 2021
group by month(datetime)
)
select
r.month_no,
r.revenue,
coalesce(e.expense, 0) as expense, 
r.revenue - coalesce(e.expense, 0) as profit,
case when r.revenue - coalesce(e.expense, 0) > 0 then 'profitable' else 'not-profitable' end as status
from monthly_revenue r
left join monthly_expense e on r.month_no = e.month_no
order by r.month_no;

with clinic_profit as (
select
c.city,
cs.cid,
sum(cs.amount) as revenue,
coalesce(sum(ex.amount),0) as expense,
sum(cs.amount) - coalesce(sum(ex.amount),0) as profit
from clinics c
join clinic_sales cs on c.cid = cs.cid
left join expenses ex on c.cid = ex.cid and month(ex.datetime) = 9 and year(ex.datetime) = 2021
where month(cs.datetime) = 9 and year(cs.datetime) = 2021
group by c.city, cs.cid
)
select city, cid, profit
from (
select *, rank() over (partition by city order by profit desc) as rnk 
from clinic_profit
) t
where rnk = 1;

with state_profit as (
select
c.state,
cs.cid,
sum(cs.amount) as revenue,
coalesce(sum(ex.amount),0) as expense,
sum(cs.amount) - coalesce(sum(ex.amount),0) as profit
from clinics c
join clinic_sales cs on c.cid = cs.cid
left join expenses ex on c.cid = ex.cid and month(ex.datetime) = 9 and year(ex.datetime) = 2021
where month(cs.datetime) = 9 and year(cs.datetime) = 2021
group by c.state, cs.cid
)
select state, cid, profit
from (
select *, dense_rank() over (partition by state order by profit asc) as rnk 
from state_profit
) t
where rnk = 2; 