# Retail Loan Default & Credit Risk BI Analytics

![Dashboard Preview](dashboard_bank.png)

## Business Problem
Retail banks lose significant net interest income when high-risk borrowers default on monthly EMIs. This project analyzes **5,000 retail loans (₹3B disbursed)** to identify which borrower segments and loan products drive maximum principal loss and proposes concrete underwriting rules to curb bad-debt exposure.

## Tech Stack & Architecture
* **Database & Data Modeling:** MySQL (Staging table normalized into a **Star Schema**: `fact_loans`, `dim_borrower`, `dim_loan_product`, `dim_date`)
* **ETL Pipeline:** Python (`pandas`, `SQLAlchemy`, `PyMySQL`)
* **BI & Visualization:** Power BI Desktop & DAX (`CALCULATE`, `DIVIDE`, MoM variance, dynamic risk tiering)

## Key Insights & Recommendations
* **High-DTI Exposure (>40% Existing EMI-to-Income):** High-risk borrowers drive **22.28%** of total principal losses (**₹301M** out of ₹3B disbursed, with a **10.60%** overall portfolio default rate).
* **Product-Level Risk:** **Medical** and **Personal** loans exhibit the highest default rates across all loan categories.
* **Actionable Policy:** Enforce a **40% Debt-to-Income (DTI) cap** on unsecured loan approvals and require secondary income verification for high-DTI Medical and Personal loan applicants.
