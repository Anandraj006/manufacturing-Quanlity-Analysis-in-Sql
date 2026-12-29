create database  Manufacturing_Quality_Defect_Tracking
use Manufacturing_Quality_Defect_Tracking;
-- 1. Retrieve all machines from machines.csv that are currently marked
-- as Active and were installed prior to the year 2018, sorted by installation year ascending.
select machine_id,machine_name , machine_type,install_year 
from machines
order by install_year asc ;

-- 2. List all products in products.csv with a unit_cost
-- greater than 150.00, ordered from highest to lowest unit cost.
select product_id,product_name , product_category, unit_manufacturing_cost_inr 
from products
where unit_manufacturing_cost_inr  > 150 
order by unit_manufacturing_cost_inr  desc ;

 -- 3 Identify all defect types in defect_types.csv classified
-- under Critical severity where reworkable is marked as false/no.
select * from  defect_types 
where severity = 'Critical' AND is_reworkable = 0 ;

--  4. Retrieve all production batches from production_batches.csv
--  operated during the Night shift
select pb.batch_id,
    m.machine_name,
    m.machine_type,
    pb.production_date,
    pb.shift
FROM production_batches pb
INNER JOIN machines m
ON pb.machine_id = m.machine_id
where shift = 'shift C (Night)'
order by production_date desc ;

-- 5 Extract all records from quality_inspections.csv where the
-- inspection status is Failed and defect_count is at least 10, sorted by inspection_date descending.
select * from quality_inspections 
where inspection_status = "Fail" AND defective_qty < 10 
order by inspection_date desc ;

-- 6. Generate a distinct list of all inspector_id values who conducted
-- quality checks during the first quarter of the calendar year.
select distinct inspector_id 
from quality_inspections 
where month(inspection_date) Between 1 AND 3 
order by inspector_id desc 

-- 7. Calculate the total produced_qty , total number of batches, and
-- average operator_count grouped by shift .
select
	production_date , 
	shift ,
    sum(   actual_produced_qty) as Total_Production,
	count(distinct batch_id) as Total_Batches
from production_batches 
group by production_date,shift
order by shift ;

-- 8. Count the total number of machines assigned to each
-- dept_id and filter using HAVING to display only departments managing less than 4 machines.
select 
	d.department_id ,
    d.department_name,
    count(m.machine_id) as total_Machine
from departments d 
LEFT JOIN machines  m on d.department_id = m.department_id
GROUP BY
    d.department_id,
    d.department_name
HAVING COUNT(machine_id) < 4;

-- 9. Aggregate total defect_count defect_id in quality_inspections.csv , 
-- returning only defects with over 100 total
select 
	rr.defect_code,
    dt.defect_name,
    dt.defect_category,
    count(rr.defect_code) as Total_Defect
from defect_types dt join rejection_records rr 
on dt.defect_code = rr.defect_code  
group by 
	rr.defect_code, 
    dt.defect_name ,
    dt.defect_category
HAVING Total_Defect > 100
order by Total_Defect  desc ;

-- 10 Group quality inspections by inspector_id to
-- compute total inspections performed, total passing checked, and average defects found per
-- inspection.
select 
    inspector_id ,
    count(inspection_id) as Total_inspections,
    sum(passed_qty) as Total_Passing_Quanlity,
    avg(defective_qty) as Average_defects_per_inspection
from quality_inspections 
group by 
    inspector_id ;
    
-- 11.  Calculate total rework_qty , sum of rework_hours , and
-- total rework_cost grouped 
select 
	rr.defect_code,
    dt.defect_name,
    dt.defect_category,
    sum(rr.rework_qty) as rework_Quanlity,
    sum(rr.rework_hours) as Rework_House,
    rr.rework_cost_inr as Rework_cost
from rework_records rr 
	join defect_types dt 
	on rr.defect_code = dt.defect_code 
group by 
	rr.defect_code,
    dt.defect_name,
    dt.defect_category, 
    rr.rework_cost_inr  
order by 
	rr.rework_cost_inr desc ;
    
-- 12. Summarize total rejected_qty and total scrap_cost per
-- disposition category in rejection_records.csv , filtering for dispositions exceeding 5,000 in 
-- scrap cost.
select 
    dt.defect_name ,
    dt.defect_category,
    sum(rr.rejected_qty) as Rejected_Quanlity,
    sum(dt.base_scrap_cost_inr) as Basic_Cost,
    sum(rr.scrap_cost_inr) as Scrap_Cost
from defect_types dt 
join rejection_records rr
on dt.defect_code = rr.defect_code 
group by 
	defect_name ,
    defect_category;

-- 13 Group production_batches.csv by production_date
-- and product_id to find dates where combined daily production fell below 500 units.
select 
	production_date ,
	product_id,
    sum(actual_produced_qty) as Total_Production
from  production_batches 
group by 
	production_date ,
	product_id
having Total_Production < 500 ;

-- Join production_batches.csv with
-- departments.csv to report total produced quantity and batch count per dept_name ,
-- plant_location , and supervisor_name .

select 
	pb.batch_id,
    pb.shift,
    d.department_id,
    d.department_name,
    d.plant_location,
    d.supervisor_name,
    sum(pb.actual_produced_qty) as Total_Production
from production_batches pb join departments d 
on  pb.department_id = d.department_id
group by  
	pb.batch_id,
    pb.shift,
    d.department_id,
    d.department_name,
    d.plant_location,
    d.supervisor_name ;
    
-- 15.  Join quality_inspections.csv ,
-- production_batches.csv , and machines.csv to determine total defects recorded per machine
-- manufacturer and machine_type .
select 
	m.machine_id,
	m.machine_name,
    m.machine_type,
    sum(qi.defective_qty) as Total_defect
from quality_inspections qi inner join production_batches pb 
on qi.batch_id = pb.batch_id 
inner join machines m on pb.machine_id = m.machine_id
group by 
	m.machine_id,
	m.machine_name,
    m.machine_type
order by  Total_defect desc ;

-- 16. Combine quality_inspections.csv ,
-- production_batches.csv , products.csv , and defect_types.csv to show total defects by
-- product category and defect_name     
select  DISTINCT
	    p.product_category,
	    dt.defect_name ,
        dt.defect_category,
       sum(rr.rejected_qty) as Total_defect_Quanality,
       count(rr.rejection_id) as Tota_defect_count
from quality_inspections qi 
inner join production_batches pb 
	on qi.batch_id = pb.batch_id 
inner join products p
	on p.product_id = pb.product_id
inner join  rejection_records rr
	on qi.batch_id = rr.batch_id 
inner join defect_types dt
	on rr.defect_code = dt.defect_code 
group by 
	   p.product_category,
	   dt.defect_name ,
       dt.defect_category
order by Total_defect_Quanality desc ;

-- 17. Perform a LEFT JOIN from machines.csv
-- to production_batches.csv and quality_inspections.csv to identify machines that have
-- zero recorded defects.
select 
	m.machine_id,
    m.machine_name,
    m.machine_type,
	coalesce(count(qi.defective_qty), 0) AS total_defects
from machines m left join production_batches pb
	on m.machine_id = pb.machine_id
left join quality_inspections qi 
	on  pb.batch_id = qi.batch_id 
group by 
	machine_id,
    machine_name,
    m.machine_type
HAVING COALESCE(SUM(qi.defective_qty), 0) = 0;

-- 18 Use a LEFT JOIN between
-- production_batches.csv and quality_inspections.csv to find any production batches that
-- have no matching inspection record.
SELECT
    pb.batch_id,
    pb.product_id,
    pb.production_date,
    pb.shift,
    pb.actual_produced_qty
FROM production_batches pb
LEFT JOIN quality_inspections qi
    ON pb.batch_id = qi.batch_id
WHERE qi.inspection_id IS NULL;

-- 20. Join rework_records.csv ,
-- production_batches.csv , and departments.csv to calculate total rework hours and rework
-- costs incurred by each department.
SELECT
    d.department_id,
    d.department_name,
	ROUND(SUM(rr.rework_hours) / 60, 2) AS total_rework_hours,
    SUM(rr.rework_cost_inr) AS total_rework_cost
FROM rework_records rr
INNER JOIN production_batches pb
    ON rr.batch_id = pb.batch_id
INNER JOIN departments d
    ON pb.department_id = d.department_id
GROUP BY
    d.department_id,
    d.department_name
ORDER BY total_rework_cost DESC;

-- 21. Join rejection_records.csv ,
-- production_batches.csv , and products.csv to compute total rejected units, total
-- scrap_cost , and theoretical lost production value ( rejected_qty × unit_cost ).
SELECT
    p.product_id,
    p.product_name,
    p.product_category,
    SUM(rr.rejected_qty) AS total_rejected_units,
    SUM(rr.scrap_cost_inr) AS total_scrap_cost,
    SUM(rr.rejected_qty * p.unit_manufacturing_cost_inr)
        AS theoretical_lost_production_value
FROM rejection_records rr
INNER JOIN production_batches pb
    ON rr.batch_id = pb.batch_id
INNER JOIN products p
    ON pb.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.product_category
ORDER BY total_scrap_cost DESC;

-- 2. Create a unified view joining production_batches.csv ,
-- products.csv , departments.csv , and machines.csv displaying batch code, product name,
-- department, machine name, and produced quantity.

SELECT
    pb.batch_id,
    pb.shift,
    p.product_name,
    d.department_name,
    m.machine_name,
    pb.actual_produced_qty AS produced_quantity
FROM production_batches pb
INNER JOIN products p
    ON pb.product_id = p.product_id
INNER JOIN departments d
    ON pb.department_id = d.department_id
INNER JOIN machines m
    ON pb.machine_id = m.machine_id;

 -- 22. Using a subquery, identify all rejection records where
--   scrap_cost exceeds the overall average scrap_cost across the entire company.
select 
	rejection_id,
    batch_id,
    rejected_qty,
    defect_code,
    scrap_cost_inr
from rejection_records 
where scrap_cost_inr > (
	select AVG(scrap_cost_inr)
    from rejection_records 
) ;

-- 23.  Use a CTE to aggregate daily production per product and
-- compare it against target_daily_qty in products.csv , listing products that missed their daily
-- target on more than 5 days.
with daily_production as (
	select 
		product_id,
		production_date,
		sum(actual_produced_qty) as Total_daily_production
	from production_batches 
	group by 
		product_id,
		production_date
),
missed_targets as (
select
	dp.product_id, 
    p.product_name,
	dp.production_date,
    pd.planned_quantity,
   	dp.Total_daily_production
from  daily_production dp 
inner join products p 
	on dp.product_id = p.product_id  
inner join production_batches  pd
    ON dp.product_id = pd.product_id
where dp.Total_daily_production < pd.planned_quantity
order by 
	dp.product_id , 
    p.product_name,
	dp.production_date,
	pd.planned_quantity,
   	dp.Total_daily_production
)
select 
	product_id,
    product_name,
    count(*) as missed_target_days
from missed_targets
group by 
	product_id,
    product_name
HAVING COUNT(*) > 5
ORDER BY missed_target_days DESC;

-- 24 Build a CTE calculating the defect rate ( total_defects /total_sample_size ) per machine, 
-- then filter for machines whose 
-- defect rate exceeds the plantwide average defect rate.
with machine_defect_rate as(
	select 
		 m.machine_id,
		 m.machine_name,
		 sum(qi.defective_qty) as Total_defects,
		 sum(qi.inspected_qty) as Total_inspected_Quantity,
		 round(sum(qi.defective_qty) * 1.0 / NULLIF(sum(qi.inspected_qty),0),3) as  Defect_rate
     from production_batches pb 
     inner join machines m 
		on pb.machine_id = m.machine_id 
	inner join quality_inspections qi 
		 on  pb.batch_id = qi.batch_id 
	group by 
	 m.machine_id,
	 m.machine_name
),
plantwide_average as (
	select 
		sum(total_defects) * 1.0 / NULLIF(sum(Total_inspected_Quantity),0) as Avg_defect_rate
        from machine_defect_rate 
)
SELECT
    md.machine_id,
    md.machine_name,
    md.total_defects,
    md.Total_inspected_Quantity,
    ROUND(md.defect_rate * 100, 2)
        AS defect_percentage,
	ROUND(pw.Avg_defect_rate * 100, 2)
        AS plantwide_defect_percentage
FROM machine_defect_rate md
CROSS JOIN plantwide_average pw
WHERE md.defect_rate > pw.Avg_defect_rate
ORDER BY md.defect_rate DESC;

-- 25 Using a CTE, calculate the average rework_cost
-- per reworked unit ( SUM(rework_cost) / SUM(rework_qty) ) for each defect_id and join with
-- defect_types.csv to rank the most expensive defects to fix
with defect_rework_cost as (
	select 
		defect_code,
		sum(rework_cost_inr) as TotaL_Rework_cost,
		sum(rework_qty) as Total_rework_Quantity,
		round(sum(rework_cost_inr) / NULLIF(sum(rework_qty),0),2) as Average_Rework_cost 
	 from rework_records 
     group by 
		defect_code 
)
select 
	dt.defect_code,
    dt.defect_name,
    dt.defect_category,
    drc.Total_Rework_cost,
    drc.Total_rework_Quantity,
    drc.Average_Rework_cost
from defect_rework_cost drc join defect_types dt
	on drc.defect_code = dt.defect_code 
order by Average_Rework_cost desc
	
-- 26  Use IN or EXISTS subqueries to find
-- batch_id records that appear in both 
-- rework_records.csv and rejection_records.csv

select distinct batch_id  
from rework_records 
where batch_id in (
	select batch_id 
    from rework_records
);    
SELECT DISTINCT rr.batch_id
FROM rework_records rr
WHERE EXISTS (
    SELECT 1
    FROM rejection_records rj
    WHERE rj.batch_id = rr.batch_id
);

-- 27 Create two CTEs—one summarizing total
-- production per supervisor and another summarizing total scrap cost per supervisor—and join
-- them to compute scrap cost per 1,000 units produced.
with supervisor_production as (
	select  
		department_name,
		supervisor_name,
		sum(pb.actual_produced_qty) as Total_Production
	from  production_batches pb join departments d 
		on pb.department_id = d.department_id
	group by 
		department_name,
		supervisor_name
),
supervisor_scrap as (
	select 	
		d.department_name,
		d.supervisor_name,
		sum(rr.scrap_cost_inr) as Total_scrap_cost 
	from rejection_records  rr join production_batches pb
		on rr.batch_id = pb.batch_id 
	join departments d
		ON pb.department_id = d.department_id
	group by 
		d.department_name,
		d.supervisor_name
)
select
	sp.department_name,
    sp.supervisor_name,
	sp.Total_Production,
    ss.Total_scrap_cost,
    round(
		(ss.Total_scrap_cost / NULLIF(sp.Total_Production,0))* 1000,2
    ) 
		as scrap_cost_per_1000_units
from supervisor_production sp join supervisor_scrap ss
	 on sp.supervisor_name = ss.supervisor_name
order by scrap_cost_per_1000_units desc;
	
-- 28 Using a CTE, compute units produced per
-- operator ( produced_qty / operator_count ) for every batch and isolate batches performing in
-- the bottom 10% of labor productivity.
WITH batch_productivity AS (
    SELECT
        batch_id,
        actual_produced_qty AS produced_qty
    FROM production_batches
),

productivity_ranking AS (
    SELECT
        batch_id,
        produced_qty,
        PERCENT_RANK() OVER (
            ORDER BY produced_qty ASC
        ) AS productivity_rank
    FROM batch_productivity
)

SELECT
    batch_id,
    produced_qty,
    ROUND(productivity_rank * 100, 2) AS productivity_percentile
FROM productivity_ranking
WHERE productivity_rank <= 0.10
ORDER BY produced_qty ASC;

 -- 29 Use DENSE_RANK() OVER (PARTITION BY dept_id ORDER
-- BY total_defects DESC) to identify the top three most frequent defects within each department.    
with department_defects as (
	select 
		d.department_id,
		d.department_name,
		dt.defect_code,
		dt.defect_name,
		sum(rr.rejected_qty) as Total_defects
	from rejection_records rr join production_batches pb
		 on  pb.batch_id = rr.batch_id 
	join departments d 
		on pb.department_id = d.department_id 
	join defect_types dt 
		on rr.defect_code = dt.defect_code 
	group by 
			d.department_id,
			d.department_name,
			dt.defect_code,
			dt.defect_name
),
defect_Ranking as (
	select 
		department_id,
        department_name,
        defect_code,
        defect_name,
        Total_defects,
        DENSE_RANK()over(partition by department_id order by Total_defects desc) as Defect_Rank
	from department_defects
)
SELECT
    department_id,
    department_name,
    defect_code,
    defect_name,
    total_defects,
    defect_Rank
FROM defect_Ranking
WHERE defect_Rank <= 3
ORDER BY
    department_id,
    defect_Rank;
    
-- 30 Rank machines within each plant_location
-- based on total rejected quantity using RANK() .


-- 31 Use SUM(scrap_cost) OVER (ORDER BY rejection_month
-- ROWS UNBOUNDED PRECEDING) to generate a running cumulative total of financial scrap losses
-- across months
with monthly_scrap as (
	select
		date_format(rejection_date ,'%Y-%m') as Rejection_month,
		sum(scrap_cost_inr) as Total_Scrap_Cost
   from rejection_records
   GROUP BY DATE_FORMAT(rejection_date, '%Y-%m')
)
select
	rejection_month,
    Total_Scrap_Cost,
    sum(Total_Scrap_Cost) 
		over(order by rejection_month
		ROWS UNBOUNDED PRECEDING) as cumulative_scrap_loss
from monthly_scrap
order by rejection_month;

-- 32 Apply LAG(daily_qty) OVER (PARTITION BY product_id
-- ORDER BY production_date) to calculate daily production volume changes for each product.
with daily_production as (
		select 
			product_id,
            production_date,
            sum(actual_produced_qty) as Darily_Total_Quanlity
		from production_batches 
        group by 
			product_id,
            production_date
),
production_comparison as (
	select 
		product_id,
        production_date,
        Darily_Total_Quanlity,
        LAG(darily_Total_Quanlity) over(
			partition by product_id 
            order by production_date) as Previous_day_Quanlity
	from daily_production 
)

select 
	product_id,
	production_date,
    Previous_day_Quanlity,
	Darily_Total_Quanlity,
    Darily_Total_Quanlity -  Previous_day_Quanlity as Production_change
from  production_comparison
order by 
	product_id,
	production_date;
    
-- 33.Use DATEDIFF alongside window functions to compare
-- each inspector's average inspection lag ( inspection_date − production_date ) against the
-- overall team average
with inspection_Lags as  (
	select 
		qi.inspection_id,
        qi.inspector_id,
		qi.inspection_date,
		pb.production_date,
		DATEDIFF(
			qi.inspection_date,
			pb.production_date
		) as inspection_Lags,
		AVG(
			DATEDIFF(qi.inspection_date, 
					pb.production_date
                    )
		) OVER () AS Team_avg_lag
	from quality_inspections qi
	JOIN production_batches pb
		ON qi.batch_id = pb.batch_id
),

inspector_average AS (
    SELECT
        inspector_id,
        AVG(inspection_Lags) AS Avg_inspection_lag,
        MAX(Team_avg_lag) AS Team_avg_lag
    FROM inspection_Lags
    GROUP BY inspector_id
)

SELECT
    inspector_id,
    ROUND(avg_inspection_lag, 2) AS Avg_inspection_lag,
    ROUND(team_avg_lag, 2) AS Team_avg_lag,

    ROUND(
        Avg_inspection_lag - Team_avg_lag,
        2
    ) AS difference_from_team_avg,

    CASE
        WHEN Avg_inspection_lag > team_avg_lag
            THEN 'Above Team Average'
        WHEN Avg_inspection_lag < team_avg_lag
            THEN 'Below Team Average'
        ELSE 'Equal to Team Average'
    END AS inspection_performance
FROM inspector_average
ORDER BY Avg_inspection_lag;

-- 34  Use SUM(rework_hours) OVER () to
-- calculate each department's percentage 
-- share of total company-wide rework labor hours.
with department_rework as (
	select 
		d.department_id,
        d.department_name,
        sum(rr.rework_hours) / 60 as Total_Rework_Hours
	from departments d join production_batches pb 
		 on d.department_id= pb.department_id
	join  rework_records rr
		on pb.batch_id = rr.batch_id 
	group by 
		department_id,
        department_name
)
select 
	department_id,
    department_Name,
    round(Total_Rework_Hours,2) as Total_Rework_Hours,
    round(Total_rework_Hours * 100 / sum(Total_Rework_Hours)
			over(),2) as Percentage_share
from department_rework 
order by Percentage_share desc;

-- 35. Compute a 7-batch rolling average of defect_count per
-- machine ordered by inspection_date using AVG() OVER (PARTITION BY machine_id ORDER
-- BY inspection_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
with machine_defect as (
	select 
		machine_id,
        inspection_id,
        inspection_date,
        defective_qty as Defect_Count
	from quality_inspections qi join production_batches pb 
		 on  qi.batch_id = pb.batch_id
)
select 
	machine_id,
	inspection_id,
	inspection_date,
	Defect_Count,
    round(avg(Defect_Count) over(partition by machine_id order by inspection_date 
			ROWS Between 6 PRECEDING AND CURRENT ROW),2) as rolling_avg_defects
FROM machine_defect
ORDER BY
	machine_id,
	inspection_date;
    
-- 36.Use FIRST_VALUE() and LAST_VALUE()
-- over inspection dates partitioned by machine_id to track the earliest and most recent defect
-- types logged on each machine.

 WITH machine_defects AS (
    SELECT
        pb.machine_id,
        rr.batch_id,
        rr.defect_code,
        dt.defect_name,
        rr.rework_date AS inspection_date
    FROM production_batches pb
    JOIN rework_records rr
        ON pb.batch_id = rr.batch_id
    JOIN defect_types dt
        ON rr.defect_code = dt.defect_code
)
SELECT
    machine_id,
    batch_id,
    defect_code,
    defect_name,
    inspection_date,

    FIRST_VALUE(defect_name) OVER (
        PARTITION BY machine_id
        ORDER BY inspection_date
    ) AS earliest_defect_type,

    LAST_VALUE(defect_name) OVER (
        PARTITION BY machine_id
        ORDER BY inspection_date
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND UNBOUNDED FOLLOWING
    ) AS latest_defect_type
FROM machine_defects
ORDER BY
    machine_id,
    inspection_date;
    
-- 37 Use a CASE statement on install_year to group
-- machines into Legacy (Before 2015) , Mid-Life (2015–2019) , and Modern (2020+) , then
-- compare average defect counts across tiers.
with machine_defects as (
	select 
		m.machine_id,
        m.machine_name,
        m.install_year,
        
        case 
			when install_year < 2015
				 then 'Legacy'
			when install_year between 2015  and 2019
				then 'Mid-life'
			else 'Modern'
		end as machine_tire,
		qi.inspection_id,
        qi.defective_qty
	from machines m 
    join production_batches pb
		on m.machine_id = pb.machine_id
	join  quality_inspections qi
		on pb.batch_id = qi.batch_id
)
select 
	machine_tire,
    count(distinct machine_id) as Total_machine,
    count(inspection_id) as Total_inspection ,
    sum(defective_qty) as Total_defect,
    round(avg(defective_qty),2) as Average_Defect_Count
from machine_defects 
group by 
	machine_tire
order by 
	case machine_tire
		WHEN 'Legacy' THEN 1
        WHEN 'Mid-Life' THEN 2
        WHEN 'Modern' THEN 3
	end;


--  38 Classify every inspected batch as Zero-Defect (0 defects),
-- Acceptable (1–5 defects), Warning (6–15 defects), or Critical Failure (>15 defects), and
-- count batches per tier by shift.
with batch_defects as (
	select 
		pb.batch_id,
        pb.shift,
        sum(qi.defective_qty) as defect_count
	from production_batches pb 
    join quality_inspections qi 
		on  pb.batch_id = qi.batch_id
	 GROUP BY
        pb.batch_id,
        pb.shift
),
defect_classification as (
	select 
		batch_id,
        shift,
        defect_count,
        case 
			when defect_count = 0
				then 'Zero defects'
			when defect_count between 1 and 5 
				then 'Acceptable'
			when defect_count between 6 and 15 
				then 'Warning'
			when defect_count > 15 
				then 'Critical Failure'
			end as defect_tier
	from batch_defects 
)
select 
	shift,
    defect_tier,
    count(distinct batch_id) as Total_batch
from defect_classification	
group by 
	shift,
    defect_tier
order by 
	shift,
    CASE defect_tier
        WHEN 'Zero-Defect' THEN 1
        WHEN 'Acceptable' THEN 2
        WHEN 'Warning' THEN 3
        WHEN 'Critical Failure' THEN 4
    END;
    
-- 39 Use conditional aggregation ( SUM(CASE WHEN
-- d.reworkable = 'Yes' THEN ... ELSE 0 END) ) to compare total defect counts between
-- reworkable and non-reworkable issues per product category.

WITH all_defects AS (
    SELECT
        pb.product_id,
        rr.defect_code,
        rr.rework_qty AS defect_qty
    FROM production_batches pb
    JOIN rework_records rr
        ON pb.batch_id = rr.batch_id

    UNION ALL

    SELECT
        pb.product_id,
        rj.defect_code,
        rj.rejected_qty AS defect_qty
    FROM production_batches pb
    JOIN rejection_records rj
        ON pb.batch_id = rj.batch_id
)

SELECT
    p.product_category,

    SUM(
        CASE
            WHEN d.is_reworkable = 'Yes'
                THEN ad.defect_qty
            ELSE 0
        END
    ) AS reworkable_defects,

    SUM(
        CASE
            WHEN d.is_reworkable = 'No'
                THEN ad.defect_qty
            ELSE 0
        END
    ) AS non_reworkable_defects,

    SUM(ad.defect_qty) AS total_defects,
    SUM(ad.defect_qty) - SUM(
        CASE
            WHEN d.is_reworkable = 'No'
                THEN ad.defect_qty
            ELSE 0
        END
    ) as Actual_total_product
    

FROM all_defects ad

JOIN products p
    ON ad.product_id = p.product_id

JOIN defect_types d
    ON ad.defect_code = d.defect_code

GROUP BY
    p.product_category

ORDER BY
    total_defects DESC;

-- 40 Calculate each inspector's pass-to-fail ratio using CASE WHEN
-- status = 'Passed' THEN 1 ELSE 0 END to detect potential leniency or overly strict grading
-- patterns for HR review.
SELECT
    inspector_id,
    COUNT(inspection_id) AS total_inspections,
    SUM(
        CASE
            WHEN inspection_status = 'Passed'
                THEN 1
            ELSE 0
        END
    ) AS passed_inspections,
    SUM(
        CASE
            WHEN inspection_status <> 'Passed'
                THEN 1
            ELSE 0
        END
    ) AS failed_inspections,
    ROUND(
        SUM(
            CASE
                WHEN inspection_status = 'Passed'
                    THEN 1
                ELSE 0
            END
        ) /
        NULLIF(
            SUM(
                CASE
                    WHEN inspection_status <> 'Passed'
                        THEN 1
                    ELSE 0
                END
            ),
            0
        ),
        2
    ) AS pass_to_fail_ratio
FROM quality_inspections
GROUP BY inspector_id
ORDER BY pass_to_fail_ratio DESC;


select * from departments;
select * from products;
select * from machines;
select * from production_batches ;
select * from rework_records ;
select * from defect_types ;
select * from quality_inspections ;
select * from rejection_records;
