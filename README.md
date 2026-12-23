# Online Retail Sales and Customer Analysis: An SQL Case Study
 
## Table of Contents
1. [Introduction](#introduction)
2. [Objective](#objective)
3. [Dataset](#dataset)
4. [Tools](#tools)
5. [Data Cleaning](#data-cleaning)
6. [Database Design](#database-design)
7. [Questions and Analysis](#questions-and-analysis)
8. [Key Findings](#key-findings)
9. [Recommendations](#recommendations)
10. [Limitations](#limitations)
 
## Introduction
An online retailer has a year of transaction records. In this case study I act as its data analyst and use SQL to understand how the business is performing.
 
## Objective
To find out what drives sales, which products and customers matter most, and how much is lost to cancellations, then suggest actions based on the results.
 
## Dataset
- **Source:** [UCI Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail)
- **Period:** 1 December 2010 to 9 December 2011
- **Size:** 541,909 rows, 8 columns, 38 countries
- **One row:** one product line on an invoice
 
| Column | Meaning |
| --- | --- |
| InvoiceNo | Invoice number; starts with C if cancelled |
| StockCode | Product code |
| Description | Product name |
| Quantity | Units on the line |
| InvoiceDate | Date and time of the invoice |
| UnitPrice | Price per unit, in pounds sterling |
| CustomerID | Customer number (missing in some rows) |
| Country | Customer's country |
 
## Tools
PostgreSQL, pgAdmin, GitHub
 
## Data Cleaning
| Issue | Rows | Action |
| --- | --- | --- |
| Extra duplicate rows | 5,268 | Removed, assumed to be entry errors |
| Missing customer ID | 135,080 | Kept for sales, excluded from customer analysis |
| Cancelled lines | 9,288 | Flagged and analysed separately |
| Negative quantity, not cancelled | 1,336 | Excluded from sales |
| Zero or negative price | 2,517 | Excluded from sales |
| Postage, fees and other non-products | - | Flagged and excluded from sales |

Issue counts are from the raw data, and some rows have more than one issue.


## Database Design 
```mermaid
erDiagram
    customers |o--o{ invoices : places
    invoices ||--|{ invoice_items : contains
    products ||--o{ invoice_items : "appears in"
```

The `sales` view joins invoices, invoice_items and products, and keeps only valid product sales.
