create table products(
	product_id text primary key,
	product_name text,
	category text,
	unit_cost numeric(12,2),
	selling_price numeric(12,2),
	reorder_level int
);
create table warehouses (
    warehouse_id text primary key,
    warehouse_name text,
    city text,
    state text,
    warehouse_capacity int
);
create table inventory(
	inventory_id text primary key,
    warehouse_id text references warehouses(warehouse_id),
    product_id text references products(product_id),
    snapshot_date date,
    opening_stock int,
    received_qty int,
    sold_qty int,
    damaged_qty int,
    closing_stock int
);
create table orders(
	order_id text primary key,
    warehouse_id text references warehouses(warehouse_id),
    order_date date,
    dispatch_date date,
    delivery_date date,
    order_status text
);
create table order_items(
	order_item_id text primary key,
    order_id text references orders(order_id),
    product_id text references products(product_id),
    quantity int,
    selling_price numeric(12,2)
);