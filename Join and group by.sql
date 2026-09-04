--Facility along with city name and country

	SELECT 
    f.facility_name,
    c.city_name,
    c.country
FROM dim_facility f
JOIN dim_city c 
    ON f.city_id = c.city_id;

--Diagnoses in fewer than 20 encounters
SELECT 
    d.diagnosis_id,
    d.diagnosis_code,
    d.diagnosis_description,
    COUNT(e.patient_id) AS encounter_count
FROM dim_diagnosis d
JOIN fact_encounter e 
    ON d.diagnosis_id = e.diagnosis_id
GROUP BY d.diagnosis_id, d.diagnosis_code, d.diagnosis_description
HAVING COUNT(e.patient_id) < 20;

--Average total_cost per facility with > 50 encounters
SELECT 
    f.facility_name,
    AVG(e.total_cost) AS avg_total_cost
FROM dim_facility f
JOIN fact_encounter e 
    ON f.facility_id = e.facility_id
GROUP BY f.facility_id, f.facility_name
HAVING COUNT(e.patient_id) > 50;

--Cardiology providers and encounter count

SELECT 
    p.provider_name,
    COUNT(e.patient_id) AS total_encounters
FROM dim_provider p
JOIN dim_specialization s 
    ON p.specialization_id = s.specialization_id
LEFT JOIN fact_encounter e 
    ON p.provider_id = e.provider_id
WHERE s.specialization_name = 'Cardiology'
GROUP BY p.provider_id, p.provider_name;

--Patients with zero encounters
SELECT 
    p.patient_id,
    p.gender,
    p.birth_date
FROM dim_patient p
LEFT JOIN fact_encounter e 
    ON p.patient_id = e.patient_id
WHERE e.patient_id IS NULL;

