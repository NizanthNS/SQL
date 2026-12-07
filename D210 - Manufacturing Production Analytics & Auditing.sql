-- =========================================================
-- SESSION 13 — Manufacturing Production Analytics & Auditing
-- MySQL Daily SQL Practice
-- =========================================================

USE Daily_SQL;

-- =========================================================
-- TABLE 1 — SUPERVISORS
-- =========================================================

DROP TABLE IF EXISTS Production_Audit;
DROP TABLE IF EXISTS Production_Batches;
DROP TABLE IF EXISTS Supervisors;

CREATE TABLE Supervisors (
    Supervisor_ID INT PRIMARY KEY,
    Supervisor_Name VARCHAR(100),
    Plant_Location VARCHAR(50),
    Join_Date DATE
);

INSERT INTO Supervisors
VALUES
(1,'Alexander Reed','London','2025-01-05'),
(2,'Charlotte Evans','Toronto','2025-01-10'),
(3,'Benjamin Scott','Sydney','2025-01-18'),
(4,'Emily Richardson','Berlin','2025-02-01'),
(5,'Lucas Foster','Paris','2025-02-12'),
(6,'Olivia Hughes','London','2025-02-20'),
(7,'James Murphy','Toronto','2025-03-05'),
(8,'Ava Peterson','Sydney','2025-03-10'),
(9,'Liam Cooper','Berlin','2025-03-18'),
(10,'Sophia Ward','Paris','2025-04-01');

-- =========================================================
-- TABLE 2 — PRODUCTION BATCHES
-- =========================================================

CREATE TABLE Production_Batches (
    Batch_ID INT PRIMARY KEY,
    Supervisor_ID INT,
    Production_Date DATE,
    Product_Type VARCHAR(50),
    Production_Value DECIMAL(10,2),
    Batch_Status VARCHAR(20),
    FOREIGN KEY (Supervisor_ID)
        REFERENCES Supervisors(Supervisor_ID)
);

INSERT INTO Production_Batches
VALUES
(1001,1,'2025-01-10','Electronics',800,'Completed'),
(1002,1,'2025-01-11','Accessories',400,'Completed'),
(1003,1,'2025-01-12','Electronics',600,'Completed'),
(1004,1,'2025-03-01','Furniture',1200,'Completed'),

(1005,2,'2025-01-20','Furniture',1000,'Completed'),
(1006,2,'2025-02-15','Electronics',700,'Completed'),
(1007,2,'2025-04-01','Accessories',300,'Rejected'),

(1008,3,'2025-01-25','Electronics',1800,'Completed'),
(1009,3,'2025-01-26','Accessories',700,'Completed'),
(1010,3,'2025-01-27','Furniture',600,'Completed'),
(1011,3,'2025-05-01','Electronics',1500,'Completed'),

(1012,4,'2025-02-05','Furniture',900,'Completed'),
(1013,4,'2025-03-05','Electronics',1100,'Completed'),

(1014,5,'2025-02-20','Electronics',2500,'Completed'),
(1015,5,'2025-03-20','Furniture',2200,'Completed'),

(1016,6,'2025-03-01','Accessories',500,'Completed'),
(1017,6,'2025-03-02','Electronics',600,'Completed'),
(1018,6,'2025-03-03','Furniture',700,'Completed'),

(1019,7,'2025-04-01','Electronics',1200,'Completed'),
(1020,7,'2025-05-01','Furniture',1400,'Completed'),

(1021,8,'2025-04-10','Accessories',650,'Completed'),
(1022,8,'2025-06-01','Electronics',900,'Completed'),

(1023,9,'2025-04-15','Furniture',450,'Completed'),
(1024,9,'2025-04-16','Electronics',550,'Completed'),
(1025,9,'2025-04-17','Accessories',800,'Completed'),

(1026,10,'2025-05-05','Electronics',2400,'Completed'),
(1027,10,'2025-06-10','Furniture',1800,'Completed');

-- =========================================================
-- TABLE 3 — PRODUCTION AUDIT
-- =========================================================

CREATE TABLE Production_Audit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Batch_ID INT,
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

SELECT * FROM Supervisors;
SELECT * FROM Production_Batches;
SELECT * FROM Production_Audit;

-- =========================================================
-- Q1
-- DATE LOGIC
-- =========================================================

-- Find supervisors who managed another batch
-- within 2 days of their previous batch.
--
-- Return:
-- Supervisor_ID
-- Supervisor_Name

WITH CTE AS (
	SELECT S.Supervisor_ID, S.Supervisor_Name, P.Production_Date,
		   LAG(P.Production_Date) OVER(PARTITION BY S.Supervisor_ID
           ORDER BY P.Production_Date, P.Batch_ID) AS Previous
	FROM Supervisors S
    INNER JOIN Production_Batches P
		ON S.Supervisor_ID = P.Supervisor_ID
),
CTE2 AS (
	SELECT *,
		   DATEDIFF(Production_Date, Previous) AS Gap_Days
	FROM CTE
)
SELECT DISTINCT Supervisor_ID, Supervisor_Name
FROM CTE2
WHERE Gap_Days <= 2;


-- =========================================================
-- Q2
-- COHORT ANALYSIS
-- =========================================================

-- For each cohort month, find:
-- Total_Supervisors
-- Total_Production_Value
--
-- Definition:
-- A supervisor's cohort month is the month
-- of their first production batch date.
--
-- Return:
-- Cohort_Month
-- Total_Supervisors
-- Total_Production_Value

WITH CTE AS (
	SELECT Supervisor_ID,
		   MIN(Production_Date) AS First_
	FROM Production_Batches
    GROUP BY Supervisor_ID
),
CTE2 AS (
	SELECT *,
		   DATE_FORMAT(First_, '%Y-%m') AS Cohort_Month
	FROM CTE
)
SELECT C.Cohort_Month,
	   COUNT(DISTINCT P.Supervisor_ID) AS Total_Supervisors,
       COALESCE(SUM(P.Production_Value), 0) AS Total_Production_Value
FROM CTE2 C
LEFT JOIN Production_Batches P
	ON C.Supervisor_ID = P.Supervisor_ID
GROUP BY C.Cohort_Month;


-- =========================================================
-- Q3
-- GAP & ISLAND
-- =========================================================

-- Find the start date and end date of each
-- supervisor's current production streak.
--
-- Definition:
-- Current streak = streak containing the
-- supervisor's most recent production date.
--
-- Note:
-- Ignore duplicate production dates if a
-- supervisor manages multiple batches on
-- the same day.
--
-- Return:
-- Supervisor_ID
-- Supervisor_Name
-- Current_Streak
-- Start_Date
-- End_Date
--
-- Return only supervisors whose
-- Current_Streak >= 3.

WITH CTE AS (
	SELECT DISTINCT S.Supervisor_ID, S.Supervisor_Name, P.Production_Date
    FROM Supervisors S
    INNER JOIN Production_Batches P
		ON S.Supervisor_ID = P.Supervisor_ID
),
CTE2 AS (
	SELECT *,
		   DENSE_RANK() OVER(PARTITION BY Supervisor_ID
           ORDER BY Production_Date) AS RN
	FROM CTE
),
CTE3 AS (
	SELECT *,
		   DATE_SUB(Production_Date, INTERVAL RN DAY) AS GK
	FROM CTE2
),
CTE4 AS (
	SELECT Supervisor_ID, Supervisor_Name,
		   COUNT(*) AS Streak,
           MIN(Production_Date) AS Start_Date,
           MAX(Production_Date) AS End_Date
	FROM CTE3
    GROUP BY Supervisor_ID, Supervisor_Name, GK
),
CTE5 AS (
	SELECT *,
		   DENSE_RANK() OVER(PARTITION BY Supervisor_ID
           ORDER BY End_Date DESC) AS D_Rank
	FROM CTE4
)
SELECT Supervisor_ID, Supervisor_Name, Streak AS Current_Streak,
	   Start_Date, End_Date
FROM CTE5
WHERE Streak >=3
AND D_Rank = 1;


-- =========================================================
-- Q4
-- CASE STATEMENT
-- =========================================================

-- Categorize supervisors based on completed
-- production value.
--
-- Platinum : Value >= 7000
-- Gold     : Value >= 4500
-- Silver   : Value >= 2000
-- Bronze   : Value < 2000
--
-- Return:
-- Supervisor_ID
-- Supervisor_Name
-- Total_Value
-- Supervisor_Category

WITH CTE AS (
	SELECT S.Supervisor_ID, S.Supervisor_Name,
		   COALESCE(SUM(P.Production_Value), 0) AS Total_Value
	FROM Supervisors S
    LEFT JOIN Production_Batches P
		ON S.Supervisor_ID = P.Supervisor_ID
		AND P.Batch_Status = 'Completed'
    GROUP BY S.Supervisor_ID, S.Supervisor_Name
)
SELECT Supervisor_ID, Supervisor_Name, Total_Value,

	   CASE 
			WHEN Total_Value >= 7000 THEN 'Platinum'
       
			WHEN Total_Value >= 4500 THEN 'Gold'
            
            WHEN Total_Value >= 2000 THEN 'Silver'
            
            ELSE 'Bronze'
	   END AS Supervisor_Category
FROM CTE;


-- =========================================================
-- Q5
-- TRIGGER
-- =========================================================

-- Create a MySQL AFTER UPDATE trigger
-- on Production_Batches.
--
-- Requirements:
--
-- 1. When Production_Value OR Batch_Status changes,
--    insert one record into Production_Audit.
--
-- 2. Record:
--    Batch_ID
--    OLD.Production_Value
--    NEW.Production_Value
--    OLD.Batch_Status
--    NEW.Batch_Status
--
-- 3. Set Action_Type = 'UPDATE'
--
-- 4. Do NOT insert an audit row if neither
--    Production_Value nor Batch_Status changed.
--
-- 5. Use OLD and NEW references.
--
-- Test your trigger:
--
-- UPDATE Production_Batches
-- SET Production_Value = 4000
-- WHERE Batch_ID = 1014;
--
-- Verify:
--
-- SELECT * FROM Production_Audit;
--
-- Return:
-- CREATE TRIGGER statement
-- and test results.

DELIMITER //

CREATE TRIGGER Production_Update_Audit
AFTER UPDATE ON Production_Batches
FOR EACH ROW
BEGIN
	IF OLD.Production_Value <> NEW.Production_Value
    OR OLD.Batch_Status <> NEW.Batch_Status
THEN 
	INSERT INTO Production_Audit (Batch_ID, Old_Value, New_Value, Old_Status, New_Status, Action_Type)
    VALUES (
		OLD.Batch_ID,
        OLD.Production_Value,
        NEW.Production_Value,
        OLD.Batch_Status,
        NEW.Batch_Status,
        'UPDATE'
        );
	END IF;
END //

DELIMITER ;


UPDATE Production_Batches
SET Production_Value = 4000
WHERE Batch_ID = 1014;

SELECT * FROM Production_Audit;