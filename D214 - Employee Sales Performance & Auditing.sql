-- =========================================================
-- SESSION 17 — Employee Sales Performance & Auditing
-- MySQL Daily SQL Practice
-- =========================================================

USE Daily_SQL;

-- =========================================================
-- CLEANUP
-- =========================================================

DROP TABLE IF EXISTS Sales_Audit;
DROP TABLE IF EXISTS Employee_Sales;
DROP TABLE IF EXISTS Sales_Employees;

-- =========================================================
-- TABLE 1 — SALES EMPLOYEES
-- =========================================================

CREATE TABLE Sales_Employees (
    Employee_ID INT PRIMARY KEY,
    Employee_Name VARCHAR(100),
    Department VARCHAR(50),
    Join_Date DATE
);

INSERT INTO Sales_Employees VALUES
(1,'Alexander Reed','Electronics','2025-01-05'),
(2,'Charlotte Evans','Furniture','2025-01-10'),
(3,'Benjamin Scott','Accessories','2025-01-15'),
(4,'Emily Richardson','Electronics','2025-01-20'),
(5,'Lucas Foster','Furniture','2025-02-01'),
(6,'Olivia Hughes','Accessories','2025-02-10'),
(7,'James Murphy','Electronics','2025-02-15'),
(8,'Ava Peterson','Furniture','2025-03-01'),
(9,'Liam Cooper','Accessories','2025-03-10'),
(10,'Sophia Ward','Electronics','2025-03-15'),
(11,'Noah Bennett','Furniture','2025-04-01'),
(12,'Isabella Turner','Accessories','2025-04-10'),
(13,'Ethan Walker','Electronics','2025-04-15'),
(14,'Mia Carter','Furniture','2025-05-01');

-- =========================================================
-- TABLE 2 — EMPLOYEE SALES
-- =========================================================

CREATE TABLE Employee_Sales (
    Sale_ID INT PRIMARY KEY,
    Employee_ID INT,
    Sale_Date DATE,
    Sale_Value DECIMAL(10,2),
    Sale_Status VARCHAR(20),
    FOREIGN KEY (Employee_ID)
    REFERENCES Sales_Employees(Employee_ID)
);

INSERT INTO Employee_Sales VALUES
(5001,1,'2025-01-10',1200,'Completed'),
(5002,1,'2025-01-11',1800,'Completed'),
(5003,1,'2025-01-12',1500,'Completed'),
(5004,1,'2025-03-10',2500,'Completed'),
(5005,1,'2025-03-10',2500,'Completed'),

(5006,2,'2025-01-15',3000,'Completed'),
(5007,2,'2025-02-15',2000,'Completed'),
(5008,2,'2025-04-01',800,'Cancelled'),

(5009,3,'2025-01-20',3500,'Completed'),
(5010,3,'2025-01-21',1500,'Completed'),
(5011,3,'2025-05-01',2800,'Completed'),

(5012,4,'2025-02-01',1000,'Completed'),
(5013,4,'2025-02-02',1200,'Completed'),
(5014,4,'2025-02-03',1400,'Completed'),

(5015,5,'2025-02-10',4500,'Completed'),
(5016,5,'2025-03-20',4000,'Completed'),

(5017,6,'2025-03-01',700,'Completed'),
(5018,6,'2025-03-02',900,'Completed'),
(5019,6,'2025-03-03',1100,'Completed'),

(5020,7,'2025-04-01',1600,'Completed'),
(5021,7,'2025-05-01',2400,'Completed'),

(5022,8,'2025-04-10',850,'Completed'),
(5023,8,'2025-06-01',1350,'Completed'),
(5024,8,'2025-06-01',1350,'Completed'),

(5025,9,'2025-04-15',600,'Completed'),
(5026,9,'2025-04-16',800,'Completed'),
(5027,9,'2025-04-17',1000,'Completed'),

(5028,10,'2025-05-05',5000,'Completed'),
(5029,10,'2025-06-10',3500,'Completed'),

(5030,11,'2025-05-10',1200,'Completed'),
(5031,11,'2025-05-11',1700,'Completed'),
(5032,11,'2025-05-12',2200,'Completed'),

(5033,12,'2025-05-20',2000,'Completed'),
(5034,12,'2025-06-15',2500,'Completed'),
(5035,12,'2025-07-01',3000,'Cancelled'),

(5036,13,'2025-07-05',1500,'Cancelled'),
(5037,13,'2025-07-06',2000,'Cancelled');

-- Employee 14 has no sales.
-- Employee 13 has only cancelled sales.

-- =========================================================
-- TABLE 3 — SALES AUDIT
-- =========================================================

CREATE TABLE Sales_Audit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Sale_ID INT,
    Old_Value DECIMAL(10,2),
    New_Value DECIMAL(10,2),
    Old_Status VARCHAR(20),
    New_Status VARCHAR(20),
    Action_Type VARCHAR(20),
    Changed_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- VIEW THE DATA
-- =========================================================

SELECT * FROM Sales_Employees;
SELECT * FROM Employee_Sales;
SELECT * FROM Sales_Audit;


-- =========================================================
-- Q1
-- WINDOW FUNCTION + RANKING
-- =========================================================

-- Find the second-highest DISTINCT completed
-- sale value for each employee.
--
-- Return:
-- Employee_ID
-- Employee_Name
-- Sale_ID
-- Sale_Value
-- Sale_Rank
--
-- Requirements:
--
-- 1. Consider only completed sales.
--
-- 2. Use DENSE_RANK().
--
-- 3. Rank sales by Sale_Value DESC.
--
-- 4. Return only rank 2.
--
-- 5. If multiple sales share the second-highest
--    value, return all matching sales.
--
-- 6. Exclude employees without a second-highest
--    distinct completed sale value.

SELECT Employee_ID, Employee_Name, Sale_ID, Sale_Value, DR AS Sale_Rank
FROM (
	SELECT E.Employee_ID, E.Employee_Name, S.Sale_ID, S.Sale_Value,
		   DENSE_RANK() OVER(PARTITION BY E.Employee_ID
           ORDER BY S.Sale_Value DESC) AS DR
	FROM Sales_Employees E
    INNER JOIN Employee_Sales S
		ON E.Employee_ID = S.Employee_ID
	WHERE S.Sale_Status = 'Completed'
)D
WHERE DR = 2;


-- =========================================================
-- Q2
-- CASE STATEMENT
-- =========================================================

-- Categorize employees based on their total
-- completed sales value.
--
-- Employee categories:
--
-- Elite    : Total_Value >= 9000
-- Platinum : Total_Value >= 6500
-- Gold     : Total_Value >= 4000
-- Silver   : Total_Value >= 2000
-- Bronze   : Total_Value < 2000
--
-- Return:
-- Employee_ID
-- Employee_Name
-- Total_Value
-- Employee_Category
--
-- Requirements:
--
-- 1. Calculate total completed sales value.
--
-- 2. Ignore cancelled sales.
--
-- 3. Use CASE WHEN.
--
-- 4. Include ALL employees.
--
-- 5. Employees without completed sales
--    must have Total_Value = 0.
--
-- 6. Use LEFT JOIN and COALESCE().
--
-- 7. Ensure employees with only cancelled
--    sales are included.
--
-- 8. Pay attention to the placement of
--    Sale_Status filtering.

WITH CTE AS (
	SELECT E.Employee_ID, E.Employee_Name,
		   COALESCE(SUM(S.Sale_Value), 0) AS Total_Value
	FROM Sales_Employees E
    LEFT JOIN Employee_Sales S
		ON E.Employee_ID = S.Employee_ID
		AND S.Sale_Status = 'Completed'
    GROUP BY E.Employee_ID, E.Employee_Name
)
SELECT Employee_ID, Employee_Name, Total_Value,
	   CASE 
			WHEN Total_Value >= 9000 THEN 'Elite'
            
            WHEN Total_Value >= 6500 THEN 'Platinum'
            
            WHEN Total_Value >= 4000 THEN 'Gold'
            
            WHEN Total_Value >= 2000 THEN 'Silver'
			
            ELSE 'Bronze'
	  END AS Employee_Category
FROM CTE;


-- =========================================================
-- Q3
-- GAP & ISLAND
-- =========================================================

-- Find employees whose CURRENT sales streak
-- contains at least 3 consecutive days.
--
-- Definition:
--
-- Current streak = The streak containing
-- the employee's most recent sale date.
--
-- Return:
-- Employee_ID
-- Employee_Name
-- Current_Streak
-- Start_Date
-- End_Date
--
-- Requirements:
--
-- 1. Consider all sales regardless of status.
--
-- 2. Ignore duplicate sale dates.
--
-- 3. Use ROW_NUMBER().
--
-- 4. Use DATE_SUB() to generate grouping keys.
--
-- 5. Identify consecutive sale dates.
--
-- 6. Return only the most recent streak
--    for each employee.
--
-- 7. Return only employees whose current
--    streak contains at least 3 days.
--
-- 8. Do not return an older streak even
--    if it contains 3 or more days.

WITH CTE AS (
	SELECT DISTINCT E.Employee_ID, E.Employee_Name, S.Sale_Date
	FROM Sales_Employees E
    INNER JOIN Employee_Sales S
		ON E.Employee_ID = S.Employee_ID
),
CTE2 AS (
	SELECT *,
		   ROW_NUMBER() OVER(PARTITION BY Employee_ID
           ORDER BY Sale_Date) AS RN
	FROM CTE
),
CTE3 AS (
	SELECT *,
		   DATE_SUB(Sale_Date, INTERVAL RN DAY) AS GK
	FROM CTE2
),
CTE4 AS (
	SELECT Employee_ID, Employee_Name,
		   COUNT(*) AS Streak,
           MIN(Sale_Date) AS Start_Date,
           MAX(Sale_Date) AS End_Date
	FROM CTE3
    GROUP BY Employee_ID, Employee_Name, GK
),
CTE5 AS (
	SELECT *,
		   ROW_NUMBER() OVER(PARTITION BY Employee_ID
           ORDER BY End_Date DESC) AS Row_Num
	FROM CTE4
)
SELECT Employee_ID, Employee_Name, Streak AS Current_Streak,
	   Start_Date, End_Date
FROM CTE5
WHERE Streak >= 3
AND Row_Num = 1;


-- =========================================================
-- Q4
-- CONDITIONAL AGGREGATION
-- =========================================================

-- Generate an employee sales performance report.
--
-- For every employee, calculate:
--
-- Total_Sales
-- Completed_Sales
-- Cancelled_Sales
-- Completed_Value
-- Cancelled_Value
-- Average_Completed_Value
--
-- Return:
-- Employee_ID
-- Employee_Name
-- Total_Sales
-- Completed_Sales
-- Cancelled_Sales
-- Completed_Value
-- Cancelled_Value
-- Average_Completed_Value
--
-- Requirements:
--
-- 1. Use conditional aggregation.
--
-- 2. Use SUM(CASE WHEN ...) for counts.
--
-- 3. Calculate completed and cancelled
--    sales values separately.
--
-- 4. Calculate the average sale value
--    using only completed sales.
--
-- 5. Include ALL employees.
--
-- 6. Return zero instead of NULL for
--    missing counts, totals and averages.
--
-- 7. Round Average_Completed_Value
--    to 2 decimal places.
--
-- 8. Employees with only cancelled sales
--    must have Average_Completed_Value = 0.

SELECT E.Employee_ID, E.Employee_Name,
	   COALESCE(COUNT(S.Sale_ID), 0) AS Total_Sales,
       COALESCE(SUM(
       CASE
			WHEN S.Sale_Status = 'Completed'
			THEN 1
            ELSE 0
	   END), 0) AS Completed_Sales,
       COALESCE(SUM(
       CASE
			WHEN S.Sale_Status = 'Cancelled'
			THEN 1
            ELSE 0
	   END), 0) AS Cancelled_Sales,
       COALESCE(SUM(
       CASE
			WHEN S.Sale_Status = 'Completed'
			THEN S.Sale_Value
            ELSE 0
	   END), 0) AS Completed_Value,
       COALESCE(SUM(
       CASE
			WHEN S.Sale_Status = 'Cancelled'
			THEN S.Sale_Value
            ELSE 0
	   END), 0) AS Cancelled_Value,
       COALESCE(ROUND(AVG(
       CASE
			WHEN S.Sale_Status = 'Completed'
			THEN S.Sale_Value
	   END), 2), 0) AS Average_Completed_Value
FROM Sales_Employees E
LEFT JOIN Employee_Sales S
	ON E.Employee_ID = S.Employee_ID
GROUP BY E.Employee_ID, E.Employee_Name;


-- =========================================================
-- Q5
-- TRIGGER — ADVANCED AUDITING
-- =========================================================

-- Create an AFTER UPDATE trigger
-- on Employee_Sales.
--
-- Requirements:
--
-- 1. When Sale_Value OR Sale_Status changes,
--    insert one record into Sales_Audit.
--
-- 2. Record:
--
--    Sale_ID
--    OLD.Sale_Value
--    NEW.Sale_Value
--    OLD.Sale_Status
--    NEW.Sale_Status
--
-- 3. Set Action_Type = 'UPDATE'.
--
-- 4. Do NOT insert an audit row if neither
--    Sale_Value nor Sale_Status changed.
--
-- 5. Use OLD and NEW references.
--
-- 6. Use NULL-safe comparison (<=>).
--
-- 7. Changes to other columns, such as
--    Sale_Date, must NOT generate
--    an audit record.
--
-- =========================================================
-- TEST 1 — VALUE CHANGE
-- =========================================================

-- UPDATE Employee_Sales
-- SET Sale_Value = 5500
-- WHERE Sale_ID = 5015;


-- =========================================================
-- TEST 2 — STATUS CHANGE
-- =========================================================

-- UPDATE Employee_Sales
-- SET Sale_Status = 'Cancelled'
-- WHERE Sale_ID = 5016;


-- =========================================================
-- TEST 3 — NO CHANGE
-- =========================================================

-- UPDATE Employee_Sales
-- SET Sale_Value = 5500
-- WHERE Sale_ID = 5015;


-- =========================================================
-- TEST 4 — UNMONITORED COLUMN CHANGE
-- =========================================================

-- UPDATE Employee_Sales
-- SET Sale_Date = '2025-02-12'
-- WHERE Sale_ID = 5015;


-- =========================================================
-- VERIFY AUDIT
-- =========================================================

-- SELECT * FROM Sales_Audit;

-- =========================================================
-- EXPECTED BEHAVIOUR
-- =========================================================

-- Test 1: Insert one audit record.
--
-- Test 2: Insert one audit record.
--
-- Test 3: Do NOT insert an audit record.
--
-- Test 4: Do NOT insert an audit record.
--
-- Total expected audit records = 2
--
-- Return:
-- CREATE TRIGGER statement
-- and test results.

DELIMITER //

CREATE TRIGGER Sales_Audit_Update
AFTER UPDATE ON Employee_Sales
FOR EACH ROW
BEGIN
	IF NOT (OLD.Sale_Value <=> NEW.Sale_Value)
    OR NOT (OLD.Sale_Status <=> NEW.Sale_Status)
THEN
	INSERT INTO Sales_Audit (Sale_ID, Old_Value, New_Value, Old_Status, New_Status, Action_Type)
    VALUES (
		OLD.Sale_ID,
        OLD.Sale_Value,
        NEW.Sale_Value,
        OLD.Sale_Status,
        NEW.Sale_Status,
        'UPDATE'
        );
	END IF;
END //

DELIMITER ;


UPDATE Employee_Sales
SET Sale_Value = 5500
WHERE Sale_ID = 5015;


UPDATE Employee_Sales
SET Sale_Status = 'Cancelled'
WHERE Sale_ID = 5016;


UPDATE Employee_Sales
SET Sale_Value = 5500
WHERE Sale_ID = 5015;


UPDATE Employee_Sales
SET Sale_Date = '2025-02-12'
WHERE Sale_ID = 5015;

SELECT * FROM Sales_Audit;

-- =========================================================
-- END OF SESSION 17
-- =========================================================