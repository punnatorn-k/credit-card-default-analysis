# credit-card-default-analysis
Analyzed 30,000 credit card clients (UCI dataset) in PostgreSQL, using SQL to group clients into delinquency buckets and compare default rates by credit limit, age and payment behavior.

# Credit Card Default: Delinquency & Risk Analysis

![Dashboard](dashboard.png)

## Goal
Find which customer groups fall behind on payments and how early the risky ones can be spotted.

## Data
UCI "Default of Credit Card Clients" (Yeh, 2009): 30,000 credit card clients in Taiwan, April-September 2005. License: CC BY 4.0.
Source: https://archive.ics.uci.edu/dataset/350/default+of+credit+card+clients

## Tools
PostgreSQL, SQL, Tableau

## Method
1. Loaded the data into PostgreSQL and checked the columns, including values the dataset description does not explain.
2. Grouped clients into delinquency buckets (on time, 1 month late, 2 months late, 3+ months late) using the latest repayment status.
3. Compared default rates by delinquency bucket, credit limit band and age band, and compared payment behavior of defaulters vs. non-defaulters.
4. Built a SQL view for the dashboard and visualized the results in Tableau.

## Key findings
- Default rate rises from 13.8% for clients on time, to 33.9% at 1 month late, to 69.1% at 2 months late. The biggest jump is between 1 and 2 months, so early contact matters.
- Clients with credit limits under 50k default at 36.1%, vs. 15.1% for limits of 200k+.
- Highest-risk group: limit under 50k and age 50+ (39.2%). Lowest: limit 200k+ and under 30 (13.4%).
- Defaulters paid about half as much as non-defaulters in the latest month (about 3.4k vs. 6.3k NT$).

## Assumptions and limitations
- "On time" combines repayment-status values of -2, -1 and 0, which the dataset does not document. Default rates differ slightly between them (12.8-16.8%).
- Education values 0, 5 and 6 are not documented and are grouped as "Others" with value 4.
- Repayment status is coded differently in earlier months (very few clients have a status of 1 in August), so month-to-month roll rates were not used.
