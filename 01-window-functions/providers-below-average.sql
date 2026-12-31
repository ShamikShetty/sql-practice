with totals as (
Select provider_id, sum(paid_amount) as total_paid
from provider_claims
group by provider_id
)
Select provider_id, total_paid
from totals
where total_paid < (select avg(total_paid) from totals)
order by provider_id;
