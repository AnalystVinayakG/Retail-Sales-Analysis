select * from retail_sales


--Data Exploration & Cleaning

SELECT COUNT(*) FROM retail_sales;
SELECT COUNT(DISTINCT customer_id) FROM retail_sales;
SELECT DISTINCT category FROM retail_sales;

SELECT * FROM retail_sales
WHERE 
    sale_date IS NULL OR sale_time IS NULL OR customer_id IS NULL OR 
    gender IS NULL OR age IS NULL OR category IS NULL OR 
    quantiy IS NULL OR price_per_unit IS NULL OR cogs IS NULL;

DELETE FROM retail_sales
WHERE 
    sale_date IS NULL OR sale_time IS NULL OR customer_id IS NULL OR 
    gender IS NULL OR age IS NULL OR category IS NULL OR 
    quantiy IS NULL OR price_per_unit IS NULL OR cogs IS NULL;




-- Data Analysis & Findings

SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';



SELECT TOP 5 *
FROM dbo.retail_sales;


--Monthly total sales

SELECT
    YEAR(sale_date) AS sale_year,
    MONTH(sale_date) AS sale_month,
    SUM(total_sale) AS total_sales
FROM dbo.retail_sales
GROUP BY YEAR(sale_date), MONTH(sale_date)
ORDER BY sale_year, sale_month;


--Category-wise revenue

SELECT
    category,
    SUM(total_sale) AS revenue
FROM dbo.retail_sales
GROUP BY category
ORDER BY revenue DESC;



--average age of customers who purchased items from the 'Beauty' category

SELECT
    ROUND(AVG(age), 2) as avg_age
FROM retail_sales
WHERE category = 'Beauty'


--Top 5 customers by spending

SELECT TOP 5
    customer_id,
    SUM(total_sale) AS total_spent
FROM dbo.retail_sales
GROUP BY customer_id
ORDER BY total_spent DESC;


--Average order value by gender
SELECT
    gender,
    AVG(total_sale) AS avg_order_value
FROM dbo.retail_sales
GROUP BY gender;


--Find all transactions where the total_sale is greater than 1000
SELECT * FROM retail_sales
WHERE total_sale > 1000


-- Find the total number of transactions (transaction_id) made by each gender in each category
SELECT 
    category,
    gender,
    COUNT(*) as total_trans
FROM retail_sales
GROUP 
    BY 
    category,
    gender
ORDER BY 1



--average sale for each month. Find out best selling month in each year:
WITH monthly_avg AS (
    SELECT
        YEAR(sale_date)  AS sale_year,
        MONTH(sale_date) AS sale_month,
        AVG(total_sale)  AS avg_sale
    FROM dbo.retail_sales
    GROUP BY
        YEAR(sale_date),
        MONTH(sale_date)
),
ranked_months AS (
    SELECT
        sale_year,
        sale_month,
        avg_sale,
        ROW_NUMBER() OVER (
            PARTITION BY sale_year
            ORDER BY avg_sale DESC
        ) AS rn
    FROM monthly_avg
)
SELECT
    sale_year,
    sale_month,
    avg_sale
FROM ranked_months
WHERE rn = 1
ORDER BY sale_year;


--Find the top 5 customers based on the highest total sales 
SELECT TOP 5
    customer_id,
    SUM(total_sale) AS total_sales
FROM dbo.retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC;


--Find the number of unique customers who purchased items from each category
SELECT 
    category,    
    COUNT(DISTINCT customer_id) as cnt_unique_cs
FROM retail_sales
GROUP BY category

-- Create each shift and number of orders (Example Morning <12, Afternoon Between 12 & 17, Evening >17)
WITH hourly_sale AS (
    SELECT
        *,
        CASE
            WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
            WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM dbo.retail_sales
)
SELECT
    shift,
    COUNT(*) AS total_orders
FROM hourly_sale
GROUP BY shift
ORDER BY total_orders DESC;



--