Use meridian_retail;

Select * from orders;

-- Question = Tell me the count of cases where customers have mentioned ' packages ' in the question

-- First step should to think the table we want to query - support_cases
-- Next step is to look for the coloumn that we want to see

Select * from support_cases;

Select count(*) from support_cases
where customer_question LIKE '%Package%';

-- Provide me with most recent 5 customer questions which contains 'package' 

Select * from support_cases
where customer_question LIKE '%Package%'
order by received_at desc
limit 5;


-- How many cases did our human reviewer looked at?

Select count(*) from human_reviews;  -- 10,000 entries 

Select * from human_reviews;

Select count(distinct case_id) as review_events from human_reviews; -- 8000 entries 

-- Conclusion : 2000 entries which are duplicate


-------------------------- Bucketisation = Group BY -------------------

-- i want to understand how many records are there in approved buckets, escalated bucket, rejected buckets, needs_info

Select * from human_reviews;

-- output 
--  approved = 1200
-- rejected = 2000
-- escalated = 30000

Select decision, count(*) as decision_count
from human_reviews
group by decision;

-- Error Code: 1055. Expression #2 of SELECT list is not in GROUP BY clause and contains non aggregated column 'meridian_retail.human_reviews.review_id' which is not functionally dependent on columns in GROUP BY clause; this is incompatible with sql_mode=only_full_group_by

-- Question = i want to have products which have more than 1200 orders in overall

Select * from orders;

-- Wrong query as where works on indicidual roiws and not on grouped data
Select product, count(*) as order_count from orders
group by product
where order_count > 1200;


-- Correct query using Having if i need to put a condition on grouped data
Select product, count(*) as order_count from orders
group by product
having order_count > 40000;

-- Group by will also count null and put them separately

-- Joins

Select *
from support_cases
inner join human_reviews; 

Select count(*) from support_cases; -- 25000
Select count(*) from human_reviews; -- 10000

Select count(*) 
from support_cases
inner join human_reviews;  -- '250000000'

-- Ques - I wanted a case_id in support_case to be mapped in human_reviews
-- For a case_id, i want to see review_status, review_id and decision

Select sc.case_id, review_status,review_id, decision
from support_cases sc
Inner join human_reviews as hr
on hr.case_id = sc.case_id;

-- Output of a join command is also a table

-- Tell me the output for this query

SELECT sc.case_id, sc.review_status, hr.review_id, hr.decision
FROM support_cases AS sc
LEFT JOIN human_reviews AS hr
  ON hr.case_id = sc.case_id
WHERE sc.case_id IN ('MCS-501', 'MCS-502')
ORDER BY sc.case_id;


-- case with two reviews

SELECT case_id, review_id, decision
FROM human_reviews
WHERE case_id = 'MCS-000008'
ORDER BY review_id;

-- Question - How many different cases have been reviewed?

Select count(*) as reviewed_cases
from issue_records as ir
inner join human_reviews as hr
on hr.case_id = ir.case_id; -- 10,000 reviewed cases


SELECT COUNT(*) AS joined_rows,
       COUNT(DISTINCT ir.case_id) AS reviewed_cases
FROM issue_records AS ir
INNER JOIN human_reviews AS hr
  ON hr.case_id = ir.case_id;
  
-- Homework = 
-- I want you to people to use left join and display the difference between the total counted rows and the distinct case_ids

-- Tell me support case with human_review and which 
-- validation rule triggered that support case.

SELECT COUNT(*) AS rows_returned
FROM support_cases AS sc
LEFT JOIN human_reviews AS hr
  ON hr.case_id = sc.case_id
  WHERE hr.triggered_rule_id IS NOT NULL;
  
Select * from human_reviews;

SELECT COUNT(DISTINCT sc.case_id) AS cases_kept,
       COUNT(hr.review_id) AS rule_named_reviews
FROM support_cases AS sc
LEFT JOIN human_reviews AS hr
  ON hr.case_id = sc.case_id
  AND hr.triggered_rule_id IS NOT NULL;
  
  --  Filter on the RIGHT-hand table of a LEFT JOIN?
    -- in WHERE -> the unmatched rows vanish (it becomes an INNER JOIN)
   -- in ON    -> every row stays, only the matches are filtered
