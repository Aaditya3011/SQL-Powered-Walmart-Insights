# Create database
CREATE DATABASE IF NOT EXISTS walmart_data;

# Use database
USE walmart_data;

# Create table
CREATE TABLE IF NOT EXISTS sales_data(
	invoice_id VARCHAR(30) PRIMARY KEY,
    branch VARCHAR(10) NOT NULL,
    city VARCHAR(30) NOT NULL,
    customer_type VARCHAR(30) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    product_line VARCHAR(100) NOT NULL,
    unit_price FLOAT NOT NULL,
    quantity INT NOT NULL,
    tax_percentage FLOAT NOT NULL,
    total FLOAT NOT NULL,
    purchase_date DATE NOT NULL,
    purchase_time TIME NOT NULL,
    payment_mode VARCHAR(15) NOT NULL,
    cost_of_goods_sold FLOAT NOT NULL,
    gross_margin_percentage FLOAT,
    gross_income FLOAT,
    rating FLOAT
);

-- Check the table structure
DESCRIBE sales_data;

-- Check null
SELECT
    SUM(invoice_id IS NULL) AS invoice_null,
    SUM(branch IS NULL) AS branch_null,
    SUM(city IS NULL) AS city_null,
    SUM(customer_type IS NULL) AS customer_type_null,
    SUM(gender IS NULL) AS gender_null,
    SUM(product_line IS NULL) AS product_line_null,
    SUM(unit_price IS NULL) AS unit_price_null,
    SUM(quantity IS NULL) AS quantity_null,
    SUM(total IS NULL) AS total_null,
    SUM(purchase_date IS NULL) AS purchase_date_null,
    SUM(purchase_time IS NULL) AS purchase_time_null
FROM sales_data;

--  -----------------------------------General Queries----------------------------------------------
# Show the all data of all the Walmart stores data.
select * from sales_data;

# Count the number of records in the Walmart stores data
Select count(*) as 'Number of Records' from sales_data;

#How many unique cities does the data have
Select distinct city from sales_data;

#How many unique branch does the data have
Select distinct branch from sales_data;

# Show the city of each branch
Select city,branch from sales_data group by city,branch;

--  ----------------------------------End General Queries----------------------------------------------

--  ----------------------------------Product Related Queries----------------------------------------------
# How many unique product lines does the data have
Select distinct product_line from sales_data;

# What are the most common payment method 
SELECT 
    payment_mode, COUNT(*) AS 'No. of Payments'
FROM
    sales_data
GROUP BY payment_mode
ORDER BY COUNT(*) DESC;

# What are the most selling product line
SELECT 
    product_line, SUM(quantity) AS 'No. of Products_line sold'
FROM
    sales_data
GROUP BY product_line
ORDER BY SUM(quantity) DESC;

# What is the total revenue by month
SELECT 
    MONTHNAME(purchase_date) AS 'Month Name',
    ROUND(SUM(total), 2) AS 'Total Revenue'
FROM
    sales_data
GROUP BY MONTHNAME(purchase_date)
ORDER BY SUM(total) DESC;

#What is the total revenue by city
SELECT 
    city, ROUND(SUM(total), 2) AS 'Total Revenue'
FROM
    sales_data
GROUP BY city
ORDER BY SUM(total) DESC;

# What is the average rating of each product line
SELECT 
    product_line AS 'Category',
    ROUND(AVG(rating), 2) AS 'Avg Rating'
FROM
    sales_data
GROUP BY product_line
ORDER BY AVG(rating) DESC;

# Which top 2 months had the largest Cost Of Goods Sales
SELECT 
    MONTHNAME(purchase_date) AS 'Month Name',
    ROUND(SUM(cost_of_goods_sold), 2) AS 'Cost of Goods Sale'
FROM
    sales_data
GROUP BY MONTHNAME(purchase_date)
ORDER BY SUM(cost_of_goods_sold) DESC
LIMIT 2;

# Which top 3 product lines had the largest revenue
SELECT 
    product_line AS 'Category',
    ROUND(SUM(total), 2) AS 'Total Revenue'
FROM
    sales_data
GROUP BY product_line
ORDER BY SUM(total) DESC
LIMIT 3;

# Which product line had the largest tax percent means VAT(Value Added Tax)
SELECT 
    product_line AS 'Category',
    ROUND(Sum(tax_percentage),2) AS 'VAT'
FROM
    sales_data
GROUP BY product_line
ORDER BY SUM(tax_percentage) DESC LIMIT 1;

# What are the most common product line by gender
SELECT 
    product_line AS 'Category',
    gender,
    count(product_line) as 'most comman product_line'
FROM
    sales_data
GROUP BY product_line, gender order by count(product_line) desc;

# Which branch average sale graeter than  whole average sale
SELECT 
    branch,
    ROUND(AVG(total), 2) AS 'Branch wise Avg Sale',
    ROUND((SELECT AVG(total) FROM sales_data),2) AS 'Whole Avg Sale'
FROM
    sales_data
GROUP BY branch
HAVING AVG(total) > (SELECT AVG(total) FROM sales_data)
ORDER BY AVG(total) DESC;

# Fetch each product line and add a column to those product line showing "Good", "Bad". 
#"Good" if products line average sales is greater than whole average sales otherwise "Bad".
SELECT 
    product_line AS 'Product Line',
    ROUND(AVG(total), 2) AS 'Average Sales by Product Line',
    ROUND((SELECT AVG(total) FROM sales_data),2) AS 'Average of total sales',
    CASE
        WHEN
            AVG(total) > (SELECT AVG(total) FROM sales_data) THEN 'GOOD'
        ELSE 'BAD'
    END AS 'Review by avg'
FROM
    sales_data
GROUP BY product_line
ORDER BY AVG(total);
--  ----------------------------------End Product Related Queries----------------------------------------------

--  ----------------------------------Sales Related Queries----------------------------------------------

# Which customer type pays the most in VAT
Select customer_type, round(sum(total),2) as 'Total Revenue'
from sales_data
group by customer_type
order by sum(total) desc;

# Which of the customer types brought the most revenue
Select customer_type, round(sum(tax_percentage),2) as 'Total Revenue'
from sales_data
group by customer_type
order by sum(tax_percentage) desc;

# Which city paid the largest tax percent means VAT(Value Added Tax)
Select city, round(sum(tax_percentage),2) as 'Total Revenue'
from sales_data
group by city
order by sum(tax_percentage) desc limit 1;

-- ---------------------------Feature Eng-----------------------------

alter table sales_data 
	add column time_of_day varchar(15);
alter table sales_data 
	add column weekday_or_weekend varchar(10);
alter table sales_data
	drop column weekday_or_weekend;
UPDATE sales_data 
SET 
    time_of_day = CASE
        WHEN purchase_time BETWEEN '00:00:00' AND '11:59:59' THEN 'Morning'
        WHEN purchase_time BETWEEN '12:00:00' AND '17:59:59' THEN 'Afternoon'
        ELSE 'Evening'
    END;
UPDATE sales_data 
SET 
    weekday_or_weekend = CASE
        WHEN weekday(purchase_date) BETWEEN 0 AND 4 THEN 'Weekday'
        ELSE 'Weekend'
    END;

-- -------------------------End Feature Eng-----------------------------
# What is the number of sales made in each time of the day per weekday.
SELECT 
    time_of_day AS 'Time of Day',
    weekday_or_weekend AS 'Weekday or Weekend',
    COUNT(invoice_id) AS 'Number os Sales'
FROM
    sales_data
WHERE
    weekday_or_weekend = 'weekday'
GROUP BY time_of_day , weekday_or_weekend
ORDER BY COUNT(invoice_id) DESC; 

# What is the number of sales made in each time of the day per weekend.

SELECT 
    time_of_day AS 'Time of Day',
    weekday_or_weekend AS 'Weekday or Weekend',
    COUNT(invoice_id) AS 'Number os Sales'
FROM
    sales_data
WHERE
    weekday_or_weekend = 'Weekend'
GROUP BY time_of_day , weekday_or_weekend
ORDER BY COUNT(invoice_id) DESC; 

--  ----------------------------------End Sales Related Queries----------------------------------------------

--  ----------------------------------Customer Related Queries----------------------------------------------

# How many unique customer types does the data have
SELECT 
    customer_type AS 'Customer Type',
    COUNT(customer_type) AS 'No. of Customers'
FROM
    sales_data
GROUP BY customer_type
ORDER BY COUNT(customer_type) DESC;

#How many unique payment methods does the data have
SELECT DISTINCT
    payment_mode AS 'Payment Mode',
    COUNT(payment_mode) AS 'No. of payments'
FROM
    sales_data
GROUP BY payment_mode
ORDER BY COUNT(payment_mode) DESC;

# What are the most common customer type
SELECT 
    customer_type, COUNT(customer_type) AS 'Count'
FROM
    sales_data
GROUP BY customer_type
ORDER BY COUNT(customer_type) DESC;

#  What are top 3 customer types who brought the most products.
SELECT 
    customer_type, SUM(quantity) AS 'NO. of Products Bought'
FROM
    sales_data
GROUP BY customer_type
ORDER BY SUM(quantity) DESC;

# What is the gender distribution of the customers overall?
SELECT 
    gender as 'Customer Gender', COUNT(*) as 'Number of Customers'
FROM
    sales_data
GROUP BY gender
ORDER BY COUNT(*) DESC;

# What is the gender distribution per branch?
SELECT
	branch as 'Branch',
    gender as 'Customer Gender', COUNT(*) as 'Number of Customers'
FROM
    sales_data
GROUP BY branch,gender
order by branch;

# Which time of the day do customers give most ratings overall?
SELECT
    COUNT(rating) AS 'Number of Rating',
    time_of_day AS 'Time of Day',
    dense_rank() over(order by COUNT(rating) DESC) as 'Rank'
FROM
    sales_data
group by time_of_day;

# Which time of the day do customers give most ratings per branch?
SELECT
	branch as 'Branch',
    COUNT(rating) AS 'Number of Rating',
    time_of_day AS 'Time of Day',
    dense_rank() over(order by COUNT(rating) DESC) as 'Rank'
FROM
    sales_data
group by branch,time_of_day
order by count(rating) desc;

# Which day of the week has the best avg ratings overall?
SELECT 
    DAYNAME(purchase_date) AS 'Day Name', ROUND(AVG(rating), 2) as 'Avg Rating',
    dense_rank() over(order by AVG(rating) desc) as 'Rank'
FROM
    sales_data
group by dayname(purchase_date)
order by avg(rating) desc;

# Which day of the week has the best average ratings per branch?
SELECT 
	branch as 'Branch',
    DAYNAME(purchase_date) AS 'Day Name', ROUND(AVG(rating), 2) as 'Avg Rating',
    dense_rank() over(order by AVG(rating) desc) as 'Rank'
FROM
    sales_data
group by branch,dayname(purchase_date);
--  -------------------------------End Customer Related Queries----------------------------------------------