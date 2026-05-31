
CREATE TABLE EMPLOYEES(
						EMP_ID VARCHAR(50) PRIMARY KEY,
						first_name VARCHAR(50) NOT NULL,
						last_name VARCHAR(50) NOT NULL,
						birthdate VARCHAR(50),
						gender VARCHAR(50),
						race VARCHAR(50),
						department VARCHAR(50),
						jobtitle VARCHAR(50),
						location VARCHAR(50),
						hire_date VARCHAR(50),
						termdate VARCHAR(50),
						location_city VARCHAR(50),
						location_state VARCHAR(50)
);

SELECT count(*) FROM employees;



UPDATE employees
SET birthdate = CASE
    WHEN birthdate LIKE '%/%' THEN TO_CHAR(TO_DATE(birthdate, 'MM/DD/YYYY'), 'YYYY-MM-DD')
    WHEN birthdate LIKE '%-%' THEN TO_CHAR(TO_DATE(birthdate, 'MM-DD-YYYY'), 'YYYY-MM-DD')
    ELSE NULL
END;


ALTER TABLE employees
ALTER COLUMN birthdate TYPE DATE USING birthdate::DATE;


UPDATE employees
SET hire_date = CASE
    WHEN hire_date LIKE '%/%' THEN TO_CHAR(TO_DATE(hire_date, 'MM/DD/YYYY'), 'YYYY-MM-DD')
    WHEN hire_date LIKE '%-%' THEN TO_CHAR(TO_DATE(hire_date, 'MM-DD-YYYY'), 'YYYY-MM-DD')
    ELSE NULL
END;


ALTER TABLE employees
ALTER COLUMN hire_date TYPE DATE USING hire_date::DATE;	


begin;

UPDATE EMPLOYEES
SET termdate = TO_TIMESTAMP(termdate, 'YYYY-MM-DD HH24:MI:SS "UTC"')::date
WHERE termdate IS NOT NULL AND termdate != '';

SELECT TERMDATE
FROM EMPLOYEES
WHERE TERMDATE IS NOT NULL;


ALTER TABLE EMPLOYEES
ADD COLUMN AGE INT;


UPDATE EMPLOYEES 
SET AGE = EXTRACT(YEAR FROM AGE(CURRENT_DATE,BIRTHDATE));


SELECT MIN(AGE) AS MA,
       MAX(AGE) AS MXA
FROM EMPLOYEES;


SELECT GENDER,COUNT(GENDER)
FROM EMPLOYEES
GROUP BY GENDER;


SELECT COUNT(*) FROM EMPLOYEES
WHERE GENDER = 'Male';


SELECT DISTINCT(GENDER)
FROM EMPLOYEES;


SELECT DEPARTMENT, COUNT(DEPARTMENT) AS TOTAL_EMP
FROM EMPLOYEES
GROUP BY DEPARTMENT;


SELECT RACE, COUNT(RACE)
FROM EMPLOYEES
WHERE TERMDATE IS NULL
GROUP BY RACE;


SELECT COUNT(*)
FROM EMPLOYEES
WHERE TERMDATE IS NOT NULL;


SELECT CASE
           WHEN AGE >= 18 AND AGE <= 25 THEN '18-25'
		   WHEN AGE >= 26 AND AGE <= 35 THEN '26-35'
		   WHEN AGE >= 36 AND AGE <= 45 THEN '36-45'
		   WHEN AGE >= 46 AND AGE <= 55 THEN '46-55'
		   ELSE 'RETIREE'
	   END AS AGE_GROUP,
	   COUNT(*) 
FROM EMPLOYEES
WHERE TERMDATE IS NULL
GROUP BY AGE_GROUP;


SELECT termdate - hire_date AS no_of_days_worked
FROM employees
WHERE termdate IS NOT NULL;


SELECT ROUND(AVG(EXTRACT(YEAR FROM termdate) - EXTRACT(YEAR FROM hire_date)),0) AS no_of_years_worked
FROM employees
WHERE termdate IS NOT NULL AND TERMDATE <= CURRENT_DATE;


ALTER TABLE employees
ALTER COLUMN termdate TYPE DATE USING (CASE WHEN termdate = '' THEN NULL ELSE termdate::DATE END);


SELECT DEPARTMENT, JOBTITLE, GENDER, COUNT(*)
FROM EMPLOYEES
GROUP BY DEPARTMENT, JOBTITLE, GENDER;


SELECT JOBTITLE, COUNT(JOBTITLE) AS COUNT
FROM EMPLOYEES
GROUP BY JOBTITLE
ORDER BY COUNT DESC ;



SELECT 
    department,
    COUNT(*) AS total_count,
    COUNT(CASE WHEN termdate IS NOT NULL AND termdate::date <= CURRENT_DATE THEN 1 END) AS terminated_count,
    ROUND(
        (COUNT(CASE WHEN termdate IS NOT NULL AND termdate::date <= CURRENT_DATE THEN 1 END) * 100.0) / COUNT(*), 
        2
    ) AS termination_rate
FROM EMPLOYEES
GROUP BY department
ORDER BY termination_rate DESC;


SELECT 
    year,
    hires,
    terminations,
    (hires - terminations) AS net_change,
    ROUND((terminations::numeric / NULLIF(hires, 0)) * 100, 2) AS change_percent
FROM (
    SELECT 
        EXTRACT(YEAR FROM hire_date::date) AS year,
        COUNT(*) AS hires,
        COUNT(CASE WHEN termdate IS NOT NULL AND termdate::date <= CURRENT_DATE THEN 1 END) AS terminations
    FROM EMPLOYEES
    GROUP BY EXTRACT(YEAR FROM hire_date::date)
) AS subquery
ORDER BY year;
