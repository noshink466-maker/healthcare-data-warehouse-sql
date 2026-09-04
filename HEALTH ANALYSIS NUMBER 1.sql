--List all patients from Dhaka.
SELECT *
FROM Dim_Patient p
JOIN Dim_City c ON p.city_id = c.city_id
WHERE c.city_name = 'Dhaka';

--Find all procedures that cost more than $500.
SELECT *
FROM Dim_Procedure
WHERE procedure_cost > 500;

 --Encounters that lasted more than 7 days.
SELECT encounter_id, length_of_days
FROM Fact_Encounter
WHERE length_of_days > 7;

--Count how many providers each specialization has.
SELECT 
    s.specialization_name,
    COUNT(p.provider_id) AS provider_count
FROM dim_specialization s
LEFT JOIN dim_provider p 
    ON s.specialization_id = p.specialization_id
GROUP BY s.specialization_id, s.specialization_name;

--Find the 5 most recent encounters
SELECT *
FROM "fact_encounter"
ORDER BY "patient_id" DESC
LIMIT 5;


