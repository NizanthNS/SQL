-- =========================================================
-- SESSION 14 — Logistics Delivery Performance Analytics
-- MySQL Daily SQL Practice
-- =========================================================

USE Daily_SQL;

DROP TABLE IF EXISTS Delivery_Audit;
DROP TABLE IF EXISTS Deliveries;
DROP TABLE IF EXISTS Drivers;

-- =========================================================
-- TABLE 1 — DRIVERS
-- =========================================================

CREATE TABLE Drivers (
    Driver_ID INT PRIMARY KEY,
    Driver_Name VARCHAR(100),
    Hub_City VARCHAR(50),
    Join_Date DATE
);

INSERT INTO Drivers VALUES
(1,'Ethan Walker','London','2025-01-05'),
(2,'Mia Carter','Toronto','2025-01-08'),
(3,'Noah Bennett','Sydney','2025-01-15'),
(4,'Emma Hughes','Berlin','2025-01-20'),
(5,'Oliver Brooks','Paris','2025-02-02'),
(6,'Sophia Kelly','London','2025-02-10'),
(7,'Liam Sanders','Toronto','2025-02-18'),
(8,'Ava Price','Sydney','2025-03-01'),
(9,'James Griffin','Berlin','2025-03-10'),
(10,'Charlotte Reed','Paris','2025-03-20');

-- =========================================================
-- TABLE 2 — DELIVERIES
-- =========================================================

CREATE TABLE Deliveries (
    Delivery_ID INT PRIMARY KEY,
    Driver_ID INT,
    Delivery_Date DATE,
    Delivery_Value DECIMAL(10,2),
    Delivery_Status VARCHAR(20),
    FOREIGN KEY (Driver_ID)
    REFERENCES Drivers(Driver_ID)
);

INSERT INTO Deliveries VALUES
(2001,1,'2025-01-10',500,'Delivered'),
(2002,1,'2025-01-11',700,'Delivered'),
(2003,1,'2025-01-12',400,'Delivered'),
(2004,1,'2025-03-10',900,'Delivered'),
(2005,2,'2025-01-15',1200,'Delivered'),
(2006,2,'2025-02-15',600,'Delivered'),
(2007,2,'2025-04-01',300,'Returned'),
(2008,3,'2025-01-20',1500,'Delivered'),
(2009,3,'2025-01-21',800,'Delivered'),
(2010,3,'2025-05-01',1800,'Delivered'),
(2011,4,'2025-02-01',950,'Delivered'),
(2012,4,'2025-02-02',1050,'Delivered'),
(2013,4,'2025-02-03',1200,'Delivered'),
(2014,5,'2025-02-10',2500,'Delivered'),
(2015,5,'2025-03-20',2200,'Delivered'),
(2016,6,'2025-03-01',550,'Delivered'),
(2017,6,'2025-03-02',650,'Delivered'),
(2018,6,'2025-03-03',750,'Delivered'),
(2019,7,'2025-04-01',1000,'Delivered'),
(2020,7,'2025-05-01',1300,'Delivered'),
(2021,8,'2025-04-10',700,'Delivered'),
(2022,8,'2025-06-01',1000,'Delivered'),
(2023,9,'2025-04-15',450,'Delivered'),
(2024,9,'2025-04-16',650,'Delivered'),
(2025,9,'2025-04-17',850,'Delivered'),
(2026,10,'2025-05-05',2600,'Delivered'),
(2027,10,'2025-06-10',1900,'Delivered');

-- =========================================================
-- TABLE 3 — DELIVERY AUDIT
-- =========================================================

CREATE TABLE Delivery_Audit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Delivery_ID INT,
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

SELECT * FROM Drivers;
SELECT * FROM Deliveries;
SELECT * FROM Delivery_Audit;

-- =========================================================
-- Q1
-- WINDOW FUNCTION + RANKING
-- =========================================================

-- Find the highest delivery value made by each driver.
--
-- Return:
-- Driver_ID
-- Driver_Name
-- Delivery_ID
-- Delivery_Value
--
-- Requirement:
-- Use ROW_NUMBER()

WITH CTE AS (
	SELECT D.Driver_ID, D.Driver_Name, V.Delivery_ID, V.Delivery_Value,
		   ROW_NUMBER() OVER(PARTITION BY D.Driver_ID
           ORDER BY Delivery_Value DESC) AS RN
	FROM Drivers D
    INNER JOIN Deliveries V
		ON D.Driver_ID = V.Driver_ID
)
SELECT Driver_ID, Driver_Name, Delivery_ID, Delivery_Value
FROM CTE
WHERE RN = 1;


-- =========================================================
-- Q2
-- RUNNING TOTAL
-- =========================================================

-- For every driver, calculate cumulative
-- delivery value over time.
--
-- Return:
-- Driver_ID
-- Driver_Name
-- Delivery_Date
-- Delivery_Value
-- Running_Total
--
-- Requirement:
-- Use SUM() OVER()

SELECT D.Driver_ID, D.Driver_Name, V.Delivery_Date, V.Delivery_Value,
	   SUM(V.Delivery_Value) OVER(PARTITION BY D.Driver_ID
       ORDER BY V.Delivery_Date) AS Running_Total
FROM Drivers D
INNER JOIN Deliveries V
	ON D.Driver_ID = V.Driver_ID;


-- =========================================================
-- Q3
-- GAP & ISLAND
-- =========================================================

-- Find drivers whose latest delivery streak
-- contains at least 3 consecutive days.
--
-- Return:
-- Driver_ID
-- Driver_Name
-- Current_Streak
-- Start_Date
-- End_Date
--
-- Notes:
-- Ignore duplicate delivery dates.
-- Use Gap & Island logic.

WITH CTE AS (
	SELECT DISTINCT D.Driver_ID, D.Driver_Name, V.Delivery_Date
	FROM Drivers D
	INNER JOIN Deliveries V
		ON D.Driver_ID = V.Driver_ID
),
CTE2 AS (
	SELECT *,
		   ROW_NUMBER() OVER(PARTITION BY Driver_ID
           ORDER BY Delivery_Date) AS RN
	FROM CTE
),
CTE3 AS (
	SELECT *,
		   DATE_SUB(Delivery_Date, INTERVAL RN DAY) AS GK
	FROM CTE2
),
CTE4 AS (
	SELECT Driver_ID, Driver_Name,
		   COUNT(*) AS Streak,
		   MIN(Delivery_Date) AS Start_Date,
           MAX(Delivery_Date) AS End_Date
	FROM CTE3
    GROUP BY Driver_ID, Driver_Name, GK
),
CTE5 AS (
	SELECT *,
		   DENSE_RANK() OVER(PARTITION BY Driver_ID
           ORDER BY End_Date DESC) AS D_Rank
	FROM CTE4
)
SELECT Driver_ID, Driver_Name, Streak AS Current_Streak,
	   Start_Date, End_Date
FROM CTE5
WHERE Streak >= 3
AND D_Rank = 1;
    

-- =========================================================
-- Q4
-- CONDITIONAL AGGREGATION
-- =========================================================

-- For every driver calculate:
--
-- Total_Deliveries
-- Delivered_Count
-- Returned_Count
-- Delivered_Value
--
-- Return:
-- Driver_ID
-- Driver_Name
-- Total_Deliveries
-- Delivered_Count
-- Returned_Count
-- Delivered_Value
--
-- Requirement:
-- Use SUM(CASE WHEN ...)

SELECT D.Driver_ID, D.Driver_Name,
	   COUNT(V.Delivery_ID) AS Total_Deliveries,
       COUNT(
       CASE
			WHEN V.Delivery_Status = 'Delivered'
            THEN 1
	   END) AS Delivered_Count,
	   COUNT(
       CASE
			WHEN V.Delivery_Status = 'Returned'
            THEN 1
	   END) AS Returned_Count,
       SUM(
       CASE 
			WHEN V.Delivery_Status = 'Delivered'
            THEN V.Delivery_Value
            ELSE 0
		END) AS Delivered_Value
FROM Drivers D
INNER JOIN Deliveries V
	ON D.Driver_ID = V.Driver_ID
GROUP BY D.Driver_ID, D.Driver_Name;


-- =========================================================
-- Q5
-- TRIGGER
-- =========================================================

-- Create an AFTER UPDATE trigger
-- on Deliveries.
--
-- Requirements:
--
-- 1. When Delivery_Value OR Delivery_Status changes,
-- insert one record into Delivery_Audit.
--
-- 2. Record:
-- Delivery_ID
-- OLD.Delivery_Value
-- NEW.Delivery_Value
-- OLD.Delivery_Status
-- NEW.Delivery_Status
--
-- 3. Set Action_Type = 'UPDATE'
--
-- 4. Do NOT insert an audit row if neither
-- Delivery_Value nor Delivery_Status changed.
--
-- 5. Use OLD and NEW references.
--
-- Test:
--
-- UPDATE Deliveries
-- SET Delivery_Value = 3000
-- WHERE Delivery_ID = 2014;
--
-- Verify:
--
-- SELECT * FROM Delivery_Audit;
--
-- Return:
-- CREATE TRIGGER statement
-- and test results.

DELIMITER //

CREATE TRIGGER Delivery_Audit_Update
AFTER UPDATE ON Deliveries
FOR EACH ROW
BEGIN
	IF OLD.Delivery_Value <> NEW.Delivery_Value
    OR OLD.Delivery_Status <> NEW.Delivery_Status
THEN
	INSERT INTO Delivery_Audit(Delivery_ID, Old_Value, New_Value, Old_Status, New_Status, Action_Type)
    VALUES (
		OLD.Delivery_ID,
        OLD.Delivery_Value,
        NEW.Delivery_Value,
        OLD.Delivery_Status,
        NEW.Delivery_Status,
        'UPDATE'
		);
    END IF;
END //

DELIMITER ;

UPDATE Deliveries
SET Delivery_Value = 3000
WHERE Delivery_ID = 2014;

SELECT * FROM Delivery_Audit;