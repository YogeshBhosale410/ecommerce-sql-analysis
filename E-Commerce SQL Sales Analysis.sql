
create table customers(
customer_id int primary key auto_increment,
name varchar(100),
email varchar(100) unique,
city varchar(50),
signup_date date
);

create table product(
product_id int primary key auto_increment,
product_name varchar(100),
category varchar(100),
price decimal(10,2),
stock int
);


create table orders(
order_id int primary key auto_increment,
customer_id int,
order_date date,
order_status varchar(100),
foreign key(customer_id) references customers(customer_id)
);


create table order_item(
order_item_id int primary key  auto_increment,
order_id int,
product_id int,
quantity int,
foreign key (order_id) references orders(order_id),
foreign key(product_id) references product(product_id)
);

select * from orders;


-- Revenue by Product
select p.product_name,sum(oi.quantity*p.price) as revenue
from order_item oi
join product p on oi.product_id=p.product_id
join orders o on o.order_id=oi.order_id
where o.order_status="Delivered"
group by p.product_name
order by revenue desc;

-- Top Customers by Spend
select c.name ,sum(py.amount) as total
from customers c
join orders o on c.customer_id=o.customer_id
join payments py on o.order_id=py.order_id
group by c.name;


-- Best Selling Products

select p.product_name,sum(oi.quantity) as total
from product p
join order_item oi on p.product_id=oi.product_id
group by p.product_name
order by total desc	;

-- Cancelled Orders Count
SELECT COUNT(*) AS cancelled_orders
FROM orders
WHERE order_status = 'Cancelled';


-- Top 3 Customers by Total Revenue (Using Subquery)
SELECT * FROM 
(SELECT c.customer_id,c.name,sum(py.amount) total_spend
from customers c
join orders o on c.customer_id=o.customer_id
join payments py on o.order_id=py.order_id
group by c.customer_id,c.name
) as total
order by total_spend desc
limit 3;


-- Monthly Revenue Report
select year(o.order_date) as year,
       month(o.order_date) as month,
       sum(py.amount) as monthly_revenue
from orders o
join payments py on o.order_id = py.order_id
where o.order_status = "Delivered"
group by year(o.order_date), month(o.order_date)
order by year, month;



-- Customers Who Ordered But Never Paid
select distinct c.customer_id,
       c.name
from customers c
join orders o 
     on c.customer_id = o.customer_id
left join payments py 
     on o.order_id = py.order_id
where py.payment_id is null;


-- Revenue Contribution %
select p.product_name,
       sum(oi.quantity * p.price) as revenue,
       round(
           sum(oi.quantity * p.price) * 100 /
           sum(sum(oi.quantity * p.price)) over (),
           2
       ) as revenue_percentage
from product p
join order_item oi 
     on p.product_id = oi.product_id
group by p.product_id, p.product_name;



