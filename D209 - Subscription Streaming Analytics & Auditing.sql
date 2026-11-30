-- =========================================================
-- SESSION 12 — Subscription Streaming Analytics & Auditing
-- MySQL Daily SQL Practice
-- =========================================================

USE Daily_SQL;

-- =========================================================
-- TABLE 1 — SUBSCRIBERS
-- =========================================================

DROP TABLE IF EXISTS Subscription_Audit;
DROP TABLE IF EXISTS Subscription_Payments;
DROP TABLE IF EXISTS Subscribers;

CREATE TABLE Subscribers (
    Subscriber_ID INT PRIMARY KEY,
    Subscriber_Name VARCHAR(100),
    City VARCHAR(50),
    Signup_Date DATE
);

INSERT INTO Subscribers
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
-- TABLE 2 — SUBSCRIPTION PAYMENTS
-- =========================================================

CREATE TABLE Subscription_Payments (
    Payment_ID INT PRIMARY KEY,
    Subscriber_ID INT,
    Payment_Date DATE,
    Plan_Name VARCHAR(50),
    Payment_Amount DECIMAL(10,2),
    Payment_Status VARCHAR(20),
    FOREIGN KEY (Subscriber_ID)
        REFERENCES Subscribers(Subscriber_ID)
);

INSERT INTO Subscription_Payments
VALUES
(1001,1,'2025-01-10','Basic',500,'Paid'),
(1002,1,'2025-01-11','Sports Addon',250,'Paid'),
(1003,1,'2025-01-12','Movies Addon',350,'Paid'),
(1004,1,'2025-03-01','Premium',1000,'Paid'),

(1005,2,'2025-01-20','Premium',1200,'Paid'),
(1006,2,'2025-02-15','Sports Addon',500,'Paid'),
(1007,2,'2025-04-01','Movies Addon',300,'Failed'),

(1008,3,'2025-01-25','Premium',1800,'Paid'),
(1009,3,'2025-01-26','Sports Addon',600,'Paid'),
(1010,3,'2025-01-27','Movies Addon',500,'Paid'),
(1011,3,'2025-05-01','Family',1400,'Paid'),

(1012,4,'2025-02-05','Basic',700,'Paid'),
(1013,4,'2025-03-05','Premium',1100,'Paid'),

(1014,5,'2025-02-20','Family',2500,'Paid'),
(1015,5,'2025-03-20','Premium',2000,'Paid'),

(1016,6,'2025-03-01','Basic',500,'Paid'),
(1017,6,'2025-03-02','Sports Addon',400,'Paid'),
(1018,6,'2025-03-03','Movies Addon',300,'Paid'),

(1019,7,'2025-04-01','Premium',1100,'Paid'),
(1020,7,'2025-05-01','Family',1400,'Paid'),

(1021,8,'2025-04-10','Basic',600,'Paid'),
(1022,8,'2025-06-01','Premium',900,'Paid'),

(1023,9,'2025-04-15','Basic',350,'Paid'),
(1024,9,'2025-04-16','Sports Addon',450,'Paid'),
(1025,9,'2025-04-17','Movies Addon',700,'Paid'),

(1026,10,'2025-05-05','Family',2200,'Paid'),
(1027,10,'2025-06-10','Premium',1800,'Paid');

-- =========================================================
-- TABLE 3 — SUBSCRIPTION AUDIT
-- =========================================================

CREATE TABLE Subscription_Audit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Payment_ID INT,
    Old_Amount DECIMAL(10,2),
    New_Amount DECIMAL(10,2),
    Old_Status VARCHAR(20),
    New_Status VARCHAR(20),
    Action_Type VARCHAR(20),
    Changed_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- VIEW THE DATA
-- =========================================================

SELECT * FROM Subscribers;
SELECT * FROM Subscription_Payments;
SELECT * FROM Subscription_Audit;

-- =========================================================
-- Q1
-- DATE LOGIC
-- =========================================================

-- Find subscribers who made another payment
-- within 2 days of their previous payment.
--
-- Return:
-- Subscriber_ID
-- Subscriber_Name

WITH CTE AS (
	SELECT S.Subscriber_ID, S.Subscriber_Name, P.Payment_Date,
		   LAG(P.Payment_Date) OVER(PARTITION BY S.Subscriber_ID
           ORDER BY P.Payment_Date, P.Payment_ID) AS Previous
	FROM Subscribers S
    INNER JOIN Subscription_Payments P
		ON S.Subscriber_ID = P.Subscriber_ID
),
CTE2 AS (
	SELECT *,
		   DATEDIFF(Payment_Date, Previous) AS Gap_Days
	FROM CTE
)
SELECT DISTINCT Subscriber_ID, Subscriber_Name
FROM CTE2
WHERE Gap_Days <= 2;


-- =========================================================
-- Q2
-- COHORT ANALYSIS
-- =========================================================

-- For each cohort month, find:
-- Total_Subscribers
-- Total_Subscription_Revenue
--
-- Definition:
-- A subscriber's cohort month is the month
-- of their first payment date.
--
-- Return:
-- Cohort_Month
-- Total_Subscribers
-- Total_Subscription_Revenue

WITH CTE AS (
	SELECT Subscriber_ID,
		   MIN(Payment_Date) AS First_
	FROM Subscription_Payments
    GROUP BY Subscriber_ID
),
CTE2 AS (
	SELECT *,
		   DATE_FORMAT(First_, '%Y-%m') AS Cohort_Month
	FROM CTE
)
SELECT C.Cohort_Month,
	   COUNT(DISTINCT P.Subscriber_ID) AS Total_Subscribers,
       COALESCE(SUM(P.Payment_Amount), 0) AS Total_Subscription_Revenue
FROM CTE2 C
LEFT JOIN Subscription_Payments P
	ON C.Subscriber_ID = P.Subscriber_ID
GROUP BY C.Cohort_Month;


-- =========================================================
-- Q3
-- GAP & ISLAND
-- =========================================================

-- Find the start date and end date of each
-- subscriber's current payment streak.
--
-- Definition:
-- Current streak = streak containing the
-- subscriber's most recent payment date.
--
-- Note:
-- Ignore duplicate payment dates if a
-- subscriber has multiple payments on
-- the same day.
--
-- Return:
-- Subscriber_ID
-- Subscriber_Name
-- Current_Streak
-- Start_Date
-- End_Date
--
-- Return only subscribers whose
-- Current_Streak >= 3.

WITH CTE AS (
	SELECT DISTINCT S.Subscriber_ID, S.Subscriber_Name, P.Payment_Date
    FROM Subscribers S
    INNER JOIN Subscription_Payments P
		ON S.Subscriber_ID = P.Subscriber_ID
),
CTE2 AS (
	SELECT *,
		   DENSE_RANK() OVER(PARTITION BY Subscriber_ID
           ORDER BY Payment_Date) AS RN
	FROM CTE
),
CTE3 AS (
	SELECT *,
		   DATE_SUB(Payment_Date, INTERVAL RN DAY) AS GK
	FROM CTE2
),
CTE4 AS (
	SELECT Subscriber_ID, Subscriber_Name,
		   COUNT(*) AS Streak,
           MIN(Payment_Date) AS Start_Date,
           MAX(Payment_Date) AS End_Date
	FROM CTE3
    GROUP BY Subscriber_ID, Subscriber_Name, GK
),
CTE5 AS (
	SELECT *,
		   DENSE_RANK() OVER(PARTITION BY Subscriber_ID
           ORDER BY End_Date DESC) AS D_Rank
	FROM CTE4
)
SELECT Subscriber_ID, Subscriber_Name, Streak AS Current_Streak,
	   Start_Date, End_Date
FROM CTE5
WHERE Streak >=3
AND D_Rank = 1;


-- =========================================================
-- Q4
-- CASE STATEMENT
-- =========================================================

-- Categorize subscribers based on paid
-- subscription revenue.
--
-- Platinum : Revenue >= 6000
-- Gold     : Revenue >= 4000
-- Silver   : Revenue >= 1800
-- Bronze   : Revenue < 1800
--
-- Return:
-- Subscriber_ID
-- Subscriber_Name
-- Total_Revenue
-- Subscriber_Category

WITH CTE AS (
	SELECT S.Subscriber_ID, S.Subscriber_Name,
		   COALESCE(SUM(P.Payment_Amount), 0) AS Total_Revenue
	FROM Subscribers S
    LEFT JOIN Subscription_Payments P
		ON S.Subscriber_ID = P.Subscriber_ID
		AND P.Payment_Status = 'Paid'
    GROUP BY S.Subscriber_ID, S.Subscriber_Name
)
SELECT Subscriber_ID, Subscriber_Name, Total_Revenue,

	   CASE 
			WHEN Total_Revenue >= 6000 THEN 'Platinum'
       
			WHEN Total_Revenue >= 4000 THEN 'Gold'
            
            WHEN Total_Revenue >= 1800 THEN 'Silver'
            
            ELSE 'Bronze'
	   END AS Subscriber_Category
FROM CTE;


-- =========================================================
-- Q5
-- TRIGGER
-- =========================================================

-- Create a MySQL AFTER UPDATE trigger
-- on Subscription_Payments.
--
-- Requirements:
--
-- 1. When Payment_Amount OR Payment_Status changes,
--    insert one record into Subscription_Audit.
--
-- 2. Record:
--    Payment_ID
--    OLD.Payment_Amount
--    NEW.Payment_Amount
--    OLD.Payment_Status
--    NEW.Payment_Status
--
-- 3. Set Action_Type = 'UPDATE'
--
-- 4. Do NOT insert an audit row if neither
--    Payment_Amount nor Payment_Status changed.
--
-- 5. Use OLD and NEW references.
--
-- Test your trigger:
--
-- UPDATE Subscription_Payments
-- SET Payment_Amount = 3500
-- WHERE Payment_ID = 1014;
--
-- Verify:
--
-- SELECT * FROM Subscription_Audit;
--
-- Return:
-- CREATE TRIGGER statement
-- and test results.

DELIMITER //

CREATE TRIGGER Subscription_Audit_Update
AFTER UPDATE ON Subscription_Payments
FOR EACH ROW
BEGIN
	IF OLD.Payment_Amount <> NEW.Payment_Amount
	OR OLD.Payment_Status <> NEW.Payment_Status
THEN
	INSERT INTO Subscription_Audit (Payment_ID, Old_Amount, New_Amount, Old_Status, New_Status, Action_Type)
    VALUES (
		OLD.Payment_ID,
        OLD.Payment_Amount,
        NEW.Payment_Amount,
        OLD.Payment_Status,
        NEW.Payment_Status,
        'UPDATE'
        );
	END IF;
END //

DELIMITER ;


UPDATE Subscription_Payments
SET Payment_Amount = 3500
WHERE Payment_ID = 1014;

SELECT * FROM Subscription_Audit;