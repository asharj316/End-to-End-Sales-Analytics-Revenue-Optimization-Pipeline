DROP DATABASE IF EXISTS sales_report;


CREATE DATABASE sales_report;



DROP TABLE IF EXISTS sales_transactions CASCADE;
DROP TABLE IF EXISTS inventory_status CASCADE;
DROP TABLE IF EXISTS external_factors CASCADE;
DROP TABLE IF EXISTS marketing_campaigns CASCADE;
DROP TABLE IF EXISTS customer_segments CASCADE;
DROP TABLE IF EXISTS stores CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS calendar_dim CASCADE;



CREATE TABLE calendar_dim (
    date DATE PRIMARY KEY,
    month INT,                        
    quarter INT,                      
    year INT,                         
    week_of_year INT,
    is_weekend INT,
    season VARCHAR(20)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_category VARCHAR(100),
    brand VARCHAR(50),
    product_price NUMERIC(10, 2),     
    cost_price NUMERIC(10, 2),        
    profit_margin NUMERIC(10, 2)
);

CREATE TABLE stores (
    id SERIAL PRIMARY KEY,            -
    store_id INT,
    city VARCHAR(30),                 
    region VARCHAR(30),               
    store_type VARCHAR(30),           
    population_density INT
);

CREATE TABLE customer_segments (
    id SERIAL PRIMARY KEY,            
    customer_segment VARCHAR(50),
    repeat_customer_rate NUMERIC(10,2),
    loyalty_member_ratio NUMERIC(10,2), 
    customer_satisfaction_score NUMERIC(10,2),
    churn_rate NUMERIC(10,2)
);

CREATE TABLE marketing_campaigns (
    campaign_id INT PRIMARY KEY,
    ad_channel VARCHAR(30),            
    campaign_type VARCHAR(50),         
    marketing_spend NUMERIC(10,2),
    conversion_rate NUMERIC(10,2),
    impressions INT
);

CREATE TABLE external_factors (
    external_id INT PRIMARY KEY,       
    date DATE REFERENCES calendar_dim(date), 
    inflation_rate NUMERIC(10, 3),
    competitor_price NUMERIC(10, 2),
    weather_condition VARCHAR(20)
);

CREATE TABLE inventory_status (
    inventory_id INT PRIMARY KEY,      
    product_id INT REFERENCES products(product_id),
    store_id INT,                     
    inventory_level INT,
    supplier_lead_time INT,
    stockout_flag INT
);

CREATE TABLE sales_transactions (
    transaction_id INT PRIMARY KEY,
    date DATE REFERENCES calendar_dim(date),
    product_id INT REFERENCES products(product_id), 
    store_id INT,                     
    customer_segment VARCHAR(50),
    units_sold INT,
    total_sales_revenue NUMERIC(10,1),
    total_discount_given NUMERIC(10,2),
    net_sales NUMERIC(10,1),
    gross_profit NUMERIC(10,2),
    return_rate NUMERIC(10,2)	
);



COPY calendar_dim FROM 'D:/Course/Project/SalesMind_Calendar_Dimension_2026.csv' WITH (FORMAT CSV, HEADER);
COPY products FROM 'D:/Course/Project/SalesMind_Products_Master_2026.csv' WITH (FORMAT CSV, HEADER);
COPY marketing_campaigns FROM 'D:/Course/Project/SalesMind_Marketing_Campaigns_2026.csv' WITH (FORMAT CSV, HEADER);
COPY external_factors FROM 'D:/Course/Project/SalesMind_External_Factors_2026.csv' WITH (FORMAT CSV, HEADER);
COPY inventory_status FROM 'D:/Course/Project/SalesMind_Inventory_Supply_2026.csv' WITH (FORMAT CSV, HEADER);
COPY sales_transactions FROM 'D:/Course/Project/SalesMind_Sales_Transactions_2026.csv' WITH (FORMAT CSV, HEADER);

COPY stores (store_id, city, region, store_type, population_density) 
FROM 'D:/Course/Project/SalesMind_Stores_Master_2026.csv' WITH (FORMAT CSV, HEADER);

COPY customer_segments (customer_segment, repeat_customer_rate, loyalty_member_ratio, customer_satisfaction_score, churn_rate) 
FROM 'D:/Course/Project/SalesMind_Customer_Segments_2026.csv' WITH (FORMAT CSV, HEADER);


CREATE TABLE Final_report
AS 
SELECT

    t.transaction_id,
    t.date,
    t.units_sold,
    t.total_sales_revenue,
    t.total_discount_given,
    t.net_sales,
    t.gross_profit,
    t.return_rate,

	cal.month,
    cal.quarter,
    cal.year,
    cal.week_of_year,
    cal.is_weekend,
    cal.season,


    p.product_id,
    p.product_category,
    p.brand,
    p.product_price,
    p.cost_price,
    p.profit_margin,

  
    s.store_id,
    s.city AS store_city,
    s.region AS store_region,
    s.store_type,
    s.population_density,

   
    c.customer_segment,
    c.repeat_customer_rate,
    c.loyalty_member_ratio,
    c.customer_satisfaction_score,
    c.churn_rate,

    
    e.external_id,
    e.inflation_rate,
    e.competitor_price,
    e.weather_condition

FROM sales_transactions t
LEFT JOIN products p
ON t.product_id=p.product_id

LEFT JOIN calendar_dim cal
    ON t.date = cal.date

LEFT JOIN (
SELECT DISTINCT ON (store_id)
store_id, city, region, store_type, population_density
FROM stores
ORDER BY store_id, id ASC
) s
ON t.store_id = s.store_id

LEFT JOIN (
    SELECT DISTINCT ON (customer_segment) 
        customer_segment, repeat_customer_rate, loyalty_member_ratio, customer_satisfaction_score, churn_rate 
    FROM customer_segments 
    ORDER BY customer_segment, id ASC
) c 
    ON t.customer_segment = c.customer_segment

LEFT JOIN (
    SELECT DISTINCT ON (date) 
        external_id, date, inflation_rate, competitor_price, weather_condition 
    FROM external_factors 
    ORDER BY date, external_id ASC
) e 
    ON t.date = e.date;	

SELECT * FROM Final_report