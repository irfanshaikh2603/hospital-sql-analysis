
/*
===========================================================
PROJECT TITLE: Hospital Admission & Healthcare Revenue Analysis
===========================================================

Objective:
To analyze hospital admission data and generate actionable 
business insights related to revenue performance, patient behavior,
doctor efficiency, and readmission patterns using SQL.

Dataset: Healthcare Admission Dataset  
Source: Kaggle  

The dataset contains hospital transactional data,
including patients, doctors, hospitals, insurance providers,
and admission records.

Dataset Includes:
- Patient
- Doctor
- Hospital
- Insurance
- Admission

Key Focus Areas:
- Core Business KPIs
- Hospital Revenue Performance
- Doctor Workload & Contribution
- Patient Demographics Analysis
- Insurance Utilization
- Readmission Rate Analysis
- Time-Based Revenue Trends

Tools Used:
- SQL Server
- SQL

===========================================================
*/



/*
===========================================================
WORKFLOW
===========================================================

1. Data Understanding
   - Reviewed structure of all tables.
   - Identified primary and foreign key relationships.
   - Understood business context of admissions and billing.

2. Data Cleaning & Preparation
   - Handled missing or inconsistent values.
   - Standardized categorical fields.
   - Ensured referential integrity across tables.

3. Data Modeling
   - Designed relational schema.
   - Established relationships between:
        Admission ? Patient
        Admission ? Doctor
        Admission ? Hospital
        Admission ? Insurance
   - Created a consolidated reporting view for analysis.

4. Level 1 Analysis – Core KPIs
   - Total Admissions
   - Total Revenue
   - Average Length of Stay
   - Average Billing per Admission

5. Level 2 Analysis – Segmented Metrics
   - Revenue & Admissions by Hospital
   - Doctor Performance Analysis
   - Patient Demographics Analysis
   - Insurance Utilization Analysis

6. Level 3 Analysis – Advanced Insights
   - Readmission Rate (%)
   - Monthly Revenue Trends
   - Peak Revenue Identification
   - Top Performing Doctors (Window Functions)

7. Insight Generation
   - Interpreted results to derive business recommendations.
   - Highlighted operational and revenue improvement areas.

===========================================================
*/
-- use [Hospitals database]
/*
===========================================================
DATA CLEAINING
===========================================================

*/

/*=== DUPLICATE DETECTION === */
with dup_check as 
(
select *,
ROW_NUMBER() over
(
partition by Name,Age,Gender,Blood_Type,Medical_Condition,Date_of_Admission,Doctor,Hospital,
Insurance_Provider,Billing_Amount,Room_Number,Admission_Type,Discharge_date,Medication,Test_Results
order by Date_of_Admission
)  as rn
from hospital_clean

)
select * from dup_check
where rn>1

/*
Used ROW_NUBMER() to detect full row duplicates and also
Retained first occurance of each record */

/*=== DUPLICATE DELETION === */

with dup_del as 
(
select * ,
ROW_NUMBER() over
(
partition by Name,Age,Gender,Blood_Type,Medical_Condition,Date_of_Admission,Doctor,Hospital,
Insurance_Provider,Billing_Amount,Room_Number,Admission_Type,Discharge_date,Medication,Test_Results
order by Date_of_Admission
) as rn
from hospital_clean
) 
delete from dup_del
where rn>1

/*
Duplicate records were successfully eliminated, ensuring each admission record is unique
and analysis-ready.
*/

select * from hospital_clean

/*=== NULL CHECK AND HANDLING === */


select count(*) as total_rows,
sum(case when Name is null then 1 else 0 end ) as null_names,
sum(case when Age is null then 1 else 0 end) as null_Age,
sum(case when Gender is null then 1 else 0 end) as null_Gender,
sum(case when Blood_Type is null then 1 else 0 end) as null_Bloodtype,
sum(case when Medical_Condition is null then 1 else 0 end) as null_Medical_Condition,
sum(case when Date_of_Admission is null then 1 else 0 end) as null_Date_of_Admission,
sum(case when Doctor is null then 1 else 0 end) as null_Doctor,
sum(case when Hospital is null then 1 else 0 end) as null_Hospital,
sum(case when Insurance_Provider is null then 1 else 0 end) as null_Insurance_Provider,
sum(case when Billing_Amount is null then 1 else 0 end) as null_Billing_amount,
sum(case when Room_Number is null then 1 else 0 end) as null_Room_Number,
sum(case when Admission_Type is null then 1 else 0 end) as null_Admission_type,
sum(case when Discharge_Date is null then 1 else 0 end) as null_Discharge_Date,
sum(case when Medication is null then 1 else 0 end) as null_Medication,
sum(case when Test_Results is null then 1 else 0 end) as null_Test_Results
from hospital_clean

/*
 No NULL values were found in the dataset.
The dataset is complete and does not require additional
NULL handling or imputation.
*/

/*=== NEGATIVE OR WEIRD VALUES CHECK === */

select Name,Billing_Amount
from hospital_clean
where Billing_Amount<0

/*
Identified 106 records with negative billing values.
Since negative hospital billing is not logically valid in this dataset context, 
these records were excluded from financial analysis.
*/

delete from 
hospital_clean
where Billing_Amount<0



/*
===========================================================
DATA MODELING
===========================================================

*/
/*=== DIMENSION/TRANSACTION TABLES === */


/*=== PATIENT TABLE === */

create table patient
(
patient_id int  identity(1,1) primary key,
Name varchar(50),
Age smallint,
Gender varchar(10),
BloodType  varchar(5),

)


/*=== DOCTOR TABLE === */

create table doctor
(
doctor_id int identity(1,1) primary key,
D_Name varchar(50)
)


/*=== HOSPITAL TABLE === */

create table hospital
(
hospital_id int identity(1,1) primary key,
H_Name varchar(60)
)

/*=== INSURANCE TABLE === */
create table insurance
(
insurance_id int identity(1,1) primary key,
Provider varchar(100)
)


/*=== FACT TABLE === */

/*=== ADMISSION TABLE === */

create table admission 
(
admission_id int identity(1,1) primary key,
patient_id int ,
doctor_id int,
hospital_id int,
insurance_id int,

Medical_Condition varchar(50),
Admission_Date date,
Billing_Amount decimal(10,2),
Room_No int ,
Admission_Type varchar(50),
Discharge_Date date,
Medication varchar(60),
Test_Results varchar(50),

foreign key (patient_id) references patient(patient_id),
foreign key (doctor_id) references doctor(doctor_id),
foreign key (hospital_id) references hospital(hospital_id),
foreign key (insurance_id) references insurance(insurance_id)


)


/*=== INSERTING  VALUES INTO RESPECTIVE TABLES === */

/*=== DOCTOR TABLE === */
insert into doctor ( D_Name)
select distinct Doctor 
from hospital_clean

/*=== PATIENT TABLE === */

insert into patient(Name,Age,Gender,BloodType)
select distinct 
Name,
Age,
Gender,
Blood_Type
from hospital_clean

/*=== HOSPITAL TABLE === */

insert into hospital (H_Name)
select distinct Hospital
from hospital_clean

/*=== INSURANCE TABLE === */

insert into insurance 
select distinct Insurance_Provider
from hospital_clean

/*=== ADMISSION TABLE === */

insert into admission 
(
patient_id,doctor_id,hospital_id,insurance_id,
Medical_Condition,Admission_Date,Billing_Amount,Room_No,Admission_Type,
Discharge_Date,Medication,Test_Results
)
select 
p.patient_id,
d.doctor_id,
h.hospital_id,
i.insurance_id,
hc.Medical_Condition,
hc.Date_of_admission,
hc.Billing_Amount,
hc.Room_Number,
hc.Admission_Type,
hc.Discharge_Date,
hc.Medication,
hc.Test_Results
from hospital_clean hc 
join patient p 
on p.Name=hc.Name
and p.Age=hc.Age
and p.Gender=hc.Gender

join doctor d 
on d.D_Name=hc.Doctor

join hospital h 
on h.H_Name=hc.Hospital

join insurance i
on i.Provider=hc.Insurance_Provider


alter table admission 
add Admission_Year varchar(5)

alter table admission 
add Admission_Month varchar(20)

update admission
set Admission_Year=DATENAME(YEAR,Admission_Date)

update admission
set Admission_Month=DATENAME(MONTH,Admission_Date)

/*
===========================================================
FOREIGN KEY CONSISTENCY CHECK
===========================================================
*/

/*=== ADMISSION WITHOUT PATIENTS === */

select  a.patient_id 
from admission a 
left join patient p
on a.patient_id=p.patient_id
where p.patient_id is null

/* All Admissions have valid Patients */


/*=== ADDMISSION WITHOUT DOCTORS === */

select a.doctor_id 
from admission a 
left join doctor d
on a.doctor_id=d.doctor_id
where d.doctor_id is null

/* All Admissions have valid Doctors */

/*=== ADDMISSION WITHOUT HOSPITAL === */

select a.hospital_id 
from admission a 
left join hospital h 
on a.hospital_id=h.hospital_id
where h.hospital_id is null

/* All Admissions have valid Hospitals */

/*=== ADDMISSION WITHOUT INSURANCE === */

select a.insurance_id 
from admission a 
left join insurance i 
on a.insurance_id=i.insurance_id
where i.insurance_id is null

/* All Admissions have valid Insurance */

/*Foreign key consistency validated:no orphan records found across transactional tables
ensuring reliable relational analysis. */

/*
===========================================================
EXPLORATORY DATA ANALYSIS
===========================================================
*/


/*
Master analytical view was created at the admission level by joining fact and 
dimension tables to enable efficient multi-dimensional analysis while 
preserving data granularity. */


create view master_view as  

select 
a.admission_id ,
a.Admission_Date,
a.Discharge_Date,
a.Billing_Amount,
a.Medical_Condition,
a.Test_Results,

p.Name,
p.Age,
p.Gender,
p.BloodType,

d.D_Name,
h.H_Name,
i.Provider

from admission a
join patient p 
on a.patient_id=p.patient_id

join doctor d
on a.doctor_id=d.doctor_id

join insurance i
on a.insurance_id=i.insurance_id

join hospital h
on a.hospital_id=h.hospital_id


/*
===========================================================
KPI's
===========================================================
*/



/*=== TOTAL ADDMISSIONS  === */

select count(*) as Total_Admissions
from admission
/*   High admission volume reflects strong patient inflow
   and service demand across facilities.*/


/*=== TOTAL REVENUE  === */

select 
format(sum(Billing_Amount)/1000000000,'N2')+' B' as Total_Revenue
from admission

/*   The hospital network generated significant overall revenue,
   indicating strong operational activity across all hospitals.*/

/*=== TOTAL REVENUE BY ADMISSION TYPE === */
select 
Admission_Type,
format(sum(Billing_Amount)/1000000000,'N2')+' B' as Total_Revenue
from admission
group by Admission_Type





/*=== AVERAGE STAY OF PATIENT AT HOSPITAL  === */

select 
avg(datediff(day,Admission_Date,Discharge_Date)) as Avg_Stay
from admission

/* The average stay duration suggests efficient patient management,
   with most cases resolved within optimal time frames.*/

/*=== AVERAGE BILLING PER ADMISSION  === */

select 
format(avg(Billing_Amount)/1000,'N2')+' K' as Avg_Billing
from admission
/*  Billing trends indicate moderate treatment costs,
   potentially influenced by admission type and insurance coverage.*/

/*
===========================================================
DETAILED ANALYSIS
===========================================================
*/


/*=== HOSPITAL ANALYSIS === */

/*=== REVENUE BY HOSPITALS  === */

select h.H_Name as Hospital,
format(sum(a.Billing_Amount)/1000,'N2')+' K' as Total_Revenue

from admission a 
join hospital h
on a.hospital_id=h.hospital_id
group by h.H_Name 
order by sum(a.Billing_Amount) DESC

/*Revenue by Hospital
   - Calculated total billing amount grouped by hospital.
   - Identifies top-performing hospitals based on revenue.
   - Helps understand revenue concentration and operational scale.
   - Useful for strategic resource allocation and expansion planning.*/

/*=== ADMISSIONS BY HOSPITALS  === */

select h.H_Name as Hospital,
count(a.admission_id) as Total_Admissions
from hospital h
join admission a 
on h.hospital_id=a.hospital_id
group by h.H_Name
order by count(a.admission_id) DESC

/* Admission volume varies across hospitals, reflecting
   differences in capacity, specialization, and regional demand.
   Hospitals with higher admissions demonstrate stronger
   patient engagement and service utilization.*/


/*=== AVERAGE BILLING PER HOSPITAL === */

select h.H_Name as Hospital,
format(avg(a.Billing_Amount)/1000,'N2')+' K' as Avg_Billing

from admission a 
join hospital h
on a.hospital_id=h.hospital_id
group by h.H_Name 
order by avg(a.Billing_Amount) DESC

/* Variations in average billing indicate differences in
   treatment complexity, admission type, and service pricing.
   Hospitals with higher average billing may be handling
   more specialized or high-cost medical cases.*/



/*=== ANALYSIS BY DOCTOR  === */

/*REVENUE PER DOCTOR */

select d.D_Name as Doctor,
format(sum(a.Billing_Amount)/1000,'N2') +' K'
from doctor d
join admission a
on d.doctor_id=a.doctor_id
group by d.D_Name
order by sum(a.Billing_Amount) DESC

/*   A small group of doctors contributes a significant portion
   of total revenue, indicating specialization in high-value
   treatments or higher patient case complexity.*/

/*PATIENTS PER DOCTOR*/

select d.D_Name as Doctor,
count(a.patient_id) as Total_Patients
from doctor d
join admission a
on a.doctor_id=d.doctor_id
group by d.D_Name
order by count(a.patient_id) DESC

/*   Patient distribution shows workload variation among doctors.
   High-volume doctors indicate strong demand,
   while lower volumes may suggest scope for better allocation.*/

/*=== ANALYSIS BY PATIENT  === */

/*ADMISSIONS BY GENDER */

select 
p.Gender as Gender,
count(a.admission_id) as Total_Admissions
from patient p
join admission a 
on a.patient_id=p.patient_id
group by p.Gender

/* Admission distribution across genders highlights
   patient diversity and potential gender-based
   healthcare demand patterns.*/

/*ADMISSIONS BY AGE-GROUP */

alter table patient
add  Age_Group varchar(20)

update patient
set Age_Group=
case 
     when Age<20 then '0-20'
     when Age>20 and Age<50 then '20-50'
     else 'Above 60'
end


select 
p.Age_Group as Age_Group,
count(a.admission_id) as Total_Admissions
from patient p
join admission a 
on a.patient_id=p.patient_id
group by p.Age_Group

/* Majority of admissions fall within specific age groups,
   indicating higher healthcare utilization in those segments.
   This helps in targeting preventive care and resource planning.*/

/*BLOOD TYPE DISTRIBUTION */

SELECT 
BloodType AS Blood_Group,
COUNT(*) AS Total_Patients
FROM patient
GROUP BY BloodType

/* Blood type analysis reflects patient composition
   and supports hospital inventory planning for
   blood bank management.*/


/*=== ANALYSIS BY INSURANCE  === */

/*MOST USED INSURANCE PROVIDER*/
select i.Provider as Insurance_Providers,
count(a.patient_id) as Total_Patients 
from insurance i
join admission a
on a.insurance_id=i.insurance_id
group by i.Provider
/*Insurance claims are evenly distributed across providers,
with all major providers ranging between 10K–11K admissions.
This indicates balanced insurance usage and no strong
dependency on a single provider.*/





/*
===========================================================
ADVANCED DATA  ANALYSIS
===========================================================
*/

/*=== RE-ADMISSION RATE  === */
select 
repeat_patients,
format(repeat_patients*100.0/total_Patients ,'N3')+' %' as Repeat_Patients_Rate
from 
(
select 
count(patient_id) as repeat_patients,
(select count(*) from patient) as total_Patients

from
(
select *,

ROW_NUMBER() over
(partition by patient_id
order by patient_id) as rn
from admission


)t
where rn>1


)t2

/*The overall readmission rate is 0.593%, indicating a very low
percentage of patients returning for additional treatment.
This suggests effective treatment quality, proper discharge
planning, and strong patient recovery outcomes.

The low rate reflects operational efficiency and
positive healthcare service performance.*/

/*===MONTHLY ADMISSION TREND === */



select 
Admission_Year as Year,
Admission_Month as Month,
count(*) as Total_Admissions
from admission
group by Admission_year,Admission_Month
order by Admission_year,Admission_month

/*Monthly admission analysis shows that most months average 
approximately 900 admissions, indicating consistent patient 
inflow throughout the year.
The stable trend suggests steady healthcare demand with 
no significant seasonal fluctuations, supporting predictable 
resource and capacity planning.*/

/*===PEAK REVENUE MONTHS === */

select 
Top 5
Admission_Year as Year,
Admission_Month as Month,
sum(Billing_Amount) as Total_Bill,
rank() over(order by sum(Billing_Amount) DESC)
from admission
group by Admission_year,Admission_Month
order by sum(Billing_Amount) DESC

/*Revenue analysis shows that October 2019, August 2019 & 2020,
and July 2020 & 2021 were among the top-performing months.

The recurrence of July, August, and October as peak revenue
months suggests possible seasonal demand patterns or
periodic increases in high-value treatments.

These peak periods may require enhanced resource planning
to maintain service efficiency during high-revenue months.*/

/*===TOP REVENUE GENERATING DOCTORS === */

select top 5
D_Name as Doctor,
format(sum(Billing_Amount)/1000,'N2')+' K' as Total_Revenue,
rank() over(order by sum(Billing_Amount) DESC)
from master_view
group by D_Name

/*The top 5 doctors contribute a significant share of total 
hospital revenue, indicating strong performance and 
high-value case handling.
This concentration suggests that a small group of doctors 
plays a critical role in revenue generation, potentially 
due to specialization, experience, or higher patient demand.*/






















