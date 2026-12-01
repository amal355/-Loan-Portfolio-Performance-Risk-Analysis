USE seleskpis;
GO

-- ===== A. Loan Portfolio =====

-- A1  Portfolio summary
SELECT
    COUNT(*) AS Total_Applications,
    SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) AS Approved,
    SUM(CASE WHEN Approval_Status = 'No'  THEN 1 ELSE 0 END) AS Rejected,
    ROUND(100.0 * SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Approval_Rate_Pct,
    SUM(Requested_Amount) AS Total_Requested,
    SUM(Loan_Amount) AS Total_Disbursed,
    ROUND(AVG(CASE WHEN Approval_Status = 'Yes' THEN Loan_Amount END), 2) AS Avg_Approved_Loan,
    ROUND(AVG(1.0 * Tenure_Months), 1) AS Avg_Tenure_Months,
    ROUND(AVG(CASE WHEN Approval_Status = 'Yes' THEN 1.0 * DATEDIFF(day, Application_Date, Disbursement_Date) END), 1) AS Avg_Days_To_Disburse
FROM Loan_Details;

-- A2  Approval rate and amounts by branch
SELECT
    Branch_Name,
    COUNT(*) AS Applications,
    SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) AS Approved,
    ROUND(100.0 * SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Approval_Rate_Pct,
    SUM(Requested_Amount) AS Total_Requested,
    SUM(Loan_Amount) AS Total_Disbursed,
    ROUND(AVG(CASE WHEN Approval_Status = 'Yes' THEN Loan_Amount END), 2) AS Avg_Approved_Loan
FROM Loan_Details
GROUP BY Branch_Name
ORDER BY Total_Disbursed DESC;

-- A3  Approval rate and amounts by product
SELECT
    Product_Name,
    COUNT(*) AS Applications,
    SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) AS Approved,
    ROUND(100.0 * SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Approval_Rate_Pct,
    SUM(Requested_Amount) AS Total_Requested,
    SUM(Loan_Amount) AS Total_Disbursed,
    ROUND(AVG(1.0 * Tenure_Months), 1) AS Avg_Tenure_Months
FROM Loan_Details
GROUP BY Product_Name
ORDER BY Total_Disbursed DESC;

-- A4  Sales officer performance and ranking
SELECT
    RANK() OVER (ORDER BY SUM(l.Loan_Amount) DESC) AS Rank_By_Disbursed,
    l.Officer_ID,
    COALESCE(o.Sales_Officer, 'Unknown officer') AS Sales_Officer,
    COUNT(*) AS Applications,
    SUM(CASE WHEN l.Approval_Status = 'Yes' THEN 1 ELSE 0 END) AS Approved,
    ROUND(100.0 * SUM(CASE WHEN l.Approval_Status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Approval_Rate_Pct,
    SUM(l.Loan_Amount) AS Total_Disbursed
FROM Loan_Details l
LEFT JOIN Sales_Officers o ON o.Officer_ID = l.Officer_ID
GROUP BY l.Officer_ID, o.Sales_Officer
ORDER BY Rank_By_Disbursed;

-- A5  Monthly trend of applications and disbursements
SELECT
    YEAR(Application_Date) AS Yr,
    MONTH(Application_Date) AS Mth,
    COUNT(*) AS Applications,
    SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) AS Approved,
    ROUND(100.0 * SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Approval_Rate_Pct,
    SUM(Loan_Amount) AS Total_Disbursed
FROM Loan_Details
GROUP BY YEAR(Application_Date), MONTH(Application_Date)
ORDER BY Yr, Mth;

-- A6  Processing time (application to disbursement) by product
SELECT
    Product_Name,
    COUNT(*) AS Loans,
    ROUND(AVG(1.0 * DATEDIFF(day, Application_Date, Disbursement_Date)), 1) AS Avg_Days,
    MIN(DATEDIFF(day, Application_Date, Disbursement_Date)) AS Min_Days,
    MAX(DATEDIFF(day, Application_Date, Disbursement_Date)) AS Max_Days
FROM Loan_Details
WHERE Approval_Status = 'Yes'
GROUP BY Product_Name
ORDER BY Avg_Days;

-- A7  Approval rate by gender
SELECT
    c.Gender,
    COUNT(*) AS Applications,
    SUM(CASE WHEN l.Approval_Status = 'Yes' THEN 1 ELSE 0 END) AS Approved,
    ROUND(100.0 * SUM(CASE WHEN l.Approval_Status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Approval_Rate_Pct,
    SUM(l.Loan_Amount) AS Total_Disbursed
FROM Loan_Details l
JOIN Customers c ON c.Customer_ID = l.Customer_ID
GROUP BY c.Gender
ORDER BY Applications DESC;

-- A8  Approval rate by customer age group
WITH x AS (
    SELECT l.*,
           DATEDIFF(year, c.Date_of_Birth, l.Application_Date)
           - CASE WHEN DATEADD(year, DATEDIFF(year, c.Date_of_Birth, l.Application_Date), c.Date_of_Birth) > l.Application_Date
                  THEN 1 ELSE 0 END AS Age
    FROM Loan_Details l
    JOIN Customers c ON c.Customer_ID = l.Customer_ID
)
SELECT
    CASE WHEN Age < 30 THEN '1) Under 30'
         WHEN Age < 40 THEN '2) 30-39'
         WHEN Age < 50 THEN '3) 40-49'
         WHEN Age < 60 THEN '4) 50-59'
         ELSE '5) 60+' END AS Age_Group,
    COUNT(*) AS Applications,
    SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) AS Approved,
    ROUND(100.0 * SUM(CASE WHEN Approval_Status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Approval_Rate_Pct,
    SUM(Loan_Amount) AS Total_Disbursed
FROM x
GROUP BY CASE WHEN Age < 30 THEN '1) Under 30'
              WHEN Age < 40 THEN '2) 30-39'
              WHEN Age < 50 THEN '3) 40-49'
              WHEN Age < 60 THEN '4) 50-59'
              ELSE '5) 60+' END
ORDER BY Age_Group;

-- ===== B. Collections =====

-- B1  Overall collection summary (approved loans only)
SELECT
    COUNT(*) AS Total_Installments,
    SUM(CASE WHEN c.Status = 'Paid'    THEN 1 ELSE 0 END) AS Paid,
    SUM(CASE WHEN c.Status = 'Missed'  THEN 1 ELSE 0 END) AS Missed,
    SUM(CASE WHEN c.Status = 'Overdue' THEN 1 ELSE 0 END) AS Overdue,
    ROUND(100.0 * SUM(CASE WHEN c.Status = 'Paid' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Collection_Rate_Pct,
    ROUND(SUM(c.Installment_Amount), 2) AS Amount_Due,
    ROUND(SUM(CASE WHEN c.Status = 'Paid' THEN c.Installment_Amount ELSE 0 END), 2) AS Amount_Collected,
    ROUND(SUM(CASE WHEN c.Status <> 'Paid' THEN c.Installment_Amount ELSE 0 END), 2) AS Amount_Not_Collected,
    ROUND(100.0 * SUM(CASE WHEN c.Status = 'Paid' THEN c.Installment_Amount ELSE 0 END) / SUM(c.Installment_Amount), 1) AS Collection_Rate_By_Amount_Pct
FROM Collection_Status c
JOIN Loan_Details l ON l.Transaction_ID = c.Transaction_ID
WHERE l.Approval_Status = 'Yes';

-- B2  Collection rate by branch
SELECT
    l.Branch_Name,
    COUNT(*) AS Installments,
    SUM(CASE WHEN c.Status = 'Paid' THEN 1 ELSE 0 END) AS Paid,
    SUM(CASE WHEN c.Status <> 'Paid' THEN 1 ELSE 0 END) AS Not_Paid,
    ROUND(100.0 * SUM(CASE WHEN c.Status = 'Paid' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Collection_Rate_Pct,
    ROUND(SUM(CASE WHEN c.Status <> 'Paid' THEN c.Installment_Amount ELSE 0 END), 2) AS Amount_Not_Collected
FROM Collection_Status c
JOIN Loan_Details l ON l.Transaction_ID = c.Transaction_ID
WHERE l.Approval_Status = 'Yes'
GROUP BY l.Branch_Name
ORDER BY Collection_Rate_Pct DESC;

-- B3  Collection rate by product
SELECT
    l.Product_Name,
    COUNT(*) AS Installments,
    SUM(CASE WHEN c.Status = 'Paid'    THEN 1 ELSE 0 END) AS Paid,
    SUM(CASE WHEN c.Status = 'Missed'  THEN 1 ELSE 0 END) AS Missed,
    SUM(CASE WHEN c.Status = 'Overdue' THEN 1 ELSE 0 END) AS Overdue,
    ROUND(100.0 * SUM(CASE WHEN c.Status = 'Paid' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Collection_Rate_Pct,
    ROUND(SUM(CASE WHEN c.Status <> 'Paid' THEN c.Installment_Amount ELSE 0 END), 2) AS Amount_Not_Collected
FROM Collection_Status c
JOIN Loan_Details l ON l.Transaction_ID = c.Transaction_ID
WHERE l.Approval_Status = 'Yes'
GROUP BY l.Product_Name
ORDER BY Collection_Rate_Pct DESC;

-- B4  Collection rate by sales officer
SELECT
    l.Officer_ID,
    COALESCE(o.Sales_Officer, 'Unknown officer') AS Sales_Officer,
    COUNT(*) AS Installments,
    SUM(CASE WHEN c.Status = 'Paid' THEN 1 ELSE 0 END) AS Paid,
    ROUND(100.0 * SUM(CASE WHEN c.Status = 'Paid' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Collection_Rate_Pct,
    ROUND(SUM(CASE WHEN c.Status <> 'Paid' THEN c.Installment_Amount ELSE 0 END), 2) AS Amount_Not_Collected
FROM Collection_Status c
JOIN Loan_Details l ON l.Transaction_ID = c.Transaction_ID
LEFT JOIN Sales_Officers o ON o.Officer_ID = l.Officer_ID
WHERE l.Approval_Status = 'Yes'
GROUP BY l.Officer_ID, o.Sales_Officer
ORDER BY Collection_Rate_Pct DESC;

-- B5  Monthly collection trend
SELECT
    YEAR(c.Collection_Date) AS Yr,
    MONTH(c.Collection_Date) AS Mth,
    COUNT(*) AS Installments,
    SUM(CASE WHEN c.Status = 'Paid' THEN 1 ELSE 0 END) AS Paid,
    ROUND(100.0 * SUM(CASE WHEN c.Status = 'Paid' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Collection_Rate_Pct,
    ROUND(SUM(c.Installment_Amount), 2) AS Amount_Due,
    ROUND(SUM(CASE WHEN c.Status = 'Paid' THEN c.Installment_Amount ELSE 0 END), 2) AS Amount_Collected
FROM Collection_Status c
JOIN Loan_Details l ON l.Transaction_ID = c.Transaction_ID
WHERE l.Approval_Status = 'Yes'
GROUP BY YEAR(c.Collection_Date), MONTH(c.Collection_Date)
ORDER BY Yr, Mth;

-- B6  Top 10 customers by unpaid amount
SELECT TOP 10
    cu.Customer_ID,
    cu.Customer_Name,
    COUNT(*) AS Installments,
    SUM(CASE WHEN c.Status <> 'Paid' THEN 1 ELSE 0 END) AS Late_Installments,
    ROUND(100.0 * SUM(CASE WHEN c.Status <> 'Paid' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Late_Rate_Pct,
    ROUND(SUM(CASE WHEN c.Status <> 'Paid' THEN c.Installment_Amount ELSE 0 END), 2) AS Amount_Not_Collected
FROM Collection_Status c
JOIN Loan_Details l  ON l.Transaction_ID = c.Transaction_ID
JOIN Customers cu    ON cu.Customer_ID = l.Customer_ID
WHERE l.Approval_Status = 'Yes'
GROUP BY cu.Customer_ID, cu.Customer_Name
ORDER BY Amount_Not_Collected DESC;

-- ===== C. Complaints =====

-- C1  Complaints by type and resolution status
SELECT
    t.Complaint_Type,
    COUNT(*) AS Complaints,
    SUM(CASE WHEN c.Resolution_Status = 'Resolved'  THEN 1 ELSE 0 END) AS Resolved,
    SUM(CASE WHEN c.Resolution_Status = 'Pending'   THEN 1 ELSE 0 END) AS Pending,
    SUM(CASE WHEN c.Resolution_Status = 'Escalated' THEN 1 ELSE 0 END) AS Escalated,
    ROUND(100.0 * SUM(CASE WHEN c.Resolution_Status = 'Resolved' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Resolution_Rate_Pct
FROM Customer_Complaints c
JOIN Complaint_Types t ON t.Complaint_Type_ID = c.Complaint_Type_ID
GROUP BY t.Complaint_Type
ORDER BY Complaints DESC;

-- C2  Overall complaint resolution KPIs
SELECT
    COUNT(*) AS Total_Complaints,
    SUM(CASE WHEN Resolution_Status = 'Resolved'  THEN 1 ELSE 0 END) AS Resolved,
    SUM(CASE WHEN Resolution_Status = 'Pending'   THEN 1 ELSE 0 END) AS Pending,
    SUM(CASE WHEN Resolution_Status = 'Escalated' THEN 1 ELSE 0 END) AS Escalated,
    ROUND(100.0 * SUM(CASE WHEN Resolution_Status = 'Resolved' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Resolution_Rate_Pct,
    ROUND(100.0 * SUM(CASE WHEN Resolution_Status <> 'Resolved' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Open_Rate_Pct,
    COUNT(DISTINCT Customer_ID) AS Customers_Complaining
FROM Customer_Complaints;

-- C3  Complaints by branch (complaints linked to a loan)
WITH loans AS (
    SELECT Branch_Name, COUNT(*) AS Applications
    FROM Loan_Details
    GROUP BY Branch_Name
),
cmp AS (
    SELECT l.Branch_Name,
           COUNT(*) AS Complaints,
           SUM(CASE WHEN c.Resolution_Status <> 'Resolved' THEN 1 ELSE 0 END) AS Open_Complaints
    FROM Customer_Complaints c
    JOIN Loan_Details l ON l.Transaction_ID = c.Transaction_ID
    GROUP BY l.Branch_Name
)
SELECT
    loans.Branch_Name,
    loans.Applications,
    COALESCE(cmp.Complaints, 0) AS Complaints,
    COALESCE(cmp.Open_Complaints, 0) AS Open_Complaints,
    ROUND(100.0 * COALESCE(cmp.Complaints, 0) / loans.Applications, 1) AS Complaints_Per_100_Loans
FROM loans
LEFT JOIN cmp ON cmp.Branch_Name = loans.Branch_Name
ORDER BY Complaints DESC;

-- C4  Monthly complaint trend
SELECT
    YEAR(Complaint_Date) AS Yr,
    MONTH(Complaint_Date) AS Mth,
    COUNT(*) AS Complaints,
    SUM(CASE WHEN Resolution_Status <> 'Resolved' THEN 1 ELSE 0 END) AS Open_Complaints
FROM Customer_Complaints
GROUP BY YEAR(Complaint_Date), MONTH(Complaint_Date)
ORDER BY Yr, Mth;

-- C5  Top 10 customers by number of complaints
SELECT TOP 10
    cu.Customer_ID,
    cu.Customer_Name,
    COUNT(*) AS Complaints,
    SUM(CASE WHEN c.Resolution_Status <> 'Resolved' THEN 1 ELSE 0 END) AS Open_Complaints
FROM Customer_Complaints c
JOIN Customers cu ON cu.Customer_ID = c.Customer_ID
GROUP BY cu.Customer_ID, cu.Customer_Name
ORDER BY Complaints DESC, Open_Complaints DESC, cu.Customer_ID;

-- ===== D. Visits And Documents =====

-- D1  Field visits by outcome
SELECT
    Visit_Outcome_ID,
    COUNT(*) AS Visits,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS Share_Pct,
    COUNT(DISTINCT Customer_ID) AS Customers_Visited
FROM Visits
GROUP BY Visit_Outcome_ID
ORDER BY Visit_Outcome_ID;

-- D2  Missing documents by type
SELECT
    COUNT(*) AS Customers,
    SUM(CASE WHEN ID_Copy = 'No'       THEN 1 ELSE 0 END) AS Missing_ID_Copy,
    SUM(CASE WHEN Salary_Proof = 'No'  THEN 1 ELSE 0 END) AS Missing_Salary_Proof,
    SUM(CASE WHEN Address_Proof = 'No' THEN 1 ELSE 0 END) AS Missing_Address_Proof,
    SUM(CASE WHEN ID_Copy = 'Yes' AND Salary_Proof = 'Yes' AND Address_Proof = 'Yes' THEN 1 ELSE 0 END) AS Fully_Documented,
    ROUND(100.0 * SUM(CASE WHEN ID_Copy = 'Yes' AND Salary_Proof = 'Yes' AND Address_Proof = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Fully_Documented_Pct
FROM Documents;

-- D3  Document completeness vs loan approval rate
WITH d AS (
    SELECT Customer_ID,
           (CASE WHEN ID_Copy = 'Yes' THEN 1 ELSE 0 END
          + CASE WHEN Salary_Proof = 'Yes' THEN 1 ELSE 0 END
          + CASE WHEN Address_Proof = 'Yes' THEN 1 ELSE 0 END) AS Docs_Submitted
    FROM Documents
)
SELECT
    d.Docs_Submitted,
    COUNT(DISTINCT d.Customer_ID) AS Customers,
    COUNT(*) AS Applications,
    SUM(CASE WHEN l.Approval_Status = 'Yes' THEN 1 ELSE 0 END) AS Approved,
    ROUND(100.0 * SUM(CASE WHEN l.Approval_Status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS Approval_Rate_Pct
FROM d
JOIN Loan_Details l ON l.Customer_ID = d.Customer_ID
GROUP BY d.Docs_Submitted
ORDER BY d.Docs_Submitted;

-- ===== E. Customer Risk =====
-- Risk score = late rate (>=75%: 3, >=60%: 2, >=45%: 1) + 1 if open complaint + 1 if 2+ missing documents
-- Low 0-1, Medium 2-3, High 4+   (approved loans only)
DROP VIEW IF EXISTS dbo.vw_Customer_Risk;
GO
CREATE VIEW dbo.vw_Customer_Risk AS
WITH pay AS (
    SELECT l.Customer_ID,
           COUNT(*) AS Installments,
           SUM(CASE WHEN c.Status <> 'Paid' THEN 1 ELSE 0 END) AS Late_Installments,
           SUM(CASE WHEN c.Status <> 'Paid' THEN c.Installment_Amount ELSE 0 END) AS Amount_Not_Collected
    FROM Collection_Status c
    JOIN Loan_Details l ON l.Transaction_ID = c.Transaction_ID
    WHERE l.Approval_Status = 'Yes'
    GROUP BY l.Customer_ID
),
cmp AS (
    SELECT Customer_ID, SUM(CASE WHEN Resolution_Status <> 'Resolved' THEN 1 ELSE 0 END) AS Open_Complaints
    FROM Customer_Complaints
    GROUP BY Customer_ID
),
doc AS (
    SELECT Customer_ID,
           (CASE WHEN ID_Copy = 'No' THEN 1 ELSE 0 END
          + CASE WHEN Salary_Proof = 'No' THEN 1 ELSE 0 END
          + CASE WHEN Address_Proof = 'No' THEN 1 ELSE 0 END) AS Missing_Docs
    FROM Documents
),
scored AS (
    SELECT cu.Customer_ID, cu.Customer_Name, pay.Installments, pay.Late_Installments,
           ROUND(100.0 * pay.Late_Installments / pay.Installments, 1) AS Late_Rate_Pct,
           ROUND(pay.Amount_Not_Collected, 2) AS Amount_Not_Collected,
           COALESCE(cmp.Open_Complaints, 0) AS Open_Complaints,
           COALESCE(doc.Missing_Docs, 0) AS Missing_Docs,
           (CASE WHEN 100.0 * pay.Late_Installments / pay.Installments >= 75 THEN 3
                 WHEN 100.0 * pay.Late_Installments / pay.Installments >= 60 THEN 2
                 WHEN 100.0 * pay.Late_Installments / pay.Installments >= 45 THEN 1
                 ELSE 0 END
          + CASE WHEN COALESCE(cmp.Open_Complaints, 0) > 0 THEN 1 ELSE 0 END
          + CASE WHEN COALESCE(doc.Missing_Docs, 0) >= 2 THEN 1 ELSE 0 END) AS Risk_Score
    FROM pay
    JOIN Customers cu ON cu.Customer_ID = pay.Customer_ID
    LEFT JOIN cmp ON cmp.Customer_ID = pay.Customer_ID
    LEFT JOIN doc ON doc.Customer_ID = pay.Customer_ID
)
SELECT *,
       CASE WHEN Risk_Score >= 4 THEN 'High'
            WHEN Risk_Score >= 2 THEN 'Medium'
            ELSE 'Low' END AS Risk_Level
FROM scored;
GO

-- E1  Top 20 riskiest customers
SELECT TOP 20 * FROM dbo.vw_Customer_Risk
ORDER BY Risk_Score DESC, Amount_Not_Collected DESC;

-- E2  Customers per risk level
SELECT Risk_Level, COUNT(*) AS Customers, ROUND(SUM(Amount_Not_Collected), 2) AS Amount_Not_Collected
FROM dbo.vw_Customer_Risk
GROUP BY Risk_Level
ORDER BY Customers DESC;
