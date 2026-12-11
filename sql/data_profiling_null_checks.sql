
-- data profiling: count nulls and blanks across all columns

select 
    count(*) as total_rows,
    sum(case when customerid is null or ltrim(rtrim(customerid)) = '' then 1 else 0 end) as null_customerid,
    sum(case when gender is null or ltrim(rtrim(gender)) = '' then 1 else 0 end) as null_gender,
    sum(case when seniorcitizen is null then 1 else 0 end) as null_seniorcitizen,
    sum(case when partner is null then 1 else 0 end) as null_partner,
    sum(case when dependents is null then 1 else 0 end) as null_dependents,
    sum(case when tenure is null then 1 else 0 end) as null_tenure,
    sum(case when phoneservice is null then 1 else 0 end) as null_phoneservice,
    sum(case when multiplelines is null then 1 else 0 end) as null_multiplelines,
    sum(case when internetservice is null or ltrim(rtrim(internetservice)) = '' then 1 else 0 end) as null_internetservice,
    sum(case when onlinesecurity is null then 1 else 0 end) as null_onlinesecurity,
    sum(case when onlinebackup is null then 1 else 0 end) as null_onlinebackup,
    sum(case when deviceprotection is null then 1 else 0 end) as null_deviceprotection,
    sum(case when techsupport is null then 1 else 0 end) as null_techsupport,
    sum(case when streamingtv is null then 1 else 0 end) as null_streamingtv,
    sum(case when streamingmovies is null then 1 else 0 end) as null_streamingmovies,
    sum(case when contract is null or ltrim(rtrim(contract)) = '' then 1 else 0 end) as null_contract,
    sum(case when paperlessbilling is null then 1 else 0 end) as null_paperlessbilling,
    sum(case when paymentmethod is null or ltrim(rtrim(paymentmethod)) = '' then 1 else 0 end) as null_paymentmethod,
    sum(case when monthlycharges is null then 1 else 0 end) as null_monthlycharges,
    sum(case when totalcharges is null or ltrim(rtrim(totalcharges)) = '' then 1 else 0 end) as null_totalcharges,
    sum(case when churn is null then 1 else 0 end) as null_churn
from telco_churn;


-- investigate root causes for every column with nulls

-- 1. multiplelines column check nulls (682 rows)
select top 10 *
from telco_churn
where multiplelines is null;

select phoneservice, multiplelines, count(*) as row_count
from telco_churn
where multiplelines is null
group by phoneservice, multiplelines;

-- 2. onlinesecurity column check nulls (1,526 rows)
select top 10 * 
from telco_churn
where onlinesecurity is null;

select internetservice, onlinesecurity, count(*) as row_count
from telco_churn
where onlinesecurity is null
group by internetservice, onlinesecurity;

-- 3. onlinebackup column check nulls (1,526 rows)
select top 10 * 
from telco_churn
where onlinebackup is null;

select internetservice, onlinebackup, count(*) as row_count
from telco_churn
where onlinebackup is null
group by internetservice, onlinebackup;

-- 4. deviceprotection column check nulls (1,526 rows)
select top 10 * 
from telco_churn
where deviceprotection is null;

select internetservice, deviceprotection, count(*) as row_count
from telco_churn
where deviceprotection is null
group by internetservice, deviceprotection;

-- 5. techsupport column check nulls (1,526 rows)
select top 10 * 
from telco_churn
where techsupport is null;

select internetservice, techsupport, count(*) as row_count
from telco_churn
where techsupport is null
group by internetservice, techsupport;

-- 6. streamingtv column check nulls (1,526 rows)
select top 10 * 
from telco_churn
where streamingtv is null;

select internetservice, streamingtv, count(*) as row_count
from telco_churn
where streamingtv is null
group by internetservice, streamingtv;

-- 7. streamingmovies column check nulls (1,526 rows)
select top 10 * 
from telco_churn
where streamingmovies is null;

select internetservice, streamingmovies, count(*) as row_count
from telco_churn
where streamingmovies is null
group by internetservice, streamingmovies;

-- 8. totalcharges column check nulls (11 rows)
select tenure, totalcharges, churn, count(*) as row_count 
from telco_churn
where totalcharges is null or ltrim(rtrim(totalcharges)) = ''
group by tenure, totalcharges, churn;
