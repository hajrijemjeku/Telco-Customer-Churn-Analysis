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

The report connects to `vw_churn_clean` (Import mode) and has 5 pages:

| Page | Purpose |
| :--- | :--- |
| **1. Overview** | How big is the churn problem? KPIs, active vs lost customers, churn by contract |
| **2. Services** | Do internet type and add-on services relate to churn? |
| **3. Billing & Payment** | Do payment method, paperless billing and charges relate to churn? |
| **4. Customers** | When do customers leave, and which customer types leave more? |
| **5. Findings & Recommendations** | Summary of insights and suggested actions |

### Key DAX Measures & Columns

| Name | Type | Definition |
| :--- | :--- | :--- |
| `Total Customers` | Measure | Distinct count of `customerID` |
| `Total Lost Customers` | Measure | Customers with `ChurnFlag = 1` |
| `Total Active Customers` | Measure | Customers with `ChurnFlag = 0` |
| `Churn Rate` | Measure | `Total Lost Customers ÷ Total Customers` |
| `Total Revenue Per Month` | Measure | Sum of `MonthlyCharges` |
| `Lost Revenue Per Month` | Measure | Sum of `MonthlyCharges` for churned customers |
| `Lost Revenue %` | Measure | `Lost Revenue Per Month ÷ Total Revenue Per Month` |
| `Share of All Churn` | Measure | A segment's lost customers ÷ all lost customers |
| `Avg Monthly Charge` | Measure | Average of `MonthlyCharges` |
| `AddOnCount` | Calculated column | Number of add-ons (0 to 6) a customer has: Online Security, Online Backup, Device Protection, Tech Support, Streaming TV, Streaming Movies |

> **Method note:** segments are always compared using **rates** (`Churn Rate`, `Lost Revenue %`), never raw counts. Raw counts mislead because segments differ in size.

---

### 📄 Page 1: Overview, Key Findings

**1. Overall impact.**
**26.54%** of customers churned (about 1 in 4 of the 7,043 customers), and they represented **30.5%** of monthly recurring revenue. Because the share of revenue lost is higher than the share of customers lost, the customers who left were paying **more than average** each month. The Services page shows why (see Services finding 2).

**2. Contract type is the strongest driver.**
Churn rate by contract type:

| Contract | Churn Rate |
| :--- | :---: |
| Month-to-month | **42.7%** |
| One year | 11.3% |
| Two year | 2.8% |

Month-to-month customers also make up **88.5% of all customers who churned**, so customers with no long-term commitment carry almost all of the churn risk.

**3. The first year is the danger zone.**
Customers in their first year of tenure (0-1 year) churn at **47.4%**, and **56.2%** of that group's monthly revenue was lost. Inside this group, the contract type makes a large difference: **51.3%** of month-to-month customers churned versus **10.5%** of one-year contracts.

**4. Senior citizens churn more.**
In every tenure group, senior citizens have a higher churn rate and a higher share of lost revenue than non-seniors. Among seniors in their first year, all churn came from month-to-month contracts (**68.2%** churn rate), and the same pattern appears in the second year (**53.5%**). *These segments are small, so the percentages should be read with caution.*

**5. Customers without dependents churn more.**
In every tenure group, customers without dependents have a higher churn rate and a higher share of lost revenue than customers with dependents. Having dependents is associated with staying.

**6. Long-tenure customers are stable.**
Customers with 2 or more years of tenure show low churn, with no standout segments.

---

### 📄 Page 2: Services, Key Findings

The page is organized in two layers, following how the data is structured:

* **Core services:** what a customer signs up for (`InternetService`, `PhoneService`, `MultipleLines`).
* **Internet add-ons:** extras that only exist on top of an internet connection (`OnlineSecurity`, `OnlineBackup`, `DeviceProtection`, `TechSupport`, `StreamingTV`, `StreamingMovies`).

> **Fair comparison rule:** the 1,526 customers with no internet cannot buy add-ons, so add-on charts compare only the **5,517 customers who have internet** (DSL or Fiber optic).

#### Layer 1: Core services

**1. Fiber optic customers churn the most, and they are also the most expensive.**

| Internet type | Churn Rate | Avg Monthly Charge |
| :--- | :---: | :---: |
| **Fiber optic** | **42%** | **$92** |
| DSL | 19% | $58 |
| No internet (phone only) | 7.4% | $21 |

Losing a Fiber customer costs about $92 per month, compared with about $58 for a DSL customer. This is consistent with the Overview finding that churned customers paid more than average: the high-priced, high-churn Fiber segment likely explains why lost revenue (30.5%) is larger than lost customers (26.54%). Phone-only customers are the most stable group but also the lowest value.

**2. Phone service and multiple lines show little relationship with churn.**

| Column | Yes | No | No Phone Service |
| :--- | :---: | :---: | :---: |
| `PhoneService` | 26.7% | 24.9% | n/a |
| `MultipleLines` | 28.6% | about 25% | about 25% |

The gaps are small, so having phone service, or more than one line, does not appear to be a strong churn signal.

#### Layer 2: Internet add-ons

**3. Protection and support add-ons are associated with much lower churn.**

| Add-on | Churn with add-on (Yes) | Churn without (No) |
| :--- | :---: | :---: |
| Online Security | 14.6% | 41.7% |
| Online Backup | 21.5% | 40.0% |
| Device Protection | 22.5% | 39.1% |
| Tech Support | 15.2% | 41.6% |

Customers without these add-ons churn at roughly two to three times the rate of customers who have them. Online Security and Tech Support show the largest gap.

**4. Streaming add-ons make little difference.**

| Add-on | Churn with add-on (Yes) | Churn without (No) |
| :--- | :---: | :---: |
| Streaming TV | 30.0% | 33.5% |
| Streaming Movies | 30.0% | 33.7% |

Entertainment extras are associated with only a small drop in churn (3 to 4 points), compared with 17 to 27 points for protection and support add-ons.

**5. The more add-ons a customer has, the less likely they are to leave.**
Churn rate by number of add-ons (internet customers only):

| Add-ons | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Churn Rate** | 52.2% | 45.8% | 36.0% | 27.4% | 22.3% | 12.4% | 5.3% |

Churn falls at every step, from more than half of customers with no add-ons to about 5% of customers with all six. *The groups with 5 and 6 add-ons are smaller, so read those two percentages with caution.*

> **Caution:** these are associations, not proven causes. Customers who buy more add-ons may also be on longer contracts or have been customers for longer. The relationship should be tested in combination with contract type before drawing a firm conclusion.

---

### 📄 Page 3: Billing & Payment *(coming next)*
### 📄 Page 4: Customers *(coming next)*
### 📄 Page 5: Findings & Recommendations *(coming next)*

---

## ⚠️ Limitations
* **Correlation, not causation:** the data shows who leaves, not why.
* **No time dimension:** no dates, so trends over calendar time cannot be analyzed.
* **Revenue, not profit:** there is no cost data per customer.
* **Descriptive analysis only:** no predictive modeling is included.
* **Sample dataset:** the Kaggle Telco Customer Churn dataset is a public dataset, not real company data.

## ✅ Project Progress
* [x] Import raw dataset into SQL Server and audit missing values
* [x] Build clean SQL view (`vw_churn_clean`)
* [x] Create core DAX measures
* [x] Build Overview page and document its findings
* [x] Build Services page and document its findings
* [ ] Build and document Billing & Payment page
* [ ] Build and document Customers page
* [ ] Write final findings and retention recommendations
* [ ] Add dashboard screenshots