# Telco Customer Churn Analysis (SQL Server & Power BI)

## 📌 Project Overview
Customer retention is critical for subscription-based businesses. This project analyzes customer behavior, service usage, and billing patterns for a telecommunications company (7,043 customers) to uncover the primary drivers of customer churn and quantify monthly recurring revenue loss.

## 🎯 Business Questions to Answer
1. **Overall Impact:** What is the overall customer churn rate, and how much Monthly Recurring Revenue (MRR) is lost from canceled accounts?
2. **Contract Vulnerability:** How does the churn rate differ across Month-to-Month, One-Year, and Two-Year contracts?
3. **Customer Lifecycle (Tenure):** At what stage in a customer's tenure are they most likely to cancel?
4. **Product & Add-On Drivers:** Which internet service type has the highest churn, and do add-ons (Tech Support, Online Security, Backup, etc.) improve retention?
5. **Billing & Payment Friction:** Do certain payment methods or paperless billing correlate with higher churn rates?
6. **Customer Demographics:** How does churn vary among Senior Citizens, partners, and dependents?

## 🛠️ Tools & Tech Stack
* **Database, Data Profiling & Cleaning:** Microsoft SQL Server (SSMS)
* **Data Modeling & Visualization:** Microsoft Power BI (DAX)
* **Version Control:** Git & GitHub

---

## 🔍 Phase 1: Data Profiling & Root-Cause Investigation (SQL Server)
Before building visuals, I audited all 21 columns across **7,043 rows** in the raw `telco_churn` table to identify missing or blank values and understand why they existed rather than blindly deleting records.

### Null Audit Findings & Verification

| Column(s) | Null Count | Root Cause Verified via SQL | Action Taken in View |
| :--- | :---: | :--- | :--- |
| `multiplelines` | **682** | 100% of these customers have `phoneservice = 0` (no phone plan). | Labeled as `'No Phone Service'` |
| `onlinesecurity`, `onlinebackup`, `deviceprotection`, `techsupport`, `streamingtv`, `streamingmovies` | **1,526** *(each)* | 100% of these customers have `internetservice = 'No'` (no internet plan). | Labeled as `'No Internet Service'` |
| `totalcharges` | **11** | All 11 records have `tenure = 0` and `churn = 0` (brand-new signups not yet billed). | Replaced `NULL` with `0` and cast to `FLOAT` |
| All remaining 13 columns | **0** | No missing or blank values found. | Kept as-is / standardized flags |

### Data Transformation (`vw_churn_clean` View)
To keep the raw `telco_churn` table untouched while feeding clean, business-ready data into Power BI, I created a SQL view (`vw_churn_clean`) that:
* Converts binary `bit` flags (`1`/`0`) and `NULL` service states into clear text labels (`'Yes'`, `'No'`, `'No Phone Service'`, `'No Internet Service'`) so Power BI charts do not display `(Blank)` categories.
* Safely converts `totalcharges` from text (`nvarchar`) into a numeric `float` with `0` for unbilled new customers.
* Engineers a `tenuregroup` column (`0-1 Year`, `1-2 Years`, `2-4 Years`, `4+ Years`) and an integer `churnflag` (`1`/`0`) to simplify lifecycle analysis and aggregations.

---

## 📊 Phase 2: Power BI Dashboard & Business Insights *(In Progress)*
*Next steps: Connect Power BI to `vw_churn_clean`, build DAX measures, and visualize answers to all 6 business questions.*

* [x] Import raw dataset into SQL Server and audit missing values
* [x] Build clean SQL view (`vw_churn_clean`)
* [ ] Create DAX measures and interactive Power BI dashboard
* [ ] Document final findings and retention recommendations
