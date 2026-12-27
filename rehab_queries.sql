-- ============================================================
-- Rehabilitation Programme Effectiveness Analysis
-- Dataset: knee_rehab_clean.csv (8,721 athlete records)
-- Tools: Python (pandas) for cleaning/feature engineering + SQL (SQLite)
-- ============================================================

-- ============================================================
-- Q0: Clean View (maps raw SQLite c1-c19 columns to clinical names)
-- Why: Standardizes data types and column names for analysis.
-- ============================================================
CREATE VIEW knee_rehab AS
SELECT
    CAST(c1 AS INTEGER) AS Athlete_ID,
    CAST(c2 AS INTEGER) AS Age,
    c3 AS Gender,
    c4 AS Sport_Type,
    CAST(c5 AS REAL) AS Height_cm,
    CAST(c6 AS REAL) AS Weight_kg,
    CAST(c7 AS REAL) AS BMI,
    CAST(c8 AS INTEGER) AS Injury_Duration_days,
    CAST(c9 AS REAL) AS Pain_Score,
    CAST(c10 AS INTEGER) AS Rehabilitation_Session,
    CAST(c11 AS REAL) AS Recovery_Score,
    c12 AS Rehabilitation_Status,
    CAST(c13 AS INTEGER) AS Is_Recovered,
    CAST(c14 AS INTEGER) AS Is_Moderate,
    CAST(c15 AS INTEGER) AS Is_Severe,
    c16 AS Treatment_Dose_Group,
    c17 AS Age_Group,
    CAST(c18 AS REAL) AS Sessions_per_100d,
    CAST(c19 AS INTEGER) AS Good_Recovery_Flag
FROM knee_rehab_clean
WHERE c1 <> 'Athlete_ID' AND c1 IS NOT NULL;


-- ============================================================
-- Q1: Overall Programme Outcome Status Distribution
-- Why: Shows programme completion/outcome tiers (Recovered, Moderate, Severe)
-- with baseline pain, recovery score, and session averages.
-- ============================================================
SELECT
    Rehabilitation_Status,
    COUNT(*) AS Athletes,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM knee_rehab), 2) AS Pct_Athletes,
    ROUND(AVG(Recovery_Score), 2) AS Avg_Recovery_Score,
    ROUND(AVG(Pain_Score), 2) AS Avg_Baseline_Pain,
    ROUND(AVG(Rehabilitation_Session), 1) AS Avg_Sessions
FROM knee_rehab
GROUP BY Rehabilitation_Status
ORDER BY Avg_Recovery_Score DESC;


-- ============================================================
-- Q2: Functional Recovery & Completion by Treatment Dose Group
-- Why: Compares low, standard, and intensive rehabilitation dosing
-- against recovery outcomes and completion rates.
-- ============================================================
SELECT
    Treatment_Dose_Group,
    COUNT(*) AS Athletes,
    ROUND(AVG(Rehabilitation_Session), 1) AS Avg_Sessions,
    ROUND(AVG(Pain_Score), 2) AS Avg_Baseline_Pain,
    ROUND(AVG(Recovery_Score), 2) AS Avg_Followup_Recovery,
    ROUND(100.0 * SUM(Is_Recovered) / COUNT(*), 2) AS Recovered_Pct
FROM knee_rehab
GROUP BY Treatment_Dose_Group
ORDER BY Avg_Followup_Recovery DESC;


-- ============================================================
-- Q3: Outcomes & Rehab Dose by Sport Type (min 50 athletes)
-- Why: Evaluates whether certain sports face longer injury durations
-- or different recovery outcomes.
-- ============================================================
SELECT
    Sport_Type,
    COUNT(*) AS Athletes,
    ROUND(AVG(Injury_Duration_days), 0) AS Avg_Injury_Days,
    ROUND(AVG(Rehabilitation_Session), 1) AS Avg_Sessions,
    ROUND(AVG(Recovery_Score), 2) AS Avg_Recovery_Score,
    ROUND(100.0 * SUM(Is_Recovered) / COUNT(*), 2) AS Recovered_Pct
FROM knee_rehab
GROUP BY Sport_Type
HAVING COUNT(*) >= 50
ORDER BY Avg_Recovery_Score DESC;


-- ============================================================
-- Q4: Clinical Outcomes by Age Group & Gender
-- Why: Checks demographic differences in baseline pain, rehab sessions,
-- and recovery scores.
-- ============================================================
SELECT
    Age_Group,
    Gender,
    COUNT(*) AS Athletes,
    ROUND(AVG(Recovery_Score), 2) AS Avg_Recovery_Score,
    ROUND(AVG(Rehabilitation_Session), 1) AS Avg_Sessions,
    ROUND(100.0 * SUM(Is_Recovered) / COUNT(*), 2) AS Recovered_Pct
FROM knee_rehab
GROUP BY Age_Group, Gender
ORDER BY Age_Group, Gender;


-- ============================================================
-- Q5: Adherence Intensity vs Clinical Recovery (CTE)
-- Why: Normalizes sessions per 100 injury days to test whether higher
-- treatment adherence relates to better recovery scores.
-- ============================================================
WITH adherence AS (
    SELECT
        *,
        CASE
            WHEN Sessions_per_100d >= 15 THEN 'High Adherence'
            WHEN Sessions_per_100d >= 8 THEN 'Moderate Adherence'
            ELSE 'Low Adherence'
        END AS Adherence_Group
    FROM knee_rehab
    WHERE Injury_Duration_days > 0
)
SELECT
    Adherence_Group,
    COUNT(*) AS Athletes,
    ROUND(AVG(Recovery_Score), 2) AS Avg_Recovery_Score,
    ROUND(AVG(Pain_Score), 2) AS Avg_Baseline_Pain,
    ROUND(100.0 * SUM(Is_Recovered) / COUNT(*), 2) AS Recovered_Pct
FROM adherence
GROUP BY Adherence_Group
ORDER BY Avg_Recovery_Score DESC;


-- ============================================================
-- Q6: High-Risk / Low-Recovery Athlete Watchlist
-- Why: Identifies athletes with severe status and low recovery score
-- for clinical follow-up prioritization.
-- ============================================================
SELECT
    Athlete_ID,
    Age,
    Gender,
    Sport_Type,
    Injury_Duration_days,
    Pain_Score,
    Rehabilitation_Session,
    Recovery_Score,
    Rehabilitation_Status
FROM knee_rehab
WHERE Rehabilitation_Status = 'Severe'
  AND Recovery_Score < 45
ORDER BY Recovery_Score ASC, Injury_Duration_days DESC
LIMIT 25;