use Arif_case_study_1

select * from Customer
select * from Transactions
select * from Product


/*1. Calculate the Total Sale Amount by the merchant location. (7 Marks)   
Hint:   
 Aggregate the sale amount by each merchant location.*/

select 
      Merchant_Location,
      round(sum(sale_amount),2) as Total_sales from
Transactions as t
join Product as p
on t.merchant_id=p.Merchant_id
group by Merchant_Location
order by Total_sales desc




/*2. Find the total number of customers who purchased between July 2012 and December 
2012. (7 Marks)   
Hint:   
 Filter transactions between July 2012 and December 2012 and count the distinct 
customers.*/

select count(distinct USER_ID) as Total_number_of_customer from Transactions
where order_time between '2012-07-01' and '2012-12-31'


/*3. What is the average transaction value by the top 10 customers in terms of sales? (8 
Marks)   
Hint:   
 Identify the top 10 customers based on total sales. 
 Calculate the average transaction value using the formula:   
Average Transaction Value = Total Sales (including returns) by a customers /Number of 
Orders by the customer.*/

select *,
       total_sales/No_of_orders as Average_transaction_value
from (
select  top 10 
        USER_ID,sum(sale_amount) as total_sales ,
        count(order_id) as No_of_orders
from Transactions as t
join  Customer as c
on t.USER_ID=c.Customer_ID
group by USER_ID
order by total_sales desc
) as t 


/*4. Find the third and fourth top product categories by sales and what is their contribution 
to overall sales in percentage? (8 Marks)   
Hint:   
  
Rank product categories by total sales. Identify the third and fourth categories. 
 Calculate their contribution to the overall sales as a percentage. */
select * from (
select Category_Id,sum(sale_amount) as total_sales,
(sum(sale_amount)*100.0)/(select sum(sale_amount) from Transactions) as Contribution,
DENSE_RANK() over (order by sum(sale_amount) desc) ranks
from Transactions as t
join Product as p
on t.merchant_id=p.Merchant_id
group by Category_Id
) as t
order by total_sales desc
offset 2 rows
fetch next 2 rows only












/*5. Calculate the Month-over-Month (MoM) growth of Orders in percentage for the year 
2012. (10 Marks)   
Hint:   
 Use a window function (e.g., `LAG`) to calculate the percentage growth of orders from 
one month to the next.*/

select *,((No_of_orders-pre_order)*100.0)/pre_order as MOM from (

select month(order_time) as Months,count(order_id) as No_of_orders,
lag(count(order_id)) over ( order by month(order_time)  ) as pre_order
from Transactions
where year(order_time)=2012
group by  month(order_time)

) as t




with firsts as 
(
select MONTH(order_time) as Months,count(order_id) No_of_orders from Transactions
where year(order_time) =2012
group by MONTH(order_time)

),
seco as  (
select Months,No_of_orders,LAG(No_of_orders) over (order by Months)  as pre_Month_orders from firsts
)

select 
Months,
No_of_orders,
pre_Month_orders,
((No_of_orders-pre_Month_orders)*100)/pre_Month_orders as MOM_Percentage_Change 
from seco





/*6. Which Merchant Location has the highest discount percentage? 
Hint:   
 Calculate the discount for each transaction using:   
 Discount = (Sale Price * Units) - Sale Amount 
 Discount Percentage = Discount /(Sale Price * Units) 
Aggregate by merchant location and  ind the one with the highest discount percentage.*/ 


select  top 1 Merchant_Location,
sum(sale_price*Quantity-sale_amount) as Discount,
sum(sale_price*Quantity-sale_amount)*100 /sum(sale_price*Quantity) as per_discount 

from Transactions as t
join Product as p
on t.merchant_id=p.Merchant_id
group by Merchant_Location
order by per_discount desc
