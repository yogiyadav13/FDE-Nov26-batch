Select * from human_reviews;
Select * from validation_rules;

Select distinct sc.case_id as case_returned,
hr.review_id as review_id,
hr.triggered_rule_id as rule_id,
vr.condition_text as rule_info
from support_cases as sc
left join human_reviews hr
ON hr.case_id = sc.case_id
  AND hr.triggered_rule_id IS NOT NULL
   JOIN validation_rules as vr
  on hr.triggered_rule_id = vr.rule_id;
  
  
  
  -- Which cases has nobody reviewed yet ?
  -- Explain- if a caseid= 001 is not present inside human_reviews table
  -- this means that no human has reviewed this particular case
  
  Select sc.case_id,sc.case_type,sc.review_status
  from support_cases as sc
  where NOT EXISTS(
	Select 1
    From human_reviews as hr
    where hr.case_id = sc.case_id
  );
  
  Select count(*)
  from support_cases as sc
  where NOT EXISTS(
	Select 1
    From human_reviews as hr
    where hr.case_id = sc.case_id
  );
  
Select count(*)
  from support_cases as sc
  where EXISTS(
	Select 100
    From human_reviews as hr
    where hr.case_id = sc.case_id
  );
  
  
  -- How many reviews were triggered by each validation rule
  
  -- table: human_reviews
  -- coloumn : triggered_rule_id
  
  -- small problem: Count reviews per rule_id
	-- rule_id1 = totalcount
    -- rule_id2 = total count
    
    WITH rule_usage AS(
    Select triggered_rule_id, count(*) as total_reviews
    from human_reviews
    where triggered_rule_id IS NOT NULL
	group by triggered_rule_id
    order by triggered_rule_id DESC
    )
    Select 
    vr.rule_id, 
    vr.failure_route, 
    coalesce(ru.total_reviews,0)
    from validation_rules AS vr
    LEFT JOIN rule_usage as ru
    on ru.triggered_rule_id = vr.rule_id
    order by ru.total_reviews;

-- COALESCE is a keyword which helps us to return first value which is not null from the list

select COALESCE(NULL,NULL,10,20);


-- Homework : How to write the above query without taking help of CTE


-- For every support case, 
-- can you tell me which is the latest human review and what decision was made?

SELECT. -- returning the latest review time for a particular case
	case_id,
	review_id,
    reviewed_at,
    decision,
    ROW_NUMBER() OVER(
		partition by case_id
        order by reviewed_at desc, review_id desc
    )AS review_number
    FROM human_reviews
    WHERE case_id ='MCS-000002';
    
    
    SELECT
	case_id,
	review_id,
    reviewed_at,
    decision,
    ROW_NUMBER() OVER(
		partition by case_id
        order by reviewed_at desc, review_id desc
    )AS review_number
    FROM human_reviews;
    
    WITH ranked_reviews AS (SELECT
	case_id,
	review_id,
    reviewed_at,
    decision,
    ROW_NUMBER() OVER(
		partition by case_id
        order by reviewed_at desc, review_id desc
    )AS review_number
    FROM human_reviews)
    Select case_id,review_id,reviewed_at, decision 
    from ranked_reviews where review_number=1;
