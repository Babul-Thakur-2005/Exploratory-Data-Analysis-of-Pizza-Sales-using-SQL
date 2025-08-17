select* from PizzaData.dbo.pizzas;

select* from PizzaData.dbo.pizza_types;

select* from PizzaData.dbo.orders;

select* from PizzaData.dbo.order_details;




select* from PizzaData.dbo.pizza_types;

-- 1. Retrieve the total number of orders placed.

select count(order_id) as total_order from PizzaData.dbo.orders;

-- 2. Calculate the total revenue generated from pizza sales.

select 
	round(sum(order_details.quantity * pizzas.price), 
		2) as total_price
from 
	PizzaData.dbo.order_details 
		join 
	PizzaData.dbo.pizzas
			on pizzas.pizza_id = order_details.pizza_id;

-- 3. Identify the highest-priced pizza.

									-- queiry - 1 
select 
	name from 
		PizzaData.dbo.pizza_types
	where pizza_type_id = 
		(select pizza_type_id from PizzaData.dbo.pizzas 
			where price = 
		(select max(price) from PizzaData.dbo.pizzas));

									-- queiry - 2 
select top 1
	pizza_types.name , pizzas.price 
	from		
		PizzaData.dbo.pizza_types join PizzaData.dbo.pizzas
			on 
		pizzas.pizza_type_id = pizza_types.pizza_type_id
     order by pizzas.price desc;

-- 4. Identify the most common pizza size ordered.


						-- query - 1
select quantity, count(order_id) as count from PizzaData.dbo.order_details group by quantity order by count desc;

select top 1 pizzas.size, count(order_details.pizza_id) as count
	from 
		PizzaData.dbo.pizzas 
			join 
		PizzaData.dbo.order_details 
			on 
				pizzas.pizza_id = order_details.pizza_id
group by pizzas.size order by count desc;


-- 5. List the top 5 most ordered pizza types along with their quantities.

select top 5
	pizza_types.name, sum(order_details.quantity) as total
		from 
			PizzaData.dbo.pizzas join PizzaData.dbo.pizza_types 
				on 
					pizzas.pizza_type_id = pizza_types.pizza_type_id
			join PizzaData.dbo.order_details on pizzas.pizza_id = order_details.pizza_id
		group by pizza_types.name order by total desc;


-- 6.Join the necessary tables to find the total quantity of each pizza category ordered.


select pizza_types.category, sum(order_details.quantity) as quantity
	 from 
		PizzaData.dbo.pizzas join PizzaData.dbo.order_details
			on pizzas.pizza_id = order_details.pizza_id
		join PizzaData.dbo.pizza_types on pizzas.pizza_type_id = pizza_types.pizza_type_id group by pizza_types.category;


-- 6.Determine the distribution of orders by hour of the day.

select DATEPART(HOUR, time) as order_hour, count(order_id) as order_per_hour 
	from PizzaData.dbo.orders group by DATEPART(HOUR, time) order by order_per_hour desc;


-- 7.Join relevant tables to find the category-wise distribution of pizzas.

select category, count(name) from PizzaData.dbo.pizza_types group by category;

--8.Group the orders by date and calculate the average number of pizzas ordered per day.


select avg(quantity) from 
(select orders.date, sum(order_details.quantity) as quantity
	from 
		PizzaData.dbo.orders join PizzaData.dbo.order_details 
			on 
				orders.order_id = order_details.order_id
		group by orders.date) as order_quantity;

-- 9.Determine the top 3 most ordered pizza types based on revenue.

select top 3 pizza_types.name, sum(pizzas.price * order_details.quantity) as price
	from 
		PizzaData.dbo.order_details 
			join
		PizzaData.dbo.pizzas
			on pizzas.pizza_id = order_details.pizza_id
		join PizzaData.dbo.pizza_types 
			on pizza_types.pizza_type_id = pizzas.pizza_type_id
		group by pizza_types.name order by price desc;



-- 10.Calculate the percentage contribution of each pizza type to total revenue.



select pizza_types.name,sum(pizzas.price * order_details.quantity) * 100/
	(select sum(pizzas.price * order_details.quantity) from 
	PizzaData.dbo.order_details 
			join
		PizzaData.dbo.pizzas
			on pizzas.pizza_id = order_details.pizza_id)
as percentage
	from 
		PizzaData.dbo.order_details 
			join
		PizzaData.dbo.pizzas
			on pizzas.pizza_id = order_details.pizza_id
		join PizzaData.dbo.pizza_types 
			on pizza_types.pizza_type_id = pizzas.pizza_type_id
		group by pizza_types.name order by percentage desc;


-- 11.Analyze the cumulative revenue generated over time.



select 
	sales.order_date, sum(revenue) over (order by sales.order_date) as cumulative_rev 
from ( select 
	orders.date as order_date, 
	sum(order_details.quantity * pizzas.price) as revenue 
	from PizzaData.dbo.order_details 
	join PizzaData.dbo.orders 
		on order_details.order_id = orders.order_id 
	join PizzaData.dbo.pizzas 
		on pizzas.pizza_id = order_details.pizza_id 
		group by orders.date
) as sales;

-- 12.Determine the top 3 most ordered pizza types based on revenue for each pizza category.

select category, name, revenue, rank() over(partition by category order by revenue) as rn from
(select pizza_types.category, pizza_types.name, sum(order_details.quantity * pizzas.price) as revenue
	from PizzaData.dbo.pizza_types 
	join PizzaData.dbo.pizzas 
		on pizzas.pizza_type_id = pizza_types.pizza_type_id
	join PizzaData.dbo.order_details 
		on order_details.pizza_id = pizzas.pizza_id
	group by pizza_types.category, pizza_types.name) as a;


