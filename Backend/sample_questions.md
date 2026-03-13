# Sample Questions for CompanyIndustryDB Database

## **BASIC QUERIES**

### Employee Questions
1. What are the names and emails of all employees in the Sales department?
2. How many employees work in each department?
3. Who is the highest paid employee in the company?
4. List all employees who were hired in 2020 or later.
5. Find all employees who report to James Anderson (CEO).
6. What is the average salary by department?
7. Show all employees from India with their job titles.
8. Which employees are currently on leave or inactive?

### Product Questions
9. List all products in the Industrial Machinery category.
10. What products have a stock level below their minimum stock level?
11. Show all products with a unit price greater than $1,000.
12. What is the profit margin for each product? (UnitPrice - CostPrice)
13. Find the most expensive product in each category.
14. List all products from the Safety Equipment category that are active.

### Customer & Sales Questions
15. Which customers have a credit limit greater than $500,000?
16. Show all sales orders that are still in 'Processing' or 'Confirmed' status.
17. What is the total revenue from all delivered sales orders in 2024?
18. List all customers from Europe (region).
19. Find the top 5 customers by total order value.
20. Which sales orders have overdue payment status?

### Supplier & Purchase Questions
21. List all suppliers with a rating above 4.5.
22. Show all pending or approved purchase orders.
23. What is the total amount spent on purchase orders by supplier?
24. Find suppliers from Asia region with their contact details.
25. Which purchase orders have not been received yet?

## **INTERMEDIATE QUERIES (JOINS)**

### Multi-Table Queries
26. Show employee names with their department names and manager names.
27. List all sales orders with customer names and sales representative names.
28. Display all products with their category names and current inventory levels.
29. Show purchase order details including supplier name, ordered by employee, and order items.
30. Find all invoices with customer names and payment status.
31. List production orders with product names and assigned employee names.
32. Show quality inspections with inspector names and inspection results.
33. Display inventory items showing warehouse name, product name, and available quantity.

### Sales Analysis
34. What are the total sales by customer for the year 2024?
35. Show monthly sales revenue for 2024.
36. Which sales representative has generated the most revenue?
37. List all products sold in the last 6 months with quantities.
38. What is the average discount percentage by customer?
39. Show sales orders with their total invoice amounts and payment status.

### Purchase & Procurement
40. Which suppliers have we purchased from most frequently?
41. Show the total quantity ordered vs. received for each product.
42. Find purchase orders where received quantity doesn't match ordered quantity.
43. What is the average delivery time for each supplier?
44. List all purchase order items with their product names and costs.

### Inventory Management
45. Show products that are below minimum stock levels across all warehouses.
46. What is the total inventory value by warehouse?
47. Display products with the highest quantity reserved.
48. Find warehouses managed by employees from specific departments.
49. Show products that have never been ordered or sold.

## **ADVANCED QUERIES (AGGREGATIONS & ANALYTICS)**

### Financial Analysis
50. What is the total revenue, cost, and profit by product category?
51. Calculate the monthly profit trend for 2024.
52. Show the outstanding invoice amounts by customer.
53. What is the total value of unpaid invoices?
54. Find customers who have partial payment status on multiple invoices.
55. Calculate the average payment cycle (invoice date to payment date).

### Production & Quality
56. What is the production completion rate (produced vs. planned) by product?
57. Show quality inspection pass rates by inspector.
58. Find products with the highest failure rates in quality inspections.
59. Display production orders that are behind schedule.
60. What is the average production time by product type?

### Employee & HR Analytics
61. What is the employee distribution across countries?
62. Show salary statistics (min, max, avg) by job grade.
63. Find departments with budget utilization rates.
64. How many employees were hired each year for the last 5 years?
65. Show the average tenure of employees by department.

### Complex Business Questions
66. Which products generate the most profit margin and are frequently ordered?
67. Find customers who haven't placed orders in the last 6 months.
68. Show supplier performance: on-time delivery rate, quality pass rate, and rating.
69. What is the inventory turnover ratio for each product?
70. Display the top 10 products by total sales volume and revenue.

### Geographic Analysis
71. What is the total sales revenue by country/region?
72. Show supplier distribution across different regions.
73. Find the most profitable sales regions.
74. Display customer acquisition trend by country over time.

### Order Fulfillment
75. What percentage of sales orders are delivered on time?
76. Show average order processing time from order date to delivery date.
77. Find sales orders with shipping delays (delivery after expected date).
78. Calculate the average order value by customer type (Business/Individual).

### Trend & Pattern Analysis
79. Show year-over-year growth in sales revenue.
80. What is the seasonal pattern in sales orders (by month)?
81. Display the correlation between discount percentage and order size.
82. Find the best-selling products in each quarter of 2024.

## **EXPERT LEVEL QUERIES**

### Complex Aggregations
83. Show a comprehensive sales dashboard: YTD revenue, top customers, top products, pending invoices.
84. Calculate customer lifetime value (total revenue per customer).
85. Find products that are frequently bought together (market basket analysis).
86. Show the complete supply chain: suppliers → purchase → production → sales → customers.
87. Calculate ROI for each product (profit/cost ratio).

### Data Quality & Audit
88. Find orphaned records (orders without items, inspections without orders, etc.).
89. Identify data inconsistencies (e.g., delivered orders without delivery dates).
90. Show duplicate or suspicious entries in any table.
91. Find employees who are managers but have no direct reports.
92. Identify products that have inventory but have never been sold.

### Advanced Analytics
93. Show employee performance metrics: orders processed, average order value, customer satisfaction.
94. Calculate the Pareto principle (80/20 rule): which 20% of customers generate 80% of revenue?
95. Display the complete profit & loss statement from the database.
96. Show working capital analysis: inventory value, receivables, payables.
97. Calculate supplier lead time variance and reliability scores.

### Forecasting & Planning
98. Based on historical data, predict next month's sales by product category.
99. Identify products that need reordering based on consumption patterns.
100. Show capacity utilization: production capacity vs. actual production by month.

---

## Query Complexity Levels:
- **Questions 1-25**: Basic SELECT queries with WHERE clauses
- **Questions 26-49**: Multi-table JOINs 
- **Questions 50-82**: Aggregations with GROUP BY, window functions
- **Questions 83-100**: Complex analytical queries, subqueries, CTEs

---

*These questions cover all major aspects of the database and provide excellent practice for SQL query generation using natural language to SQL systems.*
