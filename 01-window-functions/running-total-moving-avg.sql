  select *,
  sum(amount) over(partition by member_id order by pay_date) as running_total,
  Round(avg(amount) over(partition by member_id order by pay_date rows between 2 Preceding and current row), 2) as moving_avg_3
  from payments
  order by member_id, pay_date
  
