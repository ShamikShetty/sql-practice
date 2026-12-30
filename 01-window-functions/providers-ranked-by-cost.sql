with totals as (
Select provider_id, Sum(paid_amount) as Total_paid
from provider_claims
Group by provider_id
)
Select provider_id, total_paid,
Rank() over (order by total_paid desc) as rnk
from totals
order by rnk, provider_id
