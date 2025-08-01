create schema pandemic;

use pandemic;

select count(*) from infectious_cases;

CREATE TABLE entities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(100) NOT NULL,
    code CHAR(10) NOT NULL,
    UNIQUE KEY (code)
);

CREATE TABLE diseases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE years (
    id INT AUTO_INCREMENT PRIMARY KEY,
    year INT UNIQUE
);

CREATE TABLE cases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT NOT NULL,
    disease_id INT NOT NULL,
    year YEAR NOT NULL,
    case_count FLOAT,
    FOREIGN KEY (entity_id) REFERENCES entities(id),
    FOREIGN KEY (disease_id) REFERENCES diseases(id),
    UNIQUE KEY (entity_id, disease_id, year)
);

INSERT INTO entities (entity, code)
SELECT DISTINCT Entity, Code
FROM infectious_cases
WHERE Entity IS NOT NULL AND Code IS NOT NULL;

INSERT INTO diseases (name)
VALUES 
    ('yaws'), ('polio'), ('guinea_worm'), ('rabies'), ('malaria'),
    ('hiv'), ('tuberculosis'), ('smallpox'), ('cholera');
    
    
INSERT INTO cases (entity_id, disease_id, year, case_count)
SELECT 
    e.id AS entity_id,
    d.id AS disease_id,
    ic.Year AS year,
    CASE 
        WHEN d.name = 'yaws' THEN NULLIF(ic.Number_yaws, '')
        WHEN d.name = 'polio' THEN NULLIF(ic.polio_cases, '')
        WHEN d.name = 'guinea_worm' THEN NULLIF(ic.cases_guinea_worm, '')
        WHEN d.name = 'rabies' THEN NULLIF(ic.Number_rabies, '')
        WHEN d.name = 'malaria' THEN NULLIF(ic.Number_malaria, '')
        WHEN d.name = 'hiv' THEN NULLIF(ic.Number_hiv, '')
        WHEN d.name = 'tuberculosis' THEN NULLIF(ic.Number_tuberculosis, '')
        WHEN d.name = 'smallpox' THEN NULLIF(ic.Number_smallpox, '')
        WHEN d.name = 'cholera' THEN NULLIF(ic.Number_cholera_cases, '')
        ELSE NULL
    END AS case_count
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity AND ic.Code = e.code
JOIN diseases d ON d.name IN ('yaws','polio','guinea_worm','rabies','malaria','hiv','tuberculosis','smallpox','cholera')
WHERE 
    ( (d.name = 'yaws' AND ic.Number_yaws IS NOT NULL AND ic.Number_yaws <> '') OR
      (d.name = 'polio' AND ic.polio_cases IS NOT NULL AND ic.polio_cases <> '') OR
      (d.name = 'guinea_worm' AND ic.cases_guinea_worm IS NOT NULL AND ic.cases_guinea_worm <> '') OR
      (d.name = 'rabies' AND ic.Number_rabies IS NOT NULL AND ic.Number_rabies <> '') OR
      (d.name = 'malaria' AND ic.Number_malaria IS NOT NULL AND ic.Number_malaria <> '') OR
      (d.name = 'hiv' AND ic.Number_hiv IS NOT NULL AND ic.Number_hiv <> '') OR
      (d.name = 'tuberculosis' AND ic.Number_tuberculosis IS NOT NULL AND ic.Number_tuberculosis <> '') OR
      (d.name = 'smallpox' AND ic.Number_smallpox IS NOT NULL AND ic.Number_smallpox <> '') OR
      (d.name = 'cholera' AND ic.Number_cholera_cases IS NOT NULL AND ic.Number_cholera_cases <> '')
    )
;

SELECT
    Entity,
    Code,
    AVG(CAST(Number_rabies AS DECIMAL(20,2))) AS avg_rabies,
    MIN(CAST(Number_rabies AS DECIMAL(20,2))) AS min_rabies,
    MAX(CAST(Number_rabies AS DECIMAL(20,2))) AS max_rabies,
    SUM(CAST(Number_rabies AS DECIMAL(20,2))) AS sum_rabies
FROM infectious_cases
WHERE Number_rabies <> '' AND Number_rabies IS NOT NULL
GROUP BY Entity, Code
ORDER BY avg_rabies DESC
LIMIT 10;

SELECT
    Year,
    STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d') AS first_jan,
    CURDATE() AS `current_date`,
    TIMESTAMPDIFF(YEAR, STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d'), CURDATE()) AS year_difference
FROM infectious_cases
LIMIT 10;

DELIMITER //

CREATE FUNCTION year_diff_from_current(input_year INT) RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE start_date DATE;
    DECLARE diff_years INT;

    SET start_date = STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d');
    SET diff_years = TIMESTAMPDIFF(YEAR, start_date, CURDATE());

    RETURN diff_years;
END//

DELIMITER ;

SELECT
    Year,
    year_diff_from_current(Year) AS year_difference
FROM infectious_cases
LIMIT 10;
