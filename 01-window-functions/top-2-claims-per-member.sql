select claim_id, member_id, paid_amount
from( 
select *,
Dense_Rank() over(partition by member_id order by paid_amount desc) as Top_2
from claims_paid) as cp
where Top_2 <=2
order by member_id, paid_amount desc;
