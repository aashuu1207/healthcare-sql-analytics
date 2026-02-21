# **Healthcare SQL Analytics Project**

## **Project Overview**
- This project simulates a real-world hospital management analytics system using MySQL.
- The goal of this project is to analyze hospital operations, revenue generation, patient behavior, and doctor utilization using advanced SQL techniques.

## **Business Objectives**

The hospital management team wants insights on:
- Revenue performance by department
- Patient segmentation patterns
- Doctor workload & utilization
- Monthly revenue trends
- Appointment trends
- Treatment category analysis

## **Tools & Technologies Used**
Database: MySQL

## **Concepts Used:**
- Joins

- Group By & Aggregations

- CTEs

- Window Functions

- Subqueries

- Date Functions

## **Database Schema**

The database consists of the following tables:

- Patients

- Doctors

- Appointments

- Treatments

- Billing

(Relational schema designed with proper primary and foreign keys)

## **Key Analysis & Insights**

### **1. Revenue Analysis by Department**

```
SELECT department, SUM(amount) AS total_revenue
FROM billing
GROUP BY department
ORDER BY total_revenue DESC;
```

**Insight:**

Cardiology contributes the highest revenue, indicating strong patient demand and specialized treatment costs.

### **2️. Monthly Revenue Trend**
```
SELECT DATE_FORMAT(billing_date, '%Y-%m') AS month,
       SUM(amount) AS monthly_revenue
FROM billing
GROUP BY month
ORDER BY month;
```

**Insight:**
Revenue shows steady growth with seasonal spikes during specific months.

### **3️. Doctor Utilization Analysis**
```
SELECT d.doctor_name,
       COUNT(a.appointment_id) AS total_appointments
FROM doctors d
JOIN appointments a 
ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_name
ORDER BY total_appointments DESC;
```

**Insight:**
Top 3 doctors handle 40% of total appointments, indicating workload imbalance.

### **4️. Patient Segmentation**
```
SELECT gender,
       COUNT(patient_id) AS total_patients
FROM patients
GROUP BY gender;
```

**Insight:**
Female patients slightly outnumber male patients, helping tailor targeted healthcare programs.


**Business Impact**

This analysis helps hospital management to:

- Optimize doctor allocation
- Improve revenue forecasting
- Identify high-performing departments
- Plan capacity management
- Improve operational efficiency


### Author
**Ashutosh Garud**

Data Analyst | SQL | Power BI | Tableau
