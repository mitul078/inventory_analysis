# Inventory & Warehouse Operations Analysis


## Business Problems

The analysis focuses on answering the following business questions:

- Which products and warehouses have low or zero stock?
- Which products are holding excess inventory?
- How is inventory distributed across different warehouses?
- Which warehouses have the highest damaged stock?
- How do inventory receipts and sales compare across warehouses?
- Which warehouses have higher order volumes, delivery delays, and delivery times?
- Where can inventory allocation and replenishment be improved?

## Tools & Technologies

- **PostgreSQL:** Data storage, SQL queries, joins, aggregations, CTEs and business analysis.
- **pgAdmin:** Database management and SQL execution.
- **Power BI:** Data modeling, DAX measures, interactive dashboards and visualization.


## Key Business Findings

### 1. Inventory Health

The latest inventory snapshot (30 November 2026) contains:

| Metric | Result |
|---|---:|
| Available Stock | 26,136 units |
| Inventory Value | ₹5.68 Crore |
| Overstock Records | 112 |
| Low Stock Records | 32 |
| Out-of-Stock Records | 20 |
| Damaged Quantity | 245 units |

A total of 52.8% of product-warehouse records are classified as either Overstock or Out of Stock.

### 2. Warehouse Performance

- Mumbai has the highest closing stock at 5,909 units.
- Surat has the lowest closing stock at 4,363 units.
- Surat recorded 2,184 units sold against 2,073 units received during November.
- Delhi recorded the highest damaged quantity at 58 units.
- Bengaluru recorded the lowest damaged quantity at 44 units.

