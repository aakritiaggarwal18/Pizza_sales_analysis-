-- Retrieve the total number of orders placed.
SELECT 
    COUNT(*) total_orders
FROM
    orders;

-- Calculate the total revenue generated from pizza sales.
SELECT 
    ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM
    order_details od
        JOIN
    pizzas p ON od.pizza_id = p.pizza_id;

-- Identify the highest-priced pizza.
SELECT 
    name, price
FROM
    pizza_types pt
        JOIN
    pizzas p ON p.pizza_type_id = pt.pizza_type_id
WHERE
    p.price = (SELECT 
            MAX(price)
        FROM
            pizzas); 

-- Identify the most common pizza size ordered.
SELECT 
    size, COUNT(order_details_id) order_count
FROM
    order_details od
        JOIN
    pizzas p ON p.pizza_id = od.pizza_id
GROUP BY size
ORDER BY order_count DESC
LIMIT 1;

-- List the top 5 most ordered pizza types along with their quantities.
SELECT 
    pt.name, SUM(quantity) AS c_quantity
FROM
    order_details od
        JOIN
    pizzas p ON p.pizza_id = od.pizza_id
        JOIN
    pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY p.pizza_type_id , pt.name
ORDER BY c_quantity DESC
LIMIT 5;

-- Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT 
    pt.category, SUM(quantity) sum
FROM
    pizzas p
        JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
        JOIN
    order_details od ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY sum DESC;

-- Determine the distribution of orders by hour of the day.
SELECT 
    HOUR(time) AS order_hour, COUNT(order_id)
FROM
    orders
GROUP BY order_hour;

-- Join relevant tables to find the category-wise distribution of pizzas.
SELECT 
    category, COUNT(name)
FROM
    pizza_types
GROUP BY category;

-- Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT 
    ROUND(AVG(quantity))
FROM
    (SELECT 
        date, SUM(quantity) quantity
    FROM
        orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY date) new;

-- Determine the top 3 most ordered pizza types based on revenue.
SELECT
	name as pizza, round(sum(od.quantity * p.price ),2) as revenue
FROM
	order_details od 
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY name
ORDER BY revenue DESC 
LIMIT 3;

-- Calculate the percentage contribution of each pizza type to total revenue.
SELECT 
    Pizza_Category,
    ROUND((revenue_per_pizza_type / total_revenue * 100),
            2) AS Percent_Contribution
FROM
    (SELECT 
        pt.category AS Pizza_Category,
            ROUND(SUM(od.quantity * p.price), 2) AS revenue_per_pizza_type
    FROM
        pizzas p
    JOIN order_details od ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
    GROUP BY pt.category) revenue_pizza_table
        JOIN
    (SELECT 
        ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
    FROM
        order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id) AS total_revenue_table
ORDER BY percent_contribution DESC;


-- Analyze the cumulative revenue generated over time.
SELECT
	Order_Date, 
    SUM(Revenue_per_day) OVER(order by Order_Date)
FROM 
	(SELECT 
		date as Order_Date, 
			ROUND(SUM(od.quantity * p.price),2) AS Revenue_per_day
	FROM 
		Orders o 
    JOIN order_details od ON o.order_id = od.order_id
	JOIN pizzas p on p.pizza_id = od.pizza_id
	GROUP BY Order_Date) AS Revenue_per_day_table;


-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
WITH Revenue_cte AS
(
	SELECT 
		name AS Pizza_Name, 
		category AS Pizza_category, 
		SUM(od.quantity * p.price) AS Revenue_per_pizza_type,  
		RANK() OVER(PARTITION BY category ORDER BY sum(od.quantity * p.price) DESC) AS row_num
	FROM 
		pizza_types pt 
    JOIN pizzas p ON p.pizza_type_id = pt.pizza_type_id
	JOIN order_details od ON od.pizza_id = p.pizza_id
	GROUP BY Pizza_Name, Pizza_category ) 
SELECT 
	Pizza_category,
	Pizza_Name, 
	Revenue_per_pizza_type, 
	row_num
FROM 
	Revenue_cte
WHERE 
	row_num <= 3;

