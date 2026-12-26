-- =========================================================
-- SESSION 16 — Hotel Booking Analytics & Auditing
-- MySQL Daily SQL Practice
-- =========================================================

USE Daily_SQL;

-- =========================================================
-- CLEANUP
-- =========================================================

DROP TABLE IF EXISTS Booking_Audit;
DROP TABLE IF EXISTS Hotel_Bookings;
DROP TABLE IF EXISTS Hotel_Guests;

-- =========================================================
-- TABLE 1 — HOTEL GUESTS
-- =========================================================

CREATE TABLE Hotel_Guests (
    Guest_ID INT PRIMARY KEY,
    Guest_Name VARCHAR(100),
    City VARCHAR(50),
    Registration_Date DATE
);

INSERT INTO Hotel_Guests VALUES
(1,'Alexander Reed','London','2025-01-05'),
(2,'Charlotte Evans','Toronto','2025-01-10'),
(3,'Benjamin Scott','Sydney','2025-01-15'),
(4,'Emily Richardson','Berlin','2025-01-20'),
(5,'Lucas Foster','Paris','2025-02-01'),
(6,'Olivia Hughes','London','2025-02-10'),
(7,'James Murphy','Toronto','2025-02-15'),
(8,'Ava Peterson','Sydney','2025-03-01'),
(9,'Liam Cooper','Berlin','2025-03-10'),
(10,'Sophia Ward','Paris','2025-03-15'),
(11,'Noah Bennett','London','2025-04-01'),
(12,'Isabella Turner','Toronto','2025-04-10'),
(13,'Ethan Walker','Sydney','2025-04-15');

-- =========================================================
-- TABLE 2 — HOTEL BOOKINGS
-- =========================================================

CREATE TABLE Hotel_Bookings (
    Booking_ID INT PRIMARY KEY,
    Guest_ID INT,
    Booking_Date DATE,
    Check_In_Date DATE,
    Booking_Value DECIMAL(10,2),
    Booking_Status VARCHAR(20),
    FOREIGN KEY (Guest_ID)
    REFERENCES Hotel_Guests(Guest_ID)
);

INSERT INTO Hotel_Bookings VALUES
(4001,1,'2025-01-10','2025-01-15',1200,'Completed'),
(4002,1,'2025-01-11','2025-01-16',1800,'Completed'),
(4003,1,'2025-01-12','2025-01-17',1500,'Completed'),
(4004,1,'2025-03-10','2025-03-15',2500,'Completed'),

(4005,2,'2025-01-15','2025-01-20',3000,'Completed'),
(4006,2,'2025-02-15','2025-02-20',2000,'Completed'),
(4007,2,'2025-04-01','2025-04-05',800,'Cancelled'),

(4008,3,'2025-01-20','2025-01-25',3500,'Completed'),
(4009,3,'2025-01-21','2025-01-26',1500,'Completed'),
(4010,3,'2025-05-01','2025-05-05',2800,'Completed'),

(4011,4,'2025-02-01','2025-02-05',1000,'Completed'),
(4012,4,'2025-02-02','2025-02-06',1200,'Completed'),
(4013,4,'2025-02-03','2025-02-07',1400,'Completed'),

(4014,5,'2025-02-10','2025-02-15',4500,'Completed'),
(4015,5,'2025-03-20','2025-03-25',4000,'Completed'),

(4016,6,'2025-03-01','2025-03-05',700,'Completed'),
(4017,6,'2025-03-02','2025-03-06',900,'Completed'),
(4018,6,'2025-03-03','2025-03-07',1100,'Completed'),

(4019,7,'2025-04-01','2025-04-05',1600,'Completed'),
(4020,7,'2025-05-01','2025-05-05',2400,'Completed'),

(4021,8,'2025-04-10','2025-04-15',850,'Completed'),
(4022,8,'2025-06-01','2025-06-05',1350,'Completed'),

(4023,9,'2025-04-15','2025-04-20',600,'Completed'),
(4024,9,'2025-04-16','2025-04-21',800,'Completed'),
(4025,9,'2025-04-17','2025-04-22',1000,'Completed'),

(4026,10,'2025-05-05','2025-05-10',5000,'Completed'),
(4027,10,'2025-06-10','2025-06-15',3500,'Completed'),

(4028,11,'2025-05-10','2025-05-15',1200,'Completed'),
(4029,11,'2025-05-11','2025-05-16',1700,'Completed'),
(4030,11,'2025-05-12','2025-05-17',2200,'Completed'),

(4031,12,'2025-05-20','2025-05-25',2000,'Completed'),
(4032,12,'2025-06-15','2025-06-20',2500,'Completed'),

(4033,1,'2025-03-10','2025-03-18',2500,'Completed'),
(4034,5,'2025-04-01','2025-04-05',4000,'Cancelled'),
(4035,8,'2025-06-01','2025-06-08',1350,'Completed'),
(4036,12,'2025-07-01','2025-07-05',3000,'Cancelled');

-- Guest 13 has no bookings.

-- =========================================================
-- TABLE 3 — BOOKING AUDIT
-- =========================================================

CREATE TABLE Booking_Audit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Booking_ID INT,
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

SELECT * FROM Hotel_Guests;
SELECT * FROM Hotel_Bookings;
SELECT * FROM Booking_Audit;


-- =========================================================
-- Q1
-- WINDOW FUNCTION + RANKING
-- =========================================================

-- Find the top 2 DISTINCT completed booking values
-- for each guest.
--
-- Return:
-- Guest_ID
-- Guest_Name
-- Booking_ID
-- Booking_Value
-- Booking_Rank
--
-- Requirements:
--
-- 1. Consider only completed bookings.
--
-- 2. Use DENSE_RANK().
--
-- 3. Rank bookings by Booking_Value DESC.
--
-- 4. Return bookings ranked 1 or 2.
--
-- 5. If multiple bookings have the same value,
--    they must receive the same rank.
--
-- 6. Include all tied bookings within
--    the top 2 distinct values.
--
-- 7. Exclude guests without completed bookings.

SELECT Guest_ID, Guest_Name, Booking_ID, Booking_Value, DR AS Booking_Rank
FROM (
	SELECT G.Guest_ID, G.Guest_Name, B.Booking_ID, B.Booking_Value,
		   DENSE_RANK() OVER(PARTITION BY G.Guest_ID
           ORDER BY B.Booking_Value DESC) AS DR
	FROM Hotel_Guests G
    INNER JOIN Hotel_Bookings B
		ON G.Guest_ID = B.Guest_ID
	WHERE B.Booking_Status = 'Completed'
)D
WHERE DR <= 2;


-- =========================================================
-- Q2
-- CASE STATEMENT
-- =========================================================

-- Categorize guests based on their total
-- completed booking value.
--
-- Guest categories:
--
-- Diamond  : Total_Value >= 9000
-- Platinum : Total_Value >= 6000
-- Gold     : Total_Value >= 3500
-- Silver   : Total_Value >= 1500
-- Bronze   : Total_Value < 1500
--
-- Return:
-- Guest_ID
-- Guest_Name
-- Total_Value
-- Guest_Category
--
-- Requirements:
--
-- 1. Calculate total completed booking value.
--
-- 2. Ignore cancelled bookings.
--
-- 3. Use CASE WHEN.
--
-- 4. Include guests with no bookings.
--
-- 5. Guests with no completed bookings
--    must have Total_Value = 0.
--
-- 6. Use LEFT JOIN and COALESCE().
--
-- 7. Ensure guests with only cancelled
--    bookings are not excluded.

WITH CTE AS (
	SELECT G.Guest_ID, G.Guest_Name,
		   COALESCE(SUM(B.Booking_Value), 0) AS Total_Value
	FROM Hotel_Guests G
    LEFT JOIN Hotel_Bookings B
		ON G.Guest_ID = B.Guest_ID
		AND B.Booking_Status = 'Completed'
    GROUP BY G.Guest_ID, G.Guest_Name
)
SELECT Guest_ID, Guest_Name, Total_Value,
	   CASE 
			WHEN Total_Value >= 9000 THEN 'Diamond'
            
            WHEN Total_Value >= 6000 THEN 'Platinum'
            
            WHEN Total_Value >= 3500 THEN 'Gold'
            
            WHEN Total_Value >= 1500 THEN 'Silver'
			
            ELSE 'Bronze'
	  END AS Guest_Category
FROM CTE;


-- =========================================================
-- Q3
-- GAP & ISLAND
-- =========================================================

-- Find guests whose CURRENT booking streak
-- contains at least 3 consecutive days.
--
-- Definition:
--
-- Current streak = The streak containing
-- the guest's most recent booking date.
--
-- Return:
-- Guest_ID
-- Guest_Name
-- Current_Streak
-- Start_Date
-- End_Date
--
-- Requirements:
--
-- 1. Consider all bookings regardless of status.
--
-- 2. Ignore duplicate booking dates.
--
-- 3. Use ROW_NUMBER().
--
-- 4. Use DATE_SUB() to generate grouping keys.
--
-- 5. Identify consecutive booking dates.
--
-- 6. Return only the most recent streak
--    for each guest.
--
-- 7. Return only guests whose current
--    streak contains at least 3 days.
--
-- 8. Do not return an older streak even
--    if it contains 3 or more days.

WITH CTE AS (
	SELECT DISTINCT G.Guest_ID, G.Guest_Name, B.Booking_Date
	FROM Hotel_Guests G
    INNER JOIN Hotel_Bookings B
		ON G.Guest_ID = B.Guest_ID
),
CTE2 AS (
	SELECT *,
		   ROW_NUMBER() OVER(PARTITION BY Guest_ID
           ORDER BY Booking_Date) AS RN
	FROM CTE
),
CTE3 AS (
	SELECT *,
		   DATE_SUB(Booking_Date, INTERVAL RN DAY) AS GK
	FROM CTE2
),
CTE4 AS (
	SELECT Guest_ID, Guest_Name,
		   COUNT(*) AS Streak,
           MIN(Booking_Date) AS Start_Date,
           MAX(Booking_Date) AS End_Date
	FROM CTE3
    GROUP BY Guest_ID, Guest_Name, GK
),
CTE5 AS (
	SELECT *,
		   ROW_NUMBER() OVER(PARTITION BY Guest_ID
           ORDER BY End_Date DESC) AS Row_Num
	FROM CTE4
)
SELECT Guest_ID, Guest_Name, Streak AS Current_Streak,
	   Start_Date, End_Date
FROM CTE5
WHERE Streak >= 3
AND Row_Num = 1;


-- =========================================================
-- Q4
-- CONDITIONAL AGGREGATION
-- =========================================================

-- Generate a hotel guest booking report.
--
-- For every guest, calculate:
--
-- Total_Bookings
-- Completed_Bookings
-- Cancelled_Bookings
-- Completed_Value
-- Cancelled_Value
-- Average_Completed_Value
--
-- Return:
-- Guest_ID
-- Guest_Name
-- Total_Bookings
-- Completed_Bookings
-- Cancelled_Bookings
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
--    booking values separately.
--
-- 4. Calculate average booking value
--    using only completed bookings.
--
-- 5. Include guests with no bookings.
--
-- 6. Return zero instead of NULL for
--    missing counts, totals and averages.
--
-- 7. Round Average_Completed_Value
--    to 2 decimal places.

SELECT G.Guest_ID, G.Guest_Name,
	   COALESCE(COUNT(B.Booking_ID), 0) AS Total_Bookings,
       COALESCE(SUM(
       CASE
			WHEN B.Booking_Status = 'Completed'
			THEN 1
            ELSE 0
	   END), 0) AS Completed_Bookings,
       COALESCE(SUM(
       CASE
			WHEN B.Booking_Status = 'Cancelled'
			THEN 1
            ELSE 0
	   END), 0) AS Cancelled_Bookings,
       COALESCE(SUM(
       CASE
			WHEN B.Booking_Status = 'Completed'
			THEN B.Booking_Value
            ELSE 0
	   END), 0) AS Completed_Value,
       COALESCE(SUM(
       CASE
			WHEN B.Booking_Status = 'Cancelled'
			THEN B.Booking_Value
            ELSE 0
	   END), 0) AS Cancelled_Value,
       COALESCE(ROUND(AVG(
       CASE
			WHEN B.Booking_Status = 'Completed'
			THEN B.Booking_Value
	   END), 2), 0) AS Average_Completed_Value
FROM Hotel_Guests G
LEFT JOIN Hotel_Bookings B
	ON G.Guest_ID = B.Guest_ID
GROUP BY G.Guest_ID, G.Guest_Name;


-- =========================================================
-- Q5
-- TRIGGER — ADVANCED AUDITING
-- =========================================================

-- Create an AFTER UPDATE trigger
-- on Hotel_Bookings.
--
-- Requirements:
--
-- 1. When Booking_Value OR Booking_Status changes,
--    insert one record into Booking_Audit.
--
-- 2. Record:
--
--    Booking_ID
--    OLD.Booking_Value
--    NEW.Booking_Value
--    OLD.Booking_Status
--    NEW.Booking_Status
--
-- 3. Set Action_Type = 'UPDATE'.
--
-- 4. Do NOT insert an audit row if neither
--    Booking_Value nor Booking_Status changed.
--
-- 5. Use OLD and NEW references.
--
-- 6. Use NULL-safe comparison (<=>).
--
-- 7. Changes to other columns, such as
--    Check_In_Date, must NOT generate
--    an audit record.
--
-- =========================================================
-- TEST 1 — VALUE CHANGE
-- =========================================================

-- UPDATE Hotel_Bookings
-- SET Booking_Value = 5500
-- WHERE Booking_ID = 4014;


-- =========================================================
-- TEST 2 — STATUS CHANGE
-- =========================================================

-- UPDATE Hotel_Bookings
-- SET Booking_Status = 'Cancelled'
-- WHERE Booking_ID = 4015;


-- =========================================================
-- TEST 3 — NO CHANGE
-- =========================================================

-- UPDATE Hotel_Bookings
-- SET Booking_Value = 5500
-- WHERE Booking_ID = 4014;


-- =========================================================
-- TEST 4 — UNMONITORED COLUMN CHANGE
-- =========================================================

-- UPDATE Hotel_Bookings
-- SET Check_In_Date = '2025-02-16'
-- WHERE Booking_ID = 4014;


-- =========================================================
-- VERIFY AUDIT
-- =========================================================

-- SELECT * FROM Booking_Audit;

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

CREATE TRIGGER Booking_Audit_Update
AFTER UPDATE ON Hotel_Bookings
FOR EACH ROW
BEGIN
	IF NOT (OLD.Booking_Value <=> NEW.Booking_Value)
    OR NOT (OLD.Booking_Status <=> NEW.Booking_Status)
THEN
	INSERT INTO Booking_Audit (Booking_ID, Old_Value, New_Value, Old_Status, New_Status, Action_Type)
    VALUES (
		OLD.Booking_ID,
        OLD.Booking_Value,
        NEW.Booking_Value,
        OLD.Booking_Status,
        NEW.Booking_Status,
        'UPDATE'
        );
	END IF;
END //

DELIMITER ;


UPDATE Hotel_Bookings
SET Booking_Value = 5500
WHERE Booking_ID = 4014;


UPDATE Hotel_Bookings
SET Booking_Status = 'Cancelled'
WHERE Booking_ID = 4015;


UPDATE Hotel_Bookings
SET Booking_Value = 5500
WHERE Booking_ID = 4014;


UPDATE Hotel_Bookings
SET Check_In_Date = '2025-02-16'
WHERE Booking_ID = 4014;

SELECT * FROM Booking_Audit;

-- =========================================================
-- END OF SESSION 16
-- =========================================================