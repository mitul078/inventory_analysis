-- Inventory Analysis 
select 
	count(distinct p.product_id) as total_products,
	count(distinct w.warehouse_id) as total_warehouses,
	sum(i.closing_stock) as total_available_stock,
	sum(p.unit_cost * i.closing_stock) as total_inventory_value,
	count(*) filter(where i.closing_stock < p.reorder_level) as low_stock_products,
	count(*) filter(where i.closing_stock =0) as stockout_products,
	sum(i.damaged_qty) as total_damaged_quantity
from inventory i
inner join products p
on i.product_id = p.product_id
inner join warehouses w
on i.warehouse_id = w.warehouse_id
where i.snapshot_date = '2026-11-30'

-- Findings:
-- 1.The company currently holds inventory worth approx 5.68Cr
-- 2.There are 52 products who are currently running on low stock
-- 3.Around 20 products are been stockouts accross the warehouses
-- 4.Around 245 units were recorded as damaged qty
	
select 
	w.warehouse_name,p.product_id,p.product_name,p.category,i.closing_stock,p.reorder_level,
	case 
		when i.closing_stock=0 then 'Out of Stock'
		when i.closing_stock < p.reorder_level and i.closing_stock > 0 then 'Low Stock'
		when i.closing_stock > p.reorder_level * 3 then 'Overstock'
	else 'Healthy'
	end as stock_status
from inventory i
inner join products p
on i.product_id = p.product_id
inner join warehouses w
on i.warehouse_id = w.warehouse_id
where i.snapshot_date='2026-11-30'
order by 
	case 
		when i.closing_stock = 0 then 1
		when i.closing_stock < p.reorder_level then 2
		when i.closing_stock > p.reorder_level * 3 then 3
		else 4
	end,w.warehouse_name

-- Summary
with stock_analysis as (
	select 
	w.warehouse_name,p.product_id,p.product_name,p.category,i.closing_stock,p.reorder_level,
	case 
		when i.closing_stock=0 then 'Out of Stock'
		when i.closing_stock < p.reorder_level and i.closing_stock > 0 then 'Low Stock'
		when i.closing_stock > p.reorder_level * 3 then 'Overstock'
	else 'Healthy'
	end as stock_status
from inventory i
inner join products p
on i.product_id = p.product_id
inner join warehouses w
on i.warehouse_id = w.warehouse_id
where i.snapshot_date='2026-11-30'
order by 
	case 
		when i.closing_stock = 0 then 1
		when i.closing_stock < p.reorder_level then 2
		when i.closing_stock > p.reorder_level * 3 then 3
		else 4
	end,w.warehouse_name
)
select stock_status, count(*) as total_records
from stock_analysis
group by stock_status

-- Findings:
-- 132 out of 250 records (52.8%) are either out of stock or overstocked.
-- This suggests inventory is not distributed efficiently across warehouses.


select 
	w.warehouse_name,
	count(*) as total_products,
	count(*) filter(where i.closing_stock=0) as out_of_stock,
	count(*) filter(where i.closing_stock < p.reorder_level) as low_stock,
	count(*) filter(where i.closing_stock > p.reorder_level * 3) as overstock,
	count(*) filter(where i.closing_stock >= p.reorder_level and i.closing_stock <=p.reorder_level * 3) as healthy,
	sum(i.closing_stock) as total_closing_stock
from inventory i
inner join products p
on i.product_id = p.product_id
inner join warehouses w
on i.warehouse_id = w.warehouse_id
where i.snapshot_date = '2026-11-30'
group by w.warehouse_name
order by w.warehouse_name

-- Findings:
-- Surat and Jaipur has highest stock risk.
-- Mumbai has highest overstock issue
-- Delhi warehouse run well comparitively other warehouses


select 
	w.warehouse_name,
	sum(i.received_qty) as total_received_quantity,
	sum(i.sold_qty) as total_sold_quantity,
	sum(i.damaged_qty) as total_damaged_quantity,
	sum(i.closing_stock) as total_closing_stock
from inventory i
inner join warehouses w
on i.warehouse_id = w.warehouse_id
where i.snapshot_date='2026-11-30'
group by w.warehouse_name

-- Findings:
-- 1.in Surat warehouse review the restock frequency because sales are higher than restock.
-- 2.in Delhi warehouse investigate the handling procedure because it has highest dameged stocks.
-- 3.in Mumbai warehouse decrease the rate of buying and increase focus on selling.


select
	p.product_id,
	p.product_name,
	p.category,
	sum(oi.quantity) as total_quantity,
	sum(oi.quantity * oi.selling_price) as total_sales
from order_items oi
inner join products p
on oi.product_id = p.product_id
group by p.product_id,p.product_name,p.category
order by total_quantity desc

-- Findings:
-- P003 generate the higher revenue (3Lakh) by selling around 50 Quantity.
-- Some products give low returns even when the selling quantity is higher.

with sales_analysis as (
	select 
		product_id,
		sum(quantity) as total_quantity_sold
	from order_items
	group by product_id
		
)
select 
	p.product_id,
	p.product_name,
	p.category,
	coalesce(sa.total_quantity_sold,0) as total_quantity_sold,
	sum(i.closing_stock) as current_stock,
	sum(i.closing_stock * p.unit_cost) as inventory_values
from products p
left join sales_analysis sa
on p.product_id = sa.product_id
inner join inventory i
on p.product_id = i.product_id
where i.snapshot_date = '2026-11-30'
group by 
	p.product_id,
	p.product_name,
	p.category,
	sa.total_quantity_sold
order by total_quantity_sold asc

-- Findings:
-- P041, P006 and P020 Review products because they have relatively low sales with high inventory value.

select * from order_items limit 2
select * from orders limit 2

with warehouse_sales as(
	select 
		o.warehouse_id,
		oi.product_id,
		sum(oi.quantity) as total_quantity_sold
	from orders o
	inner join order_items oi
	on o.order_id = oi.order_id
	group by o.warehouse_id,oi.product_id
),
warehouse_inventory as (
	select
		i.warehouse_id,
		p.product_id,
		sum(i.closing_stock) as current_stock,
		sum(i.closing_stock * p.unit_cost) as inventory_value
	from inventory i
	inner join products p
	on i.product_id = p.product_id
	where i.snapshot_date = '2026-11-30'
	group by i.warehouse_id,p.product_id	
)
select w.warehouse_name,p.product_id,p.product_name,p.category,ws.total_quantity_sold,wi.current_stock,wi.inventory_value
from warehouse_sales ws
inner join warehouse_inventory wi
on ws.warehouse_id = wi.warehouse_id and ws.product_id=wi.product_id
inner join products p
on ws.product_id = p.product_id
inner join warehouses w
on ws.warehouse_id = w.warehouse_id
order by w.warehouse_name,ws.total_quantity_sold asc
