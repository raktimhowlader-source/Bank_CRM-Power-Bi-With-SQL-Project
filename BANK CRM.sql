use bank_crm;

-- 1. What is the distribution of account balances across different regions?

select
	round(sum(Balance),2) as total_balance,
    round(avg(Balance),2) as avg_balance
from
	Bank_Churn;

-- 2. Identify the top 5 customers with the highest Estimated Salary in the last quarter of the year. (SQL)

select
	CustomerId,
	sum(EstimatedSalary) as total_estimatedSalary
from
	CustomerInfo
where
	quarter(Bank_DOJ) = 4
	and
	year(Bank_DOJ) = (select max(year(Bank_DOJ)) from CustomerInfo)
group by
	CustomerId
order by
	total_estimatedSalary desc
limit 5;

-- 3. Calculate the average number of products used by customers who have a credit card. (SQL)

select
	round(avg(NumOfProducts)) as avg_NumOfProducts
from
	Bank_Churn
where
	HasCrCard = 1;

-- 4. Determine the churn rate by gender for the most recent year in the dataset.

select
	case when c.GenderID = 1 then "Male" else "Female" end as Gender,
    count(*) as Customer_Count,
	round((sum(Exited)/count(*))*100,2) as Churn_rate
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CustomerId
where
	year(c.Bank_DOJ) = (select max(year(Bank_DOJ)) from CustomerInfo)
group by
	Gender;


-- 5. Compare the average credit score of customers who have exited and those who remain. (SQL)

select
	case when Exited = 0 then "Remain" else "Exited" end as "Status",
	round(avg(CreditScore),2) as avg_score
from
	Bank_Churn
group by
	Status;

-- 6. Which gender has a higher average estimated salary, and how does it relate to the number of active accounts? (SQL)

select
	case 
		when c.GenderID = 1 then "Male" else "Female" end as Gender,
	round(avg(c.EstimatedSalary),2) as avg_estimatedSalary,
	sum(b.IsActiveMember) as ActiveMember_count
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CustomerId
group by
	Gender;

-- 7.Segment the customers based on their credit score and identify the segment with the highest exit rate. (SQL)

with t as (
	select
		CustomerId,
		CreditScore,
		Exited,
		case
			when CreditScore > 699 then "High"
			when CreditScore > 499 then "Medium"
			else "Low" end as ScoreSegment
	from
		Bank_Churn
)

select
	ScoreSegment,
	count(*) as total_count,
	sum(Exited) as Exited_count,
	round(avg(Exited)*100,2) as exit_rate_percent
from
	t
group by
	ScoreSegment;

-- 8. Find out which geographic region has the highest number of active customers with a tenure greater than 5 years. (SQL)

select
	g.GeographyLocation,
	sum(IsActiveMember) as ActiveMember_count
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CustomerId
    join Geography g
    on c.geographyID = g.geographyID
where
	b.Tenure > 5
group by
	g.GeographyLocation
order by
	ActiveMember_count desc
limit 1;

-- 9. What is the impact of having a credit card on customer churn, based on the available data?

select
case when HasCrCard = 1 then "HasCrCard" else "Don't_HasCrCard" end as Card_status,
count(*) as Customer_count,
sum(Exited) as Exited_count,
round(avg(Exited)*100, 2) as Churn_rate
from
Bank_Churn
group by
Card_status;

-- 10. For customers who have exited, what is the most common number of products they have used?

select
NumOfProducts,
count(*) as Customer_count
from
bank_churn
where
Exited = 1
group by
NumOfProducts
order by
Customer_count desc
limit 1;

-- 11. Examine the trend of customers joining over time and identify any seasonal patterns (yearly or monthly). Prepare the data through SQL and then visualize it.

select
month(Bank_DOJ) as Month,
count(*) as Customer_count
from
CustomerInfo
group by
Month
order by
Customer_count desc;

select
year(Bank_DOJ) as Year,
count(*) as Customer_count
from
CustomerInfo
group by
Year
order by
Customer_count desc;

-- 12. Analyze the relationship between the number of products and the account balance for customers who have exited.

select
NumOfProducts,
count(*) as Customer_count,
round(avg(Balance),2) as Avg_balance
from
Bank_Churn
where
Exited = 1
group by
NumOfProducts
order by
NumOfProducts;

-- 15. Using SQL, write a query to find out the gender-wise average income of males and females in each geography id. Also, rank the gender according to the average value. (SQL)

with t as (
	select
		c.GeographyID,
		g.GeographyLocation,
		case
			when c.GenderID = 1 then "Male"
			else "Female" end as Gender,
		count(*) as Gender_count,
		round(avg(c.EstimatedSalary),2) as Avg_income
	from
		CustomerInfo c join Geography g
		on c.geographyID = g.geographyID
	group by
		c.GeographyID,
		g.GeographyLocation,
		Gender
	order by
		c.GeographyID,
		Avg_income desc
)

select
	*,
	rank() over(partition by GeographyID order by Avg_income desc) as "Rank"
from
	t;

-- 16. Using SQL, write a query to find out the average tenure of the people who have exited in each age bracket (18-30, 30-50, 50+).

select
case
when Age > 50 then "50+"
when Age > 29 then "30-50"
else "18-30" end as Age_bracket,
count(*) as Customer_count,
round(avg(Tenure),2) as Avg_tenure
from
Bank_Churn b join CustomerInfo c
on b.CustomerId = c.CustomerId
where
Exited = 1
group by
Age_bracket;

-- 17. Is there any direct correlation between salary and the balance of the customers? And is it different for people who have exited or not?

select
round((avg(c.EstimatedSalary * b.Balance) - avg(c.EstimatedSalary) * avg(b.Balance)) / (stddev(c.EstimatedSalary) * stddev(b.Balance)),2) as salary_balance_corr
from
Bank_Churn b join CustomerInfo c
on b.CustomerId = c.CustomerId;

select
round((avg(c.EstimatedSalary * b.Balance) - avg(c.EstimatedSalary) * avg(b.Balance)) / (stddev(c.EstimatedSalary) * stddev(b.Balance)),2) as salary_balance_corr
from
Bank_Churn b join CustomerInfo c
on b.CustomerId = c.CustomerId
where
b.Exited = 1;

select
round((avg(c.EstimatedSalary * b.Balance) - avg(c.EstimatedSalary) * avg(b.Balance)) / (stddev(c.EstimatedSalary) * stddev(b.Balance)),2) as salary_balance_corr
from
Bank_Churn b join CustomerInfo c
on b.CustomerId = c.CustomerId
where
b.Exited = 0;

-- 18. Is there any correlation between the salary and the Credit score of customers?

select
round((avg(c.EstimatedSalary * b.CreditScore) - avg(c.EstimatedSalary) * avg(b.CreditScore)) / (stddev(c.EstimatedSalary) * stddev(b.CreditScore)),2) as salary_balance_corr
from
Bank_Churn b join CustomerInfo c
on b.CustomerId = c.CustomerId;

-- 19. Rank each bucket of credit score as per the number of customers who have churned the bank.

with t as (
	select
	case
		when CreditScore <501 then "Low"
		when CreditScore <701 then "Medium"
		else "High" end as Bucket,
	count(*) as Churn
from
	Bank_Churn
where
	Exited = 1
group by
	Bucket
)

select
	*,
	rank() over(order by Churn desc) as "Rank"
from
	t;

-- 20. According to the age buckets find the number of customers who have a credit card. Also retrieve those buckets that have lesser than average number of credit cards per bucket.

with t as (
	select
		case
		when Age > 50 then "50+"
		when Age > 30 then "31-50"
		else "18-30" end as Age_bracket,
		count(*) as Customer_count
	from
		Bank_Churn b join CustomerInfo c
		on b.CustomerId = c.CustomerId
	where
		HasCrCard = 1
	group by
		Age_bracket
),

t1 as (
	select
		round(avg(Customer_count)) as avg_count
	from
		t
)

select
	*
from
	t join t1
	on t.Customer_count < t1.avg_count;

-- 21. Rank the Locations as per the number of people who have churned the bank and average balance of the customers.

with t as (
	select
		GeographyID,
		count(*) as Customer_count,
		round(avg(Balance),2) as Avg_balance
	from
		CustomerInfo c join Bank_Churn b
		on c.CustomerId = b.CustomerId
	where
		b.Exited = 1
	group by
		GeographyID
)

select
	*,
	row_number() over(order by Customer_count desc) as "Rank"
from
	t;

-- 22. As we can see that the “CustomerInfo” table has the CustomerID and Surname, now if we have to join it with a table where the
-- primary key is also a combination of CustomerID and Surname, come up with a column where the format is “CustomerID_Surname”.

select
	CustomerId,
	Surname,
	concat(CustomerId,"_",Surname) as CustomerID_Surname
from
	CustomerInfo;

-- 23. Without using “Join”, can we get the “ExitCategory” from ExitCustomers table to Bank_Churn table? If yes do this using SQL.

select
	CustomerId,
	Exited,
	(select e.ExitCategory from exitcustomer e where b.Exited = e.ExitID) as ExitCategory
from
	Bank_Churn b;

-- 25. Write the query to get the customer IDs, their last name, and whether they are active or not for the customers whose surname ends with “on”.

select
	c.CustomerId,
	c.Surname as last_name,
	case
		when b.IsActiveMember = 1 then "active_mumber"
		else "inactive_mumber" end as ActiveCategory
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CustomerId
where
	c.Surname like "%on";

-- 26. Can you observe any data disrupency in the Customer’s data? As a hint it’s present in the IsActiveMember and Exited columns.
-- One more point to consider is that the data in the Exited Column is absolutely correct and accurate.

select
	CustomerId,
	IsActiveMember,
	Exited
from
	Bank_Churn
where
	IsActiveMember = 1
and
	Exited = 1;

-- Subjective Question:

-- 1. Customer Behavior Analysis: What patterns can be observed in the spending habits of long-term customers compared to new customers, 
-- and what might these patterns suggest about customer loyalty?

select
	case
		when b.Tenure in (3,4) then "New"
		when b.Tenure = 5 then "Mid"
		else "Old" end as Customer_type,
	count(*) as customer_count,
	round(avg(b.Balance),2) as Avg_balance,
	round(avg(b.NumOfProducts)) as Avg_Product,
	round(avg(c.EstimatedSalary),2) as avg_salary,
	sum(b.IsActiveMember) as ActiveMember,
	round((sum(b.Exited)/count(*))*100,2) as churn_rate
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CustomerId
group by
	customer_type
order by
	churn_rate desc;
    
-- 2. Product Affinity Study: Which bank products or services are most commonly used together, and how might this influence cross-selling strategies?

select
	NumOfProducts,
	(select c.Category from creditcard c where c.CreditID = b.HasCrCard) as Card_status,
	case
		when IsActiveMember = 1 then "Active Member"
		else "Inactive_Member" end as Active_Status,
	count(*) as Product_count,
	round(avg(CreditScore),2) as avg_credit_score,
	round(avg(Balance),2) as avg_balance,
	round((sum(Exited)/count(*))*100,2) as Churn_rate
from
	Bank_Churn b
group by
	NumOfProducts,
	Card_status,
	Active_Status
order by
	Product_count desc,
	Churn_rate desc;

-- 3. Geographic Market Trends: How do economic indicators in different geographic regions correlate with the number of active accounts and customer churn rates?

select
	(select GeographyLocation from Geography g where g.GeographyID = c.GeographyID) as GeographyLocation,
	count(*) as Customer_count,
	sum(b.IsActiveMember) as ActiveMember,
	sum(b.Exited) as Exited_customer,
	round((sum(b.IsActiveMember)/count(*))*100, 2) as Active_rate,
	round((sum(b.Exited)/count(*))*100, 2) as Churn_rate
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CustomerId
group by
	GeographyLocation;

-- 4. Risk Management Assessment: Based on customer profiles, which demographic segments appear to pose the highest financial risk to the bank, and why?

select
	(select g.GeographyLocation from Geography g where g.GeographyID = c.GeographyID) as GeographyLocation,
	case
		when GenderID = 1 then "Male"
		else "Female" end as Gender,
	case
		when Age > 50 then "50+"
		when Age > 30 then "30-50"
		else "18-30" end as Age_group,
	round(avg(b.Balance),2) as avg_balance,
	round(avg(b.CreditScore),2) as avg_CreditScore,
	round(avg(b.NumOfProducts)) as Product,
	count(*) as customer_count,
	round((sum(b.Exited)/count(*))*100,2) as Churn_rate
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CUstomerId
group by
	GeographyLocation,
	Gender,
	Age_group
order by
	Churn_rate desc;

-- 5. Customer Tenure Value Forecast: How would you use the available data to model and predict the lifetime (tenure) value in the bank of different customer segments?

select
	case
		when b.Tenure in (3,4) then "New"
		when b.Tenure = 5 then "Mid"
		else "Old" end as Customer_type,
	count(*) as customer_count,
	round(avg(b.Balance),2) as Avg_balance,
	round(avg(b.NumOfProducts)) as Avg_Product,
	round(avg(c.EstimatedSalary),2) as avg_salary,
	round((sum(b.IsActiveMember)/count(*))*100,2) as Active_rate,
	round((sum(b.Exited)/count(*))*100,2) as churn_rate
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CustomerId
group by
	customer_type
order by
	churn_rate desc;

-- 6. Marketing Campaign Effectiveness: How could you assess the impact of marketing campaigns on customer retention and
-- acquisition within the dataset? What extra information would you need to solve this?

select
	case
		when Age > 50 then "50+"
		when Age > 30 then "30-50"
		else "18-30" end as Age_group,
	count(*) as customer_count
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CUstomerId
where
	b.Exited = 1
group by
	Age_group;
    
select
	round(avg(Balance),2) as Avg_Balance,
	round(avg(CreditScore),2) as Avg_CrScore,
	round(avg(EstimatedSalary),2) as Avg_Salary
from
	CustomerInfo c join Bank_Churn b
	on c.CustomerId = b.CUstomerId
where
	b.Exited = 1;
    
select
    IsActiveMember,
    NumOfProducts,
    HasCrCard,
    count(*) as exited_customers
from
    Bank_Churn
where
    Exited = 1
group by
    IsActiveMember,
    NumOfProducts,
    HasCrCard
order by
    exited_customers desc;
    
select
    (select g.GeographyLocation 
     from Geography g 
     where g.GeographyID = c.GeographyID) as Geography,
    count(*) as exited_customers
from
    CustomerInfo c
    join Bank_Churn b on c.CustomerId = b.CustomerId
where
    b.Exited = 1
group by
    Geography
order by
    exited_customers desc;

-- 9. Utilize SQL queries to segment customers based on demographics and account details.

select
g.GeographyLocation,
case
when c.EstimatedSalary < 50000 then "Low"
when c.EstimatedSalary < 100000 then "Medium"
else "High"
end as salary_sagment,
case
when c.GenderID = 1 then "Male" else "Female"
end as gender,
count(*) as numberofcustomer
from
geography g  join customerinfo c
on g.GeographyID = c.GeographyID
group by
g.GeographyLocation,
salary_sagment,
gender
order by
g.GeographyLocation;

-- 10. How can we create a conditional formatting setup to visually highlight customers at risk of churn and to evaluate the impact of credit card rewards on customer retention?

select
CustomerId,
Balance,
Tenure,
case
when IsActiveMember = 1 then "Active Mamber" else "Inactive Mamber"
end as Mamber_Status
from
bank_churn
where
balance < 1000 or tenure < 6 or IsActiveMember = 1;

select
case
when HasCrCard = 1 then "Card Holder" else "Without Card"
end as card_status,
round((sum(Exited) / count(*))*100,2) as churn_Rate
from
bank_churn
group by
card_status;

-- 14. In the “Bank_Churn” table how can you modify the name of the “HasCrCard” column to “Has_creditcard”?

alter table bank_churn
rename column HasCrCard to Has_Creditcard;

select
*
from
bank_churn



