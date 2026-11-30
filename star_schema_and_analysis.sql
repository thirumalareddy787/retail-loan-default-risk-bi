create database bank_loans;
use bank_loans;
DESCRIBE raw_loans;
USE bank_loan_db;

-- Reset tables if running again
DROP TABLE IF EXISTS fact_loans;
DROP TABLE IF EXISTS dim_borrower;
DROP TABLE IF EXISTS dim_loan_product;
DROP TABLE IF EXISTS dim_date;

-- 1. Create & populate dim_borrower (Deduplicated borrower profiles + Risk Tier)
CREATE TABLE dim_borrower (
    borrower_id VARCHAR(20) PRIMARY KEY,
    borrower_name VARCHAR(100),
    age INT,
    city VARCHAR(50),
    employment_type VARCHAR(50),
    monthly_income DECIMAL(12, 2),
    existing_emi DECIMAL(12, 2),
    emi_to_income_pct DECIMAL(5, 2),
    risk_tier VARCHAR(25)
);

INSERT INTO dim_borrower (
    borrower_id, borrower_name, age, city, employment_type,
    monthly_income, existing_emi, emi_to_income_pct, risk_tier
)
SELECT DISTINCT
    BorrowerID,
    BorrowerName,
    Age,
    City,
    EmploymentType,
    MonthlyIncome,
    ExistingEMI,
    ROUND((ExistingEMI / MonthlyIncome) * 100, 2),
    CASE 
        WHEN (ExistingEMI / MonthlyIncome) > 0.40 THEN 'High Risk (>40%)'
        WHEN (ExistingEMI / MonthlyIncome) BETWEEN 0.20 AND 0.40 THEN 'Medium Risk (20-40%)'
        ELSE 'Low Risk (<20%)'
    END
FROM raw_loans;

-- 2. Create & populate dim_loan_product (Unique Purpose + Tenure combinations)
CREATE TABLE dim_loan_product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_purpose VARCHAR(50),
    loan_term_months INT
);

INSERT INTO dim_loan_product (loan_purpose, loan_term_months)
SELECT DISTINCT
    LoanPurpose,
    LoanTerm
FROM raw_loans
ORDER BY LoanPurpose, LoanTerm;

-- 3. Create & populate dim_date (Calendar dimension for time intelligence)
CREATE TABLE dim_date (
    date_id DATE PRIMARY KEY,
    year INT,
    quarter VARCHAR(10),
    month_num INT,
    month_name VARCHAR(20)
);

INSERT INTO dim_date (date_id, year, quarter, month_num, month_name)
SELECT DISTINCT
    STR_TO_DATE(IssueDate, '%Y-%m-%d'),
    YEAR(STR_TO_DATE(IssueDate, '%Y-%m-%d')),
    CONCAT('Q', QUARTER(STR_TO_DATE(IssueDate, '%Y-%m-%d'))),
    MONTH(STR_TO_DATE(IssueDate, '%Y-%m-%d')),
    MONTHNAME(STR_TO_DATE(IssueDate, '%Y-%m-%d'))
FROM raw_loans
ORDER BY 1;

-- 4. Create & populate fact_loans (Central metrics table linked via Foreign Keys)
CREATE TABLE fact_loans (
    loan_id VARCHAR(20) PRIMARY KEY,
    borrower_id VARCHAR(20),
    product_id INT,
    date_id DATE,
    loan_amount DECIMAL(12, 2),
    interest_rate DECIMAL(5, 2),
    is_default TINYINT,
    FOREIGN KEY (borrower_id) REFERENCES dim_borrower(borrower_id),
    FOREIGN KEY (product_id) REFERENCES dim_loan_product(product_id),
    FOREIGN KEY (date_id) REFERENCES dim_date(date_id)
);

INSERT INTO fact_loans (
    loan_id, borrower_id, product_id, date_id, loan_amount, interest_rate, is_default
)
SELECT
    r.LoanID,
    r.BorrowerID,
    p.product_id,
    STR_TO_DATE(r.IssueDate, '%Y-%m-%d'),
    r.LoanAmount,
    r.InterestRate,
    r.`Default`
FROM raw_loans r
JOIN dim_loan_product p
  ON r.LoanPurpose = p.loan_purpose
 AND r.LoanTerm = p.loan_term_months;
SELECT 'dim_borrower' AS table_name, COUNT(*) AS rows_loaded FROM dim_borrower
UNION ALL
SELECT 'dim_loan_product', COUNT(*) FROM dim_loan_product
UNION ALL
SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL
SELECT 'fact_loans', COUNT(*) FROM fact_loans;
