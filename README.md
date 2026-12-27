# Rehabilitation Programme Effectiveness Analytics (Python + SQL + Power BI)

## Overview
End-to-end Healthcare Informatics / Clinical Analytics project evaluating knee-injury rehabilitation outcomes across **8,721 athlete records**.

The goal is to understand whether rehabilitation programmes produce meaningful functional improvement and how treatment dose, attendance/adherence, baseline pain, and athlete demographics relate to recovery.

## Clinical Data Mapping
This dataset is an athlete knee-rehabilitation dataset. To answer clinical programme effectiveness questions, variables were mapped as follows:
- **Baseline impairment proxy:** `Pain_Score` (higher = greater baseline pain)
- **Follow-up functional outcome:** `Recovery_Score` (higher = better recovery)
- **Treatment dose / adherence proxy:** `Rehabilitation_Session`
- **Programme outcome classification:** `Rehabilitation_Status` (`Recovered`, `Moderate`, `Severe`)
- **Clinical context:** `Age`, `Gender`, `Sport_Type`, `BMI`, `Injury_Duration_days`

> **Data note / limitation:** `Rehabilitation_Status` is evenly balanced (~33.33% each: Recovered / Moderate / Severe), indicating a synthetic/balanced dataset. Therefore, operational and clinical differentiation focuses on continuous outcomes (`Recovery_Score`, `Pain_Score`, `Rehabilitation_Session`, `Injury_Duration_days`) rather than status frequency alone.

## Tools Used
- **Python (Google Colab / pandas, numpy):** Data cleaning, deduplication, clinical feature engineering
- **SQL (SQLiteOnline):** Views, aggregations, CASE binning, CTEs, adherence analysis
- **Power BI Desktop:** DAX measures, 2-page clinical dashboard

## Data Cleaning & Feature Engineering (Python)
- Loaded 8,721 rows × 12 raw columns (`Athlete_ID`, `Age`, `Gender`, `Sport_Type`, `Height_cm`, `Weight_kg`, `BMI`, `Injury_Duration_days`, `Pain_Score`, `Rehabilitation_Session`, `Recovery_Score`, `Rehabilitation_Status`)
- Removed duplicate `Athlete_ID` records (if any) and checked missing values
- Engineered clinical/analytical columns:
  - `Is_Recovered`, `Is_Moderate`, `Is_Severe` flags
  - `Treatment_Dose_Group` (Low ≤20 sessions, Standard 21–40, Intensive >40)
  - `Age_Group` (Under 25, 25–32, 33+)
  - `Sessions_per_100d` (sessions normalized per 100 injury days = adherence intensity proxy)
  - `Good_Recovery_Flag` (`Recovery_Score >= 75`)
- Exported cleaned dataset `knee_rehab_clean.csv` for SQL and Power BI

## Key KPIs
- **Total Athletes:** 8,721 (~9K)
- **Avg Recovery Score:** 60.69 / 100
- **Avg Baseline Pain Score:** 5.18
- **Avg Rehabilitation Sessions:** 30.63
- **Recovered Programme Completion Rate:** 33.33%

## SQL Analysis (`rehab_queries.sql`)
- **Q0:** Clean view `knee_rehab` (standardizes `c1`–`c19`)
- **Q1:** Outcome status distribution (Recovered / Moderate / Severe)
- **Q2:** Recovery & completion by treatment dose group
- **Q3:** Outcomes & injury days by sport type
- **Q4:** Outcomes by age group & gender
- **Q5:** Adherence intensity (`Sessions_per_100d`) vs recovery using CTE
- **Q6:** High-risk / low-recovery athlete watchlist

## Power BI Dashboard Pages
1. **Clinical Programme Overview** — KPI cards (Total Athletes, Avg Recovery Score, Avg Baseline Pain, Avg Sessions, Completion Rate %), status distribution, recovery by treatment dose group, recovery/completion by sport type, age group slicer.
2. **Adherence & Outcome Deep-Dive** — Sessions vs recovery by sport, recovery by age group, pain-score vs recovery analysis, recovery/injury duration by status, high-risk severe watchlist table, slicers.

## Key Insights & Clinical Recommendations
- **Balanced outcome classification:** Recovered / Moderate / Severe each represent ~33.3% of athletes, so status alone does not differentiate programme effectiveness; continuous functional scores should drive clinical review.
- **Treatment dose:** Average sessions (~30.6) and recovery scores (~60.7) are consistent across dose groups; athletes with shorter injury durations and higher session intensity (`Sessions_per_100d`) should be monitored for adherence-adjusted outcomes.
- **Sport-specific context:** Recovery and injury duration vary by sport (Football, Basketball, Athletics, Tennis, Running, Volleyball); rehabilitation plans should account for sport-specific loading and return-to-play demands.
- **Demographics & pain:** Recovery scores remain stable across age groups/genders (~60–61), while baseline `Pain_Score` and `Injury_Duration_days` help identify athletes at risk of lower functional recovery.
- **Clinical watchlist:** A severe/low-recovery subset (`Recovery_Score < 45`) should receive targeted physiotherapy follow-up and adherence support.

## Screenshots
Located in `screenshots/`:
- `clinical_programme_overview.png`
- `adherence_outcome_deep_dive.png`
- SQL and Python output screenshots