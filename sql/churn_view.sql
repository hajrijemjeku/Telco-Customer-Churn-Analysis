
create view vw_churn_clean as
select 
    customerID,
    gender,
    case when SeniorCitizen = 1 then 'Yes' else 'No' end as SeniorCitizen,
    case when Partner = 1 then 'Yes' else 'No' end as Partner,
    case when Dependents = 1 then 'Yes' else 'No' end as Dependents,
    tenure,
    case 
        when tenure <= 12 then '0-1 Year'
        when tenure <= 24 then '1-2 Years'
        when tenure <= 48 then '2-4 Years'
        else '4+ Years'
    end as TenureGroup,
    case when PhoneService = 1 then 'Yes' else 'No' end as PhoneService,
    case 
        when MultipleLines = 1 then 'Yes' 
        when MultipleLines = 0 then 'No' 
        else 'No Phone Service' 
    end as MultipleLines,
    InternetService,
    case 
        when OnlineSecurity = 1 then 'Yes' 
        when OnlineSecurity = 0 then 'No' 
        else 'No Internet Service' 
    end as OnlineSecurity,
    case 
        when OnlineBackup = 1 then 'Yes' 
        when OnlineBackup = 0 then 'No' 
        else 'No Internet Service' 
    end as OnlineBackup,
    case 
        when DeviceProtection = 1 then 'Yes' 
        when DeviceProtection = 0 then 'No' 
        else 'No Internet Service' 
    end as DeviceProtection,
    case 
        when TechSupport = 1 then 'Yes' 
        when TechSupport = 0 then 'No' 
        else 'No Internet Service' 
    end as TechSupport,
    case 
        when StreamingTV = 1 then 'Yes' 
        when StreamingTV = 0 then 'No' 
        else 'No Internet Service' 
    end as StreamingTV,
    case 
        when StreamingMovies = 1 then 'Yes' 
        when StreamingMovies = 0 then 'No' 
        else 'No Internet Service' 
    end as StreamingMovies,
    Contract,
    case when PaperlessBilling = 1 then 'Yes' else 'No' end as PaperlessBilling,
    PaymentMethod,
    MonthlyCharges,
    case 
        when ltrim(rtrim(TotalCharges)) = '' or TotalCharges is null then 0 
        else cast(TotalCharges as float) 
    end as TotalCharges,
    case when Churn = 1 then 'Yes' else 'No' end as Churn,
    cast(Churn as int) as ChurnFlag
from telco_churn;


select * from vw_churn_clean;
