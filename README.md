# Retail Analytics SQL Case Study

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-336791?style=flat&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced-4479A1?style=flat&logo=databricks&logoColor=white)
![Status](https://img.shields.io/badge/Status-Complete-2E7D32?style=flat)

A complete SQL case study built on a simulated Kenyan retail database. Answers 13 real business questions across revenue, customer behaviour, product performance, and operations — covering the full range of SQL skills tested in data analyst interviews.

---

## Database Schema

```
regions ──< customers ──< orders ──< order_items >── products >── categories
```

| Table | Rows | Description |
|---|---|---|
| `regions` | 6 | Kenyan regions (Nairobi, Mombasa, Kisumu…) |
| `customers` | 12 | Customers with tiers (Bronze → Platinum) |
| `orders` | 25 | Orders with status, payment method, dates |
| `order_items` | 38 | Line items linking orders to products |
| `products` | 15 | Products with cost price + unit price |
| `categories` | 10 | Hierarchical (parent → subcategory) |

---

## Business Questions Answered

### Revenue & Sales
- Q1. Monthly revenue trend for 2024
- Q2. Top 5 products by revenue (with % share)
- Q3. Gross profit margin per product

### Customer Analysis
- Q4. Top 10 customers by lifetime value
- Q5. Average order value by customer tier
- Q6. Churned customers (no order in 90 days)
- Q7. Customer revenue ranking with NTILE quartiles

### Product & Inventory
- Q8. Products at stockout risk
- Q9. Month-over-month revenue growth rate (LAG)
- Q10. Category revenue using recursive CTE

### Operations & Payments
- Q11. Return and cancellation rate per product
- Q12. Revenue share by payment method (M-Pesa vs Card vs Cash)
- Q13. Regional sales performance

---

## SQL Concepts Demonstrated

| Concept | Used In |
|---|---|
| Multi-table JOINs (3-4 tables) | Q1, Q2, Q3, Q4 |
| CTEs (`WITH` clauses) | Q5, Q9, Q10 |
| Recursive CTEs | Q10 (category hierarchy) |
| Window Functions (`RANK`, `LAG`, `NTILE`, `SUM OVER`) | Q2, Q7, Q9, Q12 |
| Conditional aggregation (`CASE WHEN`) | Q8, Q11 |
| Subqueries & `HAVING` | Q6 |
| Date functions | Q1, Q6, Q9 |
| `NULLIF` for safe division | Q3, Q9, Q11 |

---

## How to Run

```bash
# 1. Create the database
createdb retail_db

# 2. Load schema + seed data
psql -U postgres -d retail_db -f schema/setup.sql

# 3. Run any query file
psql -U postgres -d retail_db -f queries/business_questions.sql

# Or open in your SQL client (DBeaver, TablePlus, pgAdmin) and run interactively
```

---

## Project Structure

```
retail-analytics-sql/
├── schema/
│   └── setup.sql            # Tables + seed data (run this first)
├── queries/
│   └── business_questions.sql  # 13 business questions with answers
├── reports/                 # Output screenshots / exported CSVs
└── README.md
```

---

*Rawlings Muhinja · [muhinja2002@gmail.com](mailto:muhinja2002@gmail.com) · [datascienceportfol.io/muhinja2002](http://datascienceportfol.io/muhinja2002)*
