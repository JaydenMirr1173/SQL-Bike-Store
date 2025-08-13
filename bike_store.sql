
-- Create table: categories

CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name TEXT
);

COPY categories
FROM 'D:/DLOADS/bike_store/categories.csv'
DELIMITER ','
CSV HEADER;


-- Create table: brands

CREATE TABLE brands (
    brand_id INT PRIMARY KEY,
    brand_name TEXT
);

COPY brands
FROM 'D:/DLOADS/bike_store/brands.csv'
DELIMITER ','
CSV HEADER;


-- Create table: products

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name TEXT,
    brand_id INT,
    category_id INT,
    model_year INT,
    list_price NUMERIC,
    CONSTRAINT products_brand_id_fkey FOREIGN KEY (brand_id) REFERENCES brands(brand_id),
    CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

COPY products
FROM 'D:/DLOADS/bike_store/products.csv'
DELIMITER ','
CSV HEADER;


-- Create table: customers

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name TEXT,
    last_name TEXT,
    email TEXT,
    phone TEXT,
    street TEXT,
    city TEXT,
    state TEXT,
    zip_code TEXT
);

COPY customers
FROM 'D:/DLOADS/bike_store/customers.csv'
DELIMITER ','
CSV HEADER;


-- Create table: stores

CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name TEXT,
    phone TEXT,
    email TEXT,
    street TEXT,
    city TEXT,
    state TEXT,
    zip_code TEXT
);

COPY stores
FROM 'D:/DLOADS/bike_store/stores.csv'
DELIMITER ','
CSV HEADER;


-- Create table: staffs

CREATE TABLE staffs (
    staff_id INT PRIMARY KEY,
    first_name TEXT,
    last_name TEXT,
    email TEXT,
    phone TEXT,
    active INT,
    store_id INT,
    manager_id INT,
    CONSTRAINT staffs_store_id_fkey FOREIGN KEY (store_id) REFERENCES stores(store_id),
    CONSTRAINT staffs_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES staffs(staff_id)
);

COPY staffs
FROM 'D:/DLOADS/bike_store/staffs.csv'
DELIMITER ','
CSV HEADER
NULL 'NULL';

-- Create table: orders

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_status INT,
    order_date DATE,
    required_date DATE,
    shipped_date DATE,
    store_id INT,
    staff_id INT,
    CONSTRAINT orders_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT orders_store_id_fkey FOREIGN KEY (store_id) REFERENCES stores(store_id),
    CONSTRAINT orders_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES staffs(staff_id)
);

COPY orders
FROM 'D:/DLOADS/bike_store/orders.csv'
DELIMITER ','
CSV HEADER;


-- Create table: order_items

CREATE TABLE order_items (
    order_id INT,
    item_id INT,
    product_id INT,
    quantity INT,
    list_price NUMERIC,
    discount NUMERIC,
    PRIMARY KEY (order_id, item_id),
    CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(product_id)
);

COPY order_items
FROM 'D:/DLOADS/bike_store/order_items.csv'
DELIMITER ','
CSV HEADER;


-- Create table: stocks

CREATE TABLE stocks (
    store_id INT,
    product_id INT,
    quantity INT,
    PRIMARY KEY (store_id, product_id),
    CONSTRAINT stocks_store_id_fkey FOREIGN KEY (store_id) REFERENCES stores(store_id),
    CONSTRAINT stocks_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(product_id)
);

COPY stocks
FROM 'D:/DLOADS/bike_store/stocks.csv'
DELIMITER ','
CSV HEADER;
-----------------------------------------------------------------------------
-- 1. List all customers
SELECT * FROM customers;

-- 2. Get customer full names and emails
SELECT first_name || ' ' || last_name AS full_name, email
FROM customers;

-- 3. Find all products with price > 1000
SELECT product_name, list_price
FROM products
WHERE list_price > 1000;

-- 4. Count number of orders
SELECT COUNT(*) AS total_orders
FROM orders;

-- 5. Get orders placed in 2018
SELECT *
FROM orders
WHERE EXTRACT(YEAR FROM order_date) = 2018;

-- 6. Find distinct product categories
SELECT DISTINCT category_id
FROM products;

-- 7. List orders sorted by date (newest first)
SELECT order_id, order_date
FROM orders
ORDER BY order_date DESC;

-- 8. Get top 10 most expensive products
SELECT product_name, list_price
FROM products
ORDER BY list_price DESC
LIMIT 10;

-- 9. Show customers from New York
SELECT first_name, last_name, city
FROM customers
WHERE city = 'New York';

-- 10. Count products by brand
SELECT brand_id, COUNT(*) AS product_count
FROM products
GROUP BY brand_id;

-- 11. Get orders with customer names
SELECT o.order_id, c.first_name, c.last_name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- 12. Find total quantity sold for each product
SELECT product_id, SUM(quantity) AS total_sold
FROM order_items
GROUP BY product_id;

-- 14. List all products with brand names
SELECT p.product_name, b.brand_name
FROM products p
JOIN brands b ON p.brand_id = b.brand_id;

-- 15. Get orders shipped by a specific staff
SELECT o.order_id, s.first_name, s.last_name
FROM orders o
JOIN staffs s ON o.staff_id = s.staff_id
WHERE s.first_name = 'John';

-- 16. Get min and max product prices
SELECT MIN(list_price) AS min_price, MAX(list_price) AS max_price
FROM products;

-- 17. Find customers without orders
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 19. Count orders per month
SELECT DATE_TRUNC('month', order_date) AS month, COUNT(*) AS order_count
FROM orders
GROUP BY month;

-- 20. Get latest order date for each customer
SELECT customer_id, MAX(order_date) AS last_order
FROM orders
GROUP BY customer_id;

-- 21. Rank products by total sales
SELECT product_id, SUM(quantity * list_price) AS total_sales,
       RANK() OVER (ORDER BY SUM(quantity * list_price) DESC) AS sales_rank
FROM order_items
GROUP BY product_id;

-- 22. Find monthly sales growth
WITH monthly_sales AS (
    SELECT DATE_TRUNC('month', order_date) AS month,
           SUM(quantity * list_price) AS sales
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY month
)
SELECT month, sales,
       LAG(sales) OVER (ORDER BY month) AS prev_month_sales,
       (sales - LAG(sales) OVER (ORDER BY month)) / NULLIF(LAG(sales) OVER (ORDER BY month), 0) AS growth_rate
FROM monthly_sales;

-- 23. Top 5 customers by total spending
SELECT c.customer_id, c.first_name, c.last_name,
       SUM(oi.quantity * oi.list_price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC
LIMIT 5;


-- 25. Customer order frequency
SELECT customer_id, COUNT(order_id) AS order_count
FROM orders
GROUP BY customer_id
ORDER BY order_count DESC;

-- 27. Orders with more than 5 items
SELECT order_id, SUM(quantity) AS total_items
FROM order_items
GROUP BY order_id
HAVING SUM(quantity) > 5;

-- 28. Staff performance by sales
SELECT staff_id, SUM(quantity * list_price) AS total_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY staff_id
ORDER BY total_sales DESC;

-- 29. Top brand by sales in each year
SELECT year, brand_id, total_sales
FROM (
    SELECT EXTRACT(YEAR FROM order_date) AS year, b.brand_id,
           SUM(oi.quantity * oi.list_price) AS total_sales,
           ROW_NUMBER() OVER (PARTITION BY EXTRACT(YEAR FROM order_date) ORDER BY SUM(oi.quantity * oi.list_price) DESC) AS rn
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    JOIN brands b ON p.brand_id = b.brand_id
    GROUP BY year, b.brand_id
) t
WHERE rn = 1;

-- 30. Average order value
SELECT AVG(order_total) AS avg_order_value
FROM (
    SELECT order_id, SUM(quantity * list_price) AS order_total
    FROM order_items
    GROUP BY order_id
) t;

-- 31. Customers with orders in consecutive months
WITH monthly_orders AS (
    SELECT customer_id, DATE_TRUNC('month', order_date) AS month
    FROM orders
    GROUP BY customer_id, month
)
SELECT DISTINCT m1.customer_id
FROM monthly_orders m1
JOIN monthly_orders m2 ON m1.customer_id = m2.customer_id
AND m2.month = m1.month + INTERVAL '1 month';

-- 32. Cumulative sales over time
SELECT DATE_TRUNC('month', order_date) AS month,
       SUM(SUM(quantity * list_price)) OVER (ORDER BY DATE_TRUNC('month', order_date)) AS cumulative_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY month;

-- 33. Sales contribution per brand
SELECT b.brand_name,
       SUM(oi.quantity * oi.list_price) AS total_sales,
       SUM(oi.quantity * oi.list_price) * 100.0 / SUM(SUM(oi.quantity * oi.list_price)) OVER() AS pct_contribution
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN brands b ON p.brand_id = b.brand_id
GROUP BY b.brand_name;

-- 34. Products never sold
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_id IS NULL;

-- 35. Highest revenue day
SELECT order_date, SUM(quantity * list_price) AS total_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY order_date
ORDER BY total_sales DESC
LIMIT 1;

-- 36. Find slow-moving products (sold less than 10 units total)
SELECT product_id, SUM(quantity) AS total_sold
FROM order_items
GROUP BY product_id
HAVING SUM(quantity) < 10;

-- 37. Year-over-year sales comparison
SELECT year, total_sales,
       total_sales - LAG(total_sales) OVER (ORDER BY year) AS yoy_change
FROM (
    SELECT EXTRACT(YEAR FROM order_date) AS year,
           SUM(quantity * list_price) AS total_sales
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY year
) t;

-- 39. Orders with highest average item price
SELECT order_id, AVG(list_price) AS avg_price
FROM order_items
GROUP BY order_id
ORDER BY avg_price DESC
LIMIT 5;

-- 40. Repeat customers (more than 1 order)
SELECT customer_id, COUNT(order_id) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(order_id) > 1;

