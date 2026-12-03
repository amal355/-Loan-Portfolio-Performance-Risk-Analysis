-- ============================================================================
-- SQL Server (T-SQL) Questions & Solutions (Fixed & Ready for Submission)
-- Based on Sessions S2, S3, S4 & Dataset: Data Cleaing.xlsx
-- ============================================================================

USE LoansDB;
GO

-- ----------------------------------------------------------------------------
-- SESSION 2 (S2): SQL QUERYING BASICS (SELECT, WHERE, ORDER BY, TOP, CALCULATIONS)
-- ----------------------------------------------------------------------------

-- Q1 (SELECT & TOP): Retrieve the first 10 customers with their ID, Name, Age, and Age Group.
SELECT TOP 10 
    [Customer ID], 
    [Customer Name], 
    Age, 
    [Age Group]
FROM CustomerDetails;

-- Q2 (WHERE + AND): Retrieve approved loans with a Loan Amount greater than 100,000.
SELECT 
    [Transaction ID], 
    [Customer ID], 
    [Product Name], 
    [Loan Amount]
FROM LoanDetails
WHERE [Approval Status] = 'Yes' 
  AND [Loan Amount] > 100000;

-- Q3 (WHERE + IN & BETWEEN & LIKE):
-- 3a) Loans in branches Marciaville, North Phillip, or West Sarah
SELECT [Transaction ID], [Branch Name], [Product Name], [Loan Amount]
FROM LoanDetails
WHERE [Branch Name] IN ('Marciaville', 'North Phillip', 'West Sarah');

-- 3b) Customers aged between 25 and 45 inclusive
SELECT [Customer ID], [Customer Name], Age
FROM CustomerDetails
WHERE Age BETWEEN 25 AND 45;

-- 3c) Customers whose name starts with 'A'
SELECT [Customer ID], [Customer Name]
FROM CustomerDetails
WHERE [Customer Name] LIKE 'A%';

-- Q4 (ORDER BY & Calculations): List approved loans ordered from highest to lowest Loan Amount,
-- including an approximate monthly principal calculation.
SELECT 
    [Transaction ID],
    [Product Name],
    [Loan Amount],
    [Tenure (Months)],
    CAST([Loan Amount] * 1.0 / NULLIF([Tenure (Months)], 0) AS DECIMAL(12, 2)) AS approx_monthly_principal
FROM LoanDetails
WHERE [Approval Status] = 'Yes'
ORDER BY [Loan Amount] DESC;


-- ----------------------------------------------------------------------------
-- SESSION 3 (S3): INTERMEDIATE SQL (AGGREGATIONS, JOINS, SUBQUERIES, CASE)
-- ----------------------------------------------------------------------------

-- Q5 (Aggregations + GROUP BY + HAVING): Show total loan count, total loan amount,
-- and average loan amount per Product Name for approved loans where total amount > 1,000,000.
SELECT 
    [Product Name],
    COUNT([Transaction ID]) AS total_loans,
    SUM([Loan Amount]) AS total_loan_amount,
    AVG([Loan Amount]) AS avg_loan_amount
FROM LoanDetails
WHERE [Approval Status] = 'Yes'
GROUP BY [Product Name]
HAVING SUM([Loan Amount]) > 1000000
ORDER BY total_loan_amount DESC;

-- Q6 (INNER JOIN / Multiple Joins): Combine LoanDetails, CustomerDetails, and Officers
-- to display Transaction ID, Customer Name, Product Name, Loan Amount, and Sales Officer.
SELECT 
    L.[Transaction ID],
    C.[Customer Name],
    L.[Product Name],
    L.[Loan Amount],
    O.[Sales Officer]
FROM LoanDetails L
INNER JOIN CustomerDetails C ON L.[Customer ID] = C.[Customer ID]
INNER JOIN Officers O ON L.[Officer ID] = O.[Officer ID];

-- Q7 (LEFT JOIN Anti-Join): Find customers who have NO loan records in LoanDetails.
SELECT 
    C.[Customer ID],
    C.[Customer Name]
FROM CustomerDetails C
LEFT JOIN LoanDetails L ON C.[Customer ID] = L.[Customer ID]
WHERE L.[Transaction ID] IS NULL;

-- Q8 (Subquery in WHERE): Retrieve approved loans whose Loan Amount is greater than
-- the overall average Loan Amount of approved loans.
SELECT 
    [Transaction ID],
    [Customer ID],
    [Loan Amount]
FROM LoanDetails
WHERE [Approval Status] = 'Yes'
  AND [Loan Amount] > (
      SELECT AVG([Loan Amount])
      FROM LoanDetails
      WHERE [Approval Status] = 'Yes'
  );

-- Q9 (CASE Statement): Classify approved loans into High, Medium, and Small categories.
SELECT 
    [Transaction ID],
    [Customer ID],
    [Loan Amount],
    CASE 
        WHEN [Loan Amount] >= 300000 THEN 'High'
        WHEN [Loan Amount] BETWEEN 100000 AND 299999 THEN 'Medium'
        ELSE 'Small'
    END AS loan_level
FROM LoanDetails
WHERE [Approval Status] = 'Yes';


-- ----------------------------------------------------------------------------
-- SESSION 4 (S4): DATA PREPARATION & CLEANING (CONSTRAINTS, NULLS, DUPLICATES, OUTLIERS)
-- ----------------------------------------------------------------------------

-- Q10 (Constraints): Create a validated table with PRIMARY KEY, FOREIGN KEY, NOT NULL, CHECK, and DEFAULT.
-- Note: Adjust [Branch ID] length/type to match Branch.[Branch ID] in your database if needed.
DECLARE @branch_id_type NVARCHAR(128) = 'VARCHAR(20)';
DECLARE @sql NVARCHAR(MAX);

SELECT @branch_id_type =
    CASE
        WHEN DATA_TYPE IN ('varchar', 'char', 'varbinary', 'binary') THEN
            UPPER(DATA_TYPE) + '(' + CASE WHEN CHARACTER_MAXIMUM_LENGTH = -1 THEN 'MAX' ELSE CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR(10)) END + ')'
        WHEN DATA_TYPE IN ('nvarchar', 'nchar') THEN
            UPPER(DATA_TYPE) + '(' + CASE WHEN CHARACTER_MAXIMUM_LENGTH = -1 THEN 'MAX' ELSE CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR(10)) END + ')'
        WHEN DATA_TYPE IN ('decimal', 'numeric') THEN
            UPPER(DATA_TYPE) + '(' + CAST(NUMERIC_PRECISION AS VARCHAR(10)) + ',' + CAST(NUMERIC_SCALE AS VARCHAR(10)) + ')'
        ELSE UPPER(DATA_TYPE)
    END
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Branch' AND COLUMN_NAME = 'Branch ID';

IF OBJECT_ID('Clean_LoanDetails', 'U') IS NULL
BEGIN
    SET @sql = N'
    CREATE TABLE Clean_LoanDetails (
        [Transaction ID] VARCHAR(20) PRIMARY KEY,
        [Customer ID] VARCHAR(20) NOT NULL,
        [Branch ID] ' + @branch_id_type + N' FOREIGN KEY REFERENCES Branch([Branch ID]),
        [Requested Amount] DECIMAL(12, 2) CHECK ([Requested Amount] > 0),
        [Approval Status] VARCHAR(10) DEFAULT ''Pending''
    );';
    EXEC sp_executesql @sql;
END;
GO

-- Q11 (Handling NULLs / Missing Values): Replace missing/empty Transaction ID in CustomerComplaints
-- with 'No Transaction Linked'.
SELECT 
    [Complaint ID],
    [Customer ID],
    COALESCE(NULLIF([Transaction ID], ''), 'No Transaction Linked') AS transaction_status,
    [Resolution Status]
FROM CustomerComplaints;

-- Q12 (Duplicates - Find & Delete keeping one copy):
-- 12a) Find duplicate customer visits on the same date
SELECT 
    [Customer ID], 
    [Visit Date], 
    COUNT(*) AS occurrences
FROM Visits
GROUP BY [Customer ID], [Visit Date]
HAVING COUNT(*) > 1;

-- 12b) Delete duplicate rows while keeping the first occurrence using ROW_NUMBER()
WITH CTE_Duplicates AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY [Customer ID], [Visit Date]
               ORDER BY [Visit ID]
           ) AS rn
    FROM Visits
)
DELETE FROM CTE_Duplicates
WHERE rn > 1;

-- Q13 (Outliers): Detect potential outliers in Customer Age (< 18 or > 90)
-- and Installment Amount (<= 0 or > 50000).
SELECT [Customer ID], [Customer Name], Age
FROM CustomerDetails
WHERE Age < 18 OR Age > 90;

SELECT [Installment ID], [Transaction ID], [Installment Amount]
FROM CollectionStatus
WHERE [Installment Amount] <= 0 OR [Installment Amount] > 50000;
