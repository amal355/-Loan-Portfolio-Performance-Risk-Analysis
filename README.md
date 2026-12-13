#python link 
https://colab.research.google.com/drive/1dYT0aw8GBTXZVcQbc4q6DdBLt3fJpVdj?usp=sharing

#drive link 
https://drive.google.com/drive/folders/1M_9ozMBwwpbuJSM40QYnaw-4EdN6Phhe?usp=drive_link

# Loan Portfolio Performance & Risk Analysis

An end-to-end data analytics group project: from raw Excel data to cleaned tables, a data model, DAX KPIs, Python outlier analysis, SQL Server queries, dashboards (Power BI, Excel, Tableau) and business recommendations.

**Tools:** Power BI (Power Query, DAX) · Python (pandas, seaborn) · SQL Server · Tableau · Excel

---

## Table of Contents
1. [Project Idea](#project-idea)
2. [Dataset](#dataset)
3. [Problems We Found](#problems-we-found)
4. [Goals](#goals)
5. [Work Plan](#work-plan)
6. [Team and Roles](#team-and-roles)
7. [Data Cleaning (Power Query)](#data-cleaning-power-query)
8. [Data Model](#data-model)
9. [KPIs (DAX Measures)](#kpis-dax-measures)
10. [Python Analysis](#python-analysis)
11. [Dashboards](#dashboards)
12. [SQL Server](#sql-server)
13. [Key Insights](#key-insights)
14. [Recommendations](#recommendations)
15. [Repository Files](#repository-files)
16. [Instructor](#instructor)

---

## Project Idea

We analyze the loan portfolio of a lending business to understand **how many loans are approved, how much is lent, how well installments are collected, and where customer service is failing**. The goal is to turn raw, messy operational data into clean tables, trusted KPIs and dashboards that help managers make decisions on approvals, collections and complaint handling.

## Dataset

Source file: `Sales_KPIs_Realistic.xlsx` (9 sheets).

| Sheet | Type | Description |
|---|---|---|
| Loan Details | Fact | Loan applications: product, branch, officer, dates, requested and approved amounts, tenure |
| Collection Status | Fact | Installments and their status (Paid / Overdue / Missed) |
| Customer Complaints | Fact | Complaints, type, resolution status, linked transaction |
| Customer Details | Dimension | Customer ID, name, gender, date of birth |
| Sales Officer | Dimension | Officer ID and names |
| Branch | Dimension | Branch ID and name |
| Complaint Type | Dimension | Complaint type lookup |
| Document Details | Dimension | ID copy, salary proof, address proof per customer |
| Visit Outcome | Dimension | Customer visits and notes |

**Scale:** 1,000 loan applications · 100 customers · 20 sales officers · 10 branches · 3,583 installments (approved loans) · 150 complaints · 200 customer visits · 5 loan products.

> The data is synthetic and used for learning purposes only.

## Problems We Found

- **Incomplete / dirty records:** 52 of 150 complaints have no linked transaction, plus header rows, blank rows and formula helper columns inside the raw sheets.
- **Collection risk:** 365 of 3,583 installments on approved loans are overdue or missed (10.2%).
- **Slow complaint resolution:** only 49 of 150 complaints are resolved (33%); 58 are pending and 43 escalated.

## Goals

1. **Clean and prepare** the data (structure, types, missing values) with Power Query.
2. **Model and measure:** build the data model and 18 DAX measures for the core KPIs.
3. **Explore** distributions and outliers with Python boxplots.
4. **Visualize** results in Power BI, Excel and Tableau dashboards.
5. **Query and validate** with SQL Server (business questions and data quality rules).
6. **Act on insights** with clear business recommendations.

## Work Plan

| Stage | Work | Owner | Tool |
|---|---|---|---|
| 1 | Data cleaning and preparation | Amal | Power Query (Power BI) |
| 2 | Data modeling | Engy | Power BI |
| 3 | DAX measures and Python outlier analysis | Mina | Power BI, Python |
| 4 | Dashboards (Power BI + Excel pivots/dashboard) | Engy | Power BI, Excel |
| 5 | SQL queries and Tableau KPI dashboard | Youssef | SQL Server, Tableau |
| 6 | Insights, recommendations and final presentation | Whole team | PowerPoint |

## Team and Roles

| Member | Role | Contribution |
|---|---|---|
| **Amal** | Data Cleaning | Cleaned 9 tables and handled 13 data issues using Power Query |
| **Mina** | DAX & Python | DAX measures in Power BI; Python boxplots and outlier checks |
| **Engy** | Data Model & Dashboards | Data model, Power BI dashboard, Excel pivots and dashboard |
| **Youssef** | SQL & Tableau | 13 SQL Server queries and the Tableau KPI dashboard |

## Data Cleaning (Power Query)

Main steps applied across the tables:

- Promoted headers, removed junk/helper columns and blank rows (e.g. `Page`, `Amounts`, `Column1`).
- Trimmed spaces in text columns to avoid hidden mismatches when linking tables.
- Set correct data types (dates, currency, whole numbers).
- Fixed Excel serial-number dates (e.g. `45046` → 30 Apr 2023) in Collections and Complaints.
- Removed duplicate IDs in every table.
- Fixed the header typo `Fist Name` → `First Name`; added the missing officer `EMP4` as "Unknown Officer (EMP4)" so its loans don't show a blank officer.
- Removed personal data not needed for any KPI (National ID, Phone Number).
- Kept only installments of **approved** loans (2,920 invalid rows removed).
- Labelled the 52 complaints without a Transaction ID as "Not linked" instead of deleting them.

**Added columns:** Age (calculated at 31 Dec 2024), Age Group and Age Group Order, Documents Provided / Documents Complete, Days to Disburse, Application Month and Year, Approved Flag, Installment No, Is Paid, Linked To Loan, Visit Year.

**New helper tables:** `Products` (5 rows) and `Calendar` (1,096 days, 1 Jan 2023 – 31 Dec 2025, marked as date table).

## Data Model

A star-schema style model with **10 active one-to-many relationships** (single direction):

- **Fact table:** Loan Details
- **Dimensions / related tables:** Customer Details, Officers, Branch, Products, Calendar, Collection Status, Customer Complaints, Complaint Types, Documents, Visits
- **Keys:** Transaction ID, Customer ID, Branch ID, Officer ID, Product ID, Complaint Type ID, Date

All measures are stored in a dedicated `Dax_Measures` table.

## KPIs (DAX Measures)

**Loans**
| Measure | Meaning |
|---|---|
| Total Loan Amount | Sum of approved loan amounts |
| Total Applications | Count of loan applications |
| Approval Rate % | Approved loans / applications |
| Avg Loan Amount | Average approved loan |
| Avg Days to Disburse | Application to disbursement |
| Loan Amount Share % | Share of the total loan amount |

**Collections and Risk**
| Measure | Meaning |
|---|---|
| Collected Amount | Sum of paid installments |
| Collection Rate % | Paid / total installments |
| Overdue & Missed | Count of unpaid installments |
| Delinquency Rate % | Overdue & missed / installments |
| Loans At Risk | Loans with unpaid installments |
| Doc Completion Rate % | Customers with full documents |

**Customers and Service**
| Measure | Meaning |
|---|---|
| Total Customers | Count of customers |
| Avg Customer Age | Mean age from date of birth |
| Total Complaints | Count of complaints |
| Complaint Rate % | Complaints vs. portfolio size |
| Total Visits | Count of customer visits |
| Visits per Customer | Visits / customers |

## Python Analysis

Pandas loads the Excel sheets and adds `Days to Disburse`, `Approval Ratio` and `Age`. One reusable `box()` helper draws all seaborn boxplots used for outlier checks.

- **Approved loan amount:** medians are similar across products; highest for Education Loan (about 76K). No outliers.
- **Approval ratio:** the median approved loan is about 20% of the requested amount. Personal Loan shows the most outliers.

## Dashboards

**Power BI** (dark green and white theme, slicers and page navigation on every page):

| Page | Content |
|---|---|
| Home | Landing page with navigation to every report page |
| Executive Overview | KPI cards, trend line, bar chart, pie chart |
| Sales & Origination | KPI cards, bar charts, pie and scatter chart |
| Credit Risk & KYC | KPI cards, bar charts, trend line, donut |
| Complaints & Visits | KPI cards, bar charts, trend line, donut |
| Customer Insights | KPI cards, bar chart, donut |

**Excel:** pivot tables and a dashboard. **Tableau:** KPI dashboard with sheets Loan by Branch, Loan by Product, Loan by Officer, Total Loans and Total Customers.

<!-- Add screenshots here, e.g.:
![Executive Overview](images/executive-overview.png)
-->

## SQL Server

13 queries covering:

| # | Topic |
|---|---|
| Q1–Q4 | `SELECT TOP`, `WHERE` with `AND`, `IN` / `BETWEEN` / `LIKE`, `ORDER BY` with calculated columns |
| Q5–Q8 | `GROUP BY` + `HAVING`, multi-table `INNER JOIN`, `LEFT JOIN` anti-join, subquery in `WHERE` |
| Q9 | `CASE` loan classification (High / Medium / Small) |
| Q10 | Constraints: `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `CHECK`, `DEFAULT` |
| Q11 | Handling NULLs with `COALESCE` + `NULLIF` |
| Q12 | Finding and deleting duplicate visits with a CTE and `ROW_NUMBER()` |
| Q13 | Outlier detection (customer age, installment amount) |

## Key Insights

| Metric | Result |
|---|---|
| Approval rate | **54.6%** (546 of 1,000 applications). Personal Loan highest (59.7%), Home Loan lowest (47.5%) |
| Approved portfolio | **38.6M** total, average loan 70.7K. Personal, Business and Auto about 8.2M each; Home Loan lowest at 6.7M |
| Branch concentration | Hernandezhaven, Franciscoport and Angelastad bring about **33%** of approved volume; East Carrie is lowest |
| Collection risk | **10.2%**: 365 installments worth 2.0M overdue or missed, touching 266 loans |
| Complaints | Only **33%** resolved (49 of 150); 52 have no linked transaction |

## Recommendations

1. **Review Home Loan approval criteria:** lowest approval rate and smallest portfolio; check whether rejections come from policy or process.
2. **Start early collection follow-up:** 266 loans have overdue or missed installments; contact customers before they miss more payments.
3. **Fix complaint handling:** link every complaint to a transaction and clear the 58 pending and 43 escalated cases.
4. **Speed up disbursement:** median time is 6 days in Williamhaven and East Carrie vs. 4 in North Phillip.
5. **Improve document completion:** push customers to complete all required documents to reduce delays on the bank side.

## Repository Files

```
.
├── README.md
├── data/
│   └── Sales_KPIs_Realistic.xlsx          # Raw dataset (9 sheets)
├── powerbi/
│   └── project_5.pbix                     # Power BI report (cleaning, model, DAX, dashboards)
├── presentation/
│   └── Loan_Portfolio_Project_Presentation_finalll.pptx
├── python/                                # Boxplot / outlier analysis (add notebook or script)
├── sql/                                   # SQL Server queries Q1–Q13 (add .sql files)
├── tableau/                               # Tableau KPI dashboard (add workbook)
└── images/                                # Dashboard screenshots
```

## Instructor

**Adham Osama**

---

*Group project for the Data Analytics course.*
