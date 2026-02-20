# 🏥 Hospital Admission & Healthcare Revenue Analysis (SQL Project)

## 📌 Project Overview

This project analyzes hospital admission data to generate meaningful business insights related to revenue performance, patient behavior, doctor efficiency, insurance utilization, and readmission trends using SQL Server.

The objective of this project is to demonstrate strong SQL skills, relational data modeling, and business-oriented analytical thinking.

---

## 🎯 Project Objectives

- Design a structured relational schema
- Perform data cleaning and preparation
- Generate core business KPIs
- Conduct segmented performance analysis
- Implement advanced SQL analysis using window functions
- Derive actionable healthcare insights

---

## Dataset Description

The dataset represents structured hospital transactional data and includes:

### Tables:
- **Admission** (Fact Table)
- **Patient**
- **Doctor**
- **Hospital**
- **Insurance**

### Admission Table Contains:
- Admission ID
- Patient ID
- Doctor ID
- Hospital ID
- Insurance ID
- Admission Date
- Discharge Date
- Admission Type
- Billing Amount
- Room Number
- Medication
- Test Results

---

## Data Modeling Approach

- Implemented relational schema with foreign key relationships.
- Admission table acts as the central transactional table.
- Patient, Doctor, Hospital, and Insurance act as dimension tables.
- Created a consolidated reporting view for simplified analysis.

---

## 📊 Level 1 – Core KPIs

- Total Admissions
- Total Revenue
- Average Length of Stay
- Average Billing per Admission

---

## 📈 Level 2 – Segmented Analysis

### 🏥 Hospital Analysis
- Revenue by Hospital
- Admissions by Hospital
- Average Billing per Hospital

### 👨‍⚕️ Doctor Analysis
- Revenue by Doctor
- Patients per Doctor

### 🧑 Patient Analysis
- Admissions by Gender
- Admissions by Age Group
- Blood Type Distribution

### 💳 Insurance Analysis
- Most Used Insurance Provider

---

## 🚀 Level 3 – Advanced Analysis

- Readmission Rate (%)
- Monthly Admission Trends
- Peak Revenue Months
- Top 5 Revenue Generating Doctors (Window Functions)

---

## 📌 Key Insights

- Revenue distribution highlights performance differences across hospitals.
- A small group of doctors contributes significantly to overall revenue.
- Insurance usage is evenly distributed across providers.
- Readmission rate is very low (0.593%), indicating effective treatment outcomes.
- Monthly admissions remain stable (~900 average per month).
- July, August, and October show recurring peak revenue patterns.

---

## 🛠 Tools & Technologies Used

- SQL Server
- T-SQL
- Aggregations & Group By
- CASE Statements
- Window Functions (ROW_NUMBER, RANK)
- Views
- Relational Data Modeling

---

## 💡 Skills Demonstrated

- Data Cleaning
- Relational Database Design
- KPI Development
- Business-Oriented SQL Analysis
- Advanced Query Writing
- Analytical Interpretation

---

## 🏁 Conclusion

This project demonstrates the ability to transform structured healthcare data into actionable business insights using SQL. It highlights both technical query writing skills and analytical thinking aligned with real-world decision-making.

---

## Author

Irfan Shaikh
