
CREATE SCHEMA gold;

CREATE Table gold.customers(
    customer_key int,
    customer_id int,
    customer_number varchar(50),
    first_name varchar(50),
    last_name varchar(50),
    country varchar(50),
    marital_status varchar(50),
    gender Ivarchar(20),
    birthdate date,
    create_date date
);

CREATE TABLE gold.products(
    product_key int ,
    product_id int ,
    product_number varchar(50) ,
    product_name varchar(50) ,
    category_id varchar(50) ,
    category varchar(50) ,
    subcategory varchar(50) ,
    maintenance varchar(50) ,
    cost int,
    product_line varchar(50),
    start_date date 
);

CREATE TABLE gold.fact_sales(
    order_number varchar(50),
    product_key int,
    customer_key int,
    order_date date,
    shipping_date date,
    due_date date,
    sales_amount int,
    quantity int,
    price int 
);

LOAD DATA LOCAL INFILE 'F:/sql-data-analytics-project/sql-data-analytics-project/datasets/csv-files/gold.dim_customers.csv'
INTO TABLE gold.customers
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(customer_key, customer_id, customer_number, first_name, last_name, country, marital_status, gender, @birthdate, create_date)
SET birthdate = NULLIF(@birthdate, '');

LOAD DATA LOCAL INFILE 'F:/sql-data-analytics-project/sql-data-analytics-project/datasets/csv-files/gold.dim_products.csv'
INTO TABLE gold.products
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'F:/sql-data-analytics-project/sql-data-analytics-project/datasets/csv-files/gold.fact_sales.csv'
INTO TABLE gold.fact_sales
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(order_number, product_key, customer_key, @order_date, @shipping_date, @due_date, sales_amount, quantity, price)
SET order_date = NULLIF(@order_date, ''),
    shipping_date = NULLIF(@shipping_date, ''),
    due_date = NULLIF(@due_date, '');
