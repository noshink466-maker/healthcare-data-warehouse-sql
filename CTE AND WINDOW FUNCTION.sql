--Most expensive encounter per specialization
WITH RankedEncounters AS (
    SELECT 
        s.specialization_name,
        e.*,
        ROW_NUMBER() OVER (
            PARTITION BY s.specialization_id 
            ORDER BY e.total_cost DESC
        ) AS rn
    FROM fact_encounter e
    JOIN dim_provider p 
        ON e.provider_id = p.provider_id
    JOIN dim_specialization s 
        ON p.specialization_id = s.specialization_id
)
SELECT *
FROM RankedEncounters
WHERE rn = 1;

--Rank providers within specialization by total revenue
WITH ProviderRevenue AS (
    SELECT 
        s.specialization_name,
        p.provider_name,
        SUM(e.total_cost) AS total_revenue
    FROM dim_provider p
    JOIN dim_specialization s 
        ON p.specialization_id = s.specialization_id
    JOIN fact_encounter e 
        ON p.provider_id = e.provider_id
    GROUP BY s.specialization_id, s.specialization_name, p.provider_id, p.provider_name
)
SELECT 
    specialization_name,
    provider_name,
    total_revenue,
    DENSE_RANK() OVER (
        PARTITION BY specialization_name 
        ORDER BY total_revenue DESC
    ) AS revenue_rank
FROM ProviderRevenue;

--Diagnosis with highest average total_cost per encounter
SELECT 
    d.diagnosis_id,
    d.diagnosis_code,
    d.diagnosis_description,
    AVG(e.total_cost) AS avg_cost
FROM dim_diagnosis d
JOIN fact_encounter e 
    ON d.diagnosis_id = e.diagnosis_id
GROUP BY d.diagnosis_id, d.diagnosis_code, d.diagnosis_description
ORDER BY avg_cost DESC
LIMIT 1;

--Compare facility total revenue to overall average facility revenue

WITH FacilityRevenue AS (
    SELECT 
        f.facility_id,
        f.facility_name,
        SUM(e.total_cost) AS total_revenue
    FROM dim_facility f
    JOIN fact_encounter e 
        ON f.facility_id = e.facility_id
    GROUP BY f.facility_id, f.facility_name
)
SELECT 
    facility_name,
    total_revenue,
    AVG(total_revenue) OVER () AS overall_avg_facility_revenue,
    total_revenue - AVG(total_revenue) OVER () AS difference_from_avg
FROM FacilityRevenue;

--Patients spending above average patient spending

WITH PatientSpending AS (
    SELECT 
        patient_id,
        SUM(total_cost) AS total_spending
    FROM fact_encounter
    GROUP BY patient_id
)
SELECT 
    patient_id,
    total_spending
FROM PatientSpending
WHERE total_spending > (
    SELECT AVG(total_spending) 
    FROM PatientSpending
);
