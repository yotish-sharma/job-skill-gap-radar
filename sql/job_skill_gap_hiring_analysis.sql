CREATE DATABASE job_skill_gap_analysis;
USE job_skill_gap_analysis;


CREATE TABLE job_roles (
role_id VARCHAR(10) PRIMARY KEY,
role_name VARCHAR(50)
);

CREATE TABLE job_required_skills (
role_id VARCHAR(10),
skill VARCHAR(50)
);

CREATE TABLE candidates(
candidate_id VARCHAR(10) PRIMARY KEY,
candidate_name VARCHAR(50)
);

CREATE TABLE candidate_skills (
candidate_id VARCHAR(10),
skill VARCHAR (50)
);

show tables;

INSERT INTO job_roles (role_id,role_name) VALUES
('R01' , 'Data Analyst'),
('R02' , 'Bussiness Analyst'),
('R03' , ' Data Scientist');

INSERT INTO job_required_skills (role_id, skill) VALUES 
('R01' , 'Excel'),
('R01' , 'SQL'),
('R01' , 'Python'),
('R01' , 'PowerBI'),

('R02' , 'Excel'),
('R02' , 'SQL'),
('R02' , 'Bussiness Communication'),

('R03' , 'Python'),
('R03' , 'Mchine Learning'),
('R03' , 'Statistics'),
('R03' , 'SQL');

INSERT INTO candidates (candidate_id , candidate_name) VALUES
('C01' , 'Aman'),
('C02' , 'Rohit'),
('C03' , 'Neha'),
('C04' , 'Pooja'),
('C05' , 'Sahil');

INSERT INTO candidate_skills (candidate_id , skill) VALUES
('C01' , 'Excel'),
('C01' , 'SQL'),
('C01' , 'Python'),

('C02' , 'Excel'),
('C02' , 'SQL'),
('C02' , 'Communication'),

('C03' , 'Python'),
('C03' , 'Machine Learning'),
('C03' , 'Excel'),

('C04' , 'Excel'),
('C04' , 'PowerBI'),
('C04' , 'SQL'),

('C05' , 'Python'),
('C05' , 'Statistics'),
('C05' , 'SQL');

SELECT * FROM job_roles;
SELECT * FROM job_required_skills;
SELECT * FROM candidates;
SELECT * FROM candidate_skills;

SELECT
	jr.role_name,
    jrs.skill
FROM job_roles jr 
JOIN job_required_skills jrs
ON jr.role_id =jrs.role_id
ORDER BY jr.role_name;

SELECT
	c.candidate_name,
    cs.skill
FROM candidates c
JOIN candidate_skills cs
ON c.candidate_id=cs.candidate_id
ORDER BY c.candidate_name;

SELECT DISTINCT skill FROM candidate_skills
WHERE skill <> UPPER(skill);

SELECT DISTINCT skill FROM candidate_skills WHERE skill <> TRIM(skill);

SELECT candidate_id, Skill, COUNT(*) AS cnt FROM candidate_skills GROUP BY candidate_id, skill HAVING COUNT(*) >1;

SELECT DISTINCT jrs.skill AS required_skill
FROM job_required_skills jrs
LEFT JOIN candidate_skills cs
ON UPPER(TRIM(jrs.skill)) = UPPER(TRIM(cs.skill))
WHERE cs.skill IS NULL;

SELECT 
    c.candidate_name,
    cs.skill
FROM candidates c
JOIN candidate_skills cs
ON c.candidate_id = cs.candidate_id
ORDER BY c.candidate_name;

SELECT
    jr.role_id,
    jr.role_name,
    jrs.skill AS required_skill
FROM job_roles jr
JOIN job_required_skills jrs
ON jr.role_id = jrs.role_id
ORDER BY jr.role_name, required_skill;

SELECT
    c.candidate_name,
    cs.skill
FROM candidates c
JOIN candidate_skills cs
ON c.candidate_id = cs.candidate_id
ORDER BY c.candidate_name;

SELECT
    c.candidate_name,
    jr.role_name,
    jrs.skill AS missing_skill
FROM candidates c
CROSS JOIN job_roles jr
JOIN job_required_skills jrs
    ON jr.role_id = jrs.role_id
LEFT JOIN candidate_skills cs
    ON c.candidate_id = cs.candidate_id
    AND cs.skill = jrs.skill
WHERE cs.skill IS NULL
ORDER BY c.candidate_name, jr.role_name;

SELECT
    c.candidate_name,
    jr.role_name,
    COUNT(jrs.skill) AS missing_skills
FROM candidates c
CROSS JOIN job_roles jr
JOIN job_required_skills jrs
    ON jr.role_id = jrs.role_id
LEFT JOIN candidate_skills cs
    ON c.candidate_id = cs.candidate_id
    AND cs.skill = jrs.skill
WHERE cs.skill IS NULL
GROUP BY c.candidate_name, jr.role_name
ORDER BY missing_skills;

SELECT
    c.candidate_name,
    jr.role_name,
    ROUND(
        (
            COUNT(cs.skill) / 
            COUNT(jrs.skill)
        ) * 100, 2
    ) AS fit_percentage
FROM candidates c
CROSS JOIN job_roles jr
JOIN job_required_skills jrs
    ON jr.role_id = jrs.role_id
LEFT JOIN candidate_skills cs
    ON c.candidate_id = cs.candidate_id
    AND cs.skill = jrs.skill
GROUP BY c.candidate_name, jr.role_name
ORDER BY fit_percentage DESC;

SELECT
    candidate_name,
    role_name,
    fit_percentage,
    CASE
        WHEN fit_percentage >= 75 THEN 'Hire'
        WHEN fit_percentage BETWEEN 50 AND 74 THEN 'Train'
        ELSE 'Reject'
    END AS hiring_decision
FROM (
    SELECT
        c.candidate_name,
        jr.role_name,
        ROUND(
            (COUNT(cs.skill) / COUNT(jrs.skill)) * 100, 2
        ) AS fit_percentage
    FROM candidates c
    CROSS JOIN job_roles jr
    JOIN job_required_skills jrs
        ON jr.role_id = jrs.role_id
    LEFT JOIN candidate_skills cs
        ON c.candidate_id = cs.candidate_id
        AND cs.skill = jrs.skill
    GROUP BY c.candidate_name, jr.role_name
) t
ORDER BY fit_percentage DESC;

CREATE VIEW hiring_recommendation AS
SELECT
    candidate_name,
    role_name,
    fit_percentage,
    CASE
        WHEN fit_percentage >= 75 THEN 'Hire'
        WHEN fit_percentage BETWEEN 50 AND 74 THEN 'Train'
        ELSE 'Reject'
    END AS hiring_decision
FROM (
    SELECT
        c.candidate_name,
        jr.role_name,
        ROUND(
            (COUNT(cs.skill) / COUNT(jrs.skill)) * 100, 2
        ) AS fit_percentage
    FROM candidates c
    CROSS JOIN job_roles jr
    JOIN job_required_skills jrs
        ON jr.role_id = jrs.role_id
    LEFT JOIN candidate_skills cs
        ON c.candidate_id = cs.candidate_id
        AND cs.skill = jrs.skill
    GROUP BY c.candidate_name, jr.role_name
) t;

SELECT * FROM hiring_recommendation;

SELECT 
	candidate_name,
    role_name,
    fit_percentage,
    hiring_decision
    FROM hiring_recommendation
    ORDER BY fit_percentage DESC;
    
    DROP TABLE project8_business_analysis.business_performance_analysis;
    
    