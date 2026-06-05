-------------------------------------------------
------------  HR DATA ANALYSIS   ---------------
-------------------------------------------------
select * from hr_data

----- Q1. List all active employees with their name, department, position and salary.

SELECT "Employee_Name", "Department", "Position", "Salary"
FROM hr_data
WHERE "EmploymentStatus" = 'Active'

-- Q2. How many employees are there in each department?

select "Department",count("Employee_Name")
from hr_Data
group by "Department"

-- Q3. How many employees were hired each year?

select extract(year from "DateofHire") as hire_year, count(*) as total_hired
from hr_Data
group by hire_year
order by hire_year

-- Q4. Find all employees who were terminated for cause.

select "Employee_Name"
from hr_data
where 'TermReason' != 'N/A-StillEmployed'

-- Q5. Which recruitment sources were used and how many employees came from each?
select "RecruitmentSource",count("Employee_Name") as total_emp
from hr_data
group by "RecruitmentSource"
order by tot
select "RecruitmentSource",count("Employee_Name") as total_hired
from hr_data
group by "RecruitmentSource"
order by total_hired desc

--Q6. What is the attrition rate (%) by department?
select "Department",
count(*) as total_employees,
count(*) filter(where "TermReason" <> 'N/A-StillEmployed') as Employees_left,
round(count(*) filter(where "TermReason" <> 'N/A-StillEmployed') * 100.0/count(*),2) as attrition_rate_percent
from hr_Data
group by "Department"
order by "attrition_rate_percent" desc

--Q7. What is the average salary by gender?
select 
Case 
    when "Sex" = 'M' then 'MALE'
	when "Sex" = 'F' then 'FEMALE'
	END AS GENDER,
Round(AVG("Salary"),2) as average_salary
from hr_data
group by "Sex"

--Q8. Which departments have average employee satisfaction below 3
SELECT "Department",
Round(AVG("EmpSatisfaction"),2) as average_emp_satisfaction
from hr_data
GROUP BY "Department"
HAVING AVG("EmpSatisfaction") <= 3

--Q9. What is the average tenure (in days) of terminated vs active employees?
select round(avg("Tenure_Days"),)


--Q10. Which recruitment source brings in the most high performers? (Fully Meets or Exceeds)
select "RecruitmentSource", count(*) as total_high_performer
from hr_data
where "PerformanceScore" in ('Fully Meets','Exceeds')
group by "RecruitmentSource"
order by total_high_performer desc
limit 1;


--Q11. How many employees have been late more than 3 times in last 30 days, grouped by department?

select "Department",count("Employee_Name") as total_emp
from hr_data
where "DaysLateLast30" >= 3
group by "Department"
order by total_emp desc

--Q12. Which managers have more than 2 terminated employees under them?
select "ManagerName", count("Employee_Name") as total_emp
from hr_data
where "EmploymentStatus" <> 'Active'
group by "ManagerName"
having count("Employee_Name") > 2
order by total_emp

--Q13. Rank employees within each department by salary using window functions.

select "Employee_Name","Department","Salary",
dense_rank()over(partition by "Department" order by "Salary")
from hr_data

--Q14. Find month wise hiring trend over the years.

select extract(month from "DateofHire") as month,
extract(year from "DateofHire") as year,count(*)
from hr_data
group by month,year 
order by month,year

--Q15. For each department, find the percentage of employees with performance score of "Needs Improvement" or "PIP".

select "Department", 
count(*)filter(where "PerformanceScore" in ('Needs Improvement','PIP'))*100/count(*) as percentage
from hr_data
group by "Department"
order by percentage desc

--Q16. Identify departments where attrition rate is above the company average.
select "Department",count("EmploymentStatus") as Company_Average_attrition,
count("EmploymentStatus")filter(where "EmploymentStatus" <> 'Active') as attrition_by_Department
from hr_data
group by "Department"
order by Company_Average_attrition,attrition_by_Department desc

--Q17. Find top 3 termination reasons per department using window functions.

WITH term_counts AS (
    SELECT
        "Department",
        "TermReason",
        COUNT("Employee_Name") AS total_emp
    FROM hr_data
    WHERE "TermReason" IS NOT NULL
    GROUP BY "Department", "TermReason"
)

SELECT *
FROM (
    SELECT
        "Department",
        "TermReason",
        total_emp,
        DENSE_RANK() OVER (
            PARTITION BY "Department"
            ORDER BY total_emp DESC
        ) AS rnk
    FROM term_counts
) t
WHERE rnk <= 3;


-------------------------------------------------
-------------------------------------------------






