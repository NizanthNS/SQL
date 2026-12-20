-- =========================================================
-- SESSION 15 — E-Commerce Order Analytics & Auditing
-- MySQL Daily SQL Practice
-- =========================================================

USE Daily_SQL;

-- =========================================================
-- CLEANUP
-- =========================================================

DROP TABLE IF EXISTS Order_Audit;
DROP TABLE IF EXISTS Customer_Orders;
DROP TABLE IF EXISTS Customers;

-- =========================================================
-- TABLE 1 — CUSTOMERS
-- =========================================================

CREATE TABLE Customers (
    Customer_ID INT PRIMARY KEY,
    Customer_Name VARCHAR(100),
    City VARCHAR(50),
    Registration_Date DATE
);

INSERT INTO Customers VALUES
(1,'Alexander Morgan','London','2025-01-05'),
(2,'Charlotte Wilson','Toronto','2025-01-10'),
(3,'Benjamin Harris','Sydney','2025-01-15'),
(4,'Emily Thompson','Berlin','2025-01-20'),
(5,'Lucas Anderson','Paris','2025-02-01'),
(6,'Olivia Martin','London','2025-02-10'),
(7,'James Robinson','Toronto','2025-02-15'),
(8,'Sophia Clark','Sydney','2025-03-01'),
(9,'Liam Mitchell','Berlin','2025-03-10'),
(10,'Ava Campbell','Paris','2025-03-15'),
(11,'Noah Parker','London','2025-04-01'),
(12,'Isabella Turner','Toronto','2025-04-10');

-- =========================================================
-- TABLE 2 — CUSTOMER ORDERS
-- =========================================================

CREATE TABLE Customer_Orders (
    Order_ID INT PRIMARY KEY,
    Customer_ID INT,
    Order_Date DATE,
    Order_Value DECIMAL(10,2),
    Order_Status VARCHAR(20),
    FOREIGN KEY (Customer_ID)
    REFERENCES Customers(Customer_ID)
);

INSERT INTO Customer_Orders VALUES
(3001,1,'2025-01-10',1200,'Completed'),
(3002,1,'2025-01-11',800,'Completed'),
(3003,1,'2025-01-12',1500,'Completed'),
(3004,1,'2025-03-10',2000,'Completed'),

(3005,2,'2025-01-15',2500,'Completed'),
(3006,2,'2025-02-15',1800,'Completed'),
(3007,2,'2025-04-01',700,'Cancelled'),

(3008,3,'2025-01-20',3000,'Completed'),
(3009,3,'2025-01-21',1200,'Completed'),
(3010,3,'2025-05-01',2500,'Completed'),

(3011,4,'2025-02-01',900,'Completed'),
(3012,4,'2025-02-02',1100,'Completed'),
(3013,4,'2025-02-03',1300,'Completed'),

(3014,5,'2025-02-10',4000,'Completed'),
(3015,5,'2025-03-20',3500,'Completed'),

(3016,6,'2025-03-01',600,'Completed'),
(3017,6,'2025-03-02',800,'Completed'),
(3018,6,'2025-03-03',1000,'Completed'),

(3019,7,'2025-04-01',1500,'Completed'),
(3020,7,'2025-05-01',2200,'Completed'),

(3021,8,'2025-04-10',750,'Completed'),
(3022,8,'2025-06-01',1250,'Completed'),

(3023,9,'2025-04-15',500,'Completed'),
(3024,9,'2025-04-16',700,'Completed'),
(3025,9,'2025-04-17',900,'Completed'),

(3026,10,'2025-05-05',4500,'Completed'),
(3027,10,'2025-06-10',3200,'Completed'),

(3028,11,'2025-05-10',1000,'Completed'),
(3029,11,'2025-05-11',1500,'Completed'),
(3030,11,'2025-05-12',2000,'Completed'),

(3031,12,'2025-05-20',1800,'Completed'),
(3032,12,'2025-06-15',2200,'Completed');

-- =========================================================
-- TABLE 3 — ORDER AUDIT
-- =========================================================

CREATE TABLE Order_Audit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Order_ID INT,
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

SELECT * FROM Customers;
SELECT * FROM Customer_Orders;
SELECT * FROM Order_Audit;


-- =========================================================
-- Q1
-- WINDOW FUNCTION + RANKING
-- =========================================================

-- Find the second-highest completed order value
-- for each customer.
--
-- Return:
-- Customer_ID
-- Customer_Name
-- Order_ID
-- Order_Value
--
-- Requirements:
--
-- 1. Consider only completed orders.
--
-- 2. Use DENSE_RANK().
--
-- 3. Rank orders by Order_Value DESC.
--
-- 4. Return only the second-highest DISTINCT
--    order value for each customer.
--
-- 5. If multiple orders share the second-highest
--    value, return all matching orders.
--
-- 6. Exclude customers who do not have
--    a second-highest distinct order value.

SELECT Customer_ID, Customer_Name, Order_ID, Order_Value
FROM (
	SELECT C.Customer_ID, C.Customer_Name, O.Order_ID, O.Order_Value,
		   DENSE_RANK() OVER(PARTITION BY C.Customer_ID
           ORDER BY O.Order_Value DESC) AS DR
	FROM Customers C
    INNER JOIN Customer_Orders O
		ON C.Customer_ID = O.Customer_ID
	WHERE O.Order_Status = 'Completed'
)D
WHERE DR = 2;


-- =========================================================
-- Q2
-- CASE STATEMENT
-- =========================================================

-- Categorize customers based on their total
-- completed order value.
--
-- Customer categories:
--
-- Platinum : Total_Value >= 7000
-- Gold     : Total_Value >= 4500
-- Silver   : Total_Value >= 2500
-- Bronze   : Total_Value < 2500
--
-- Return:
-- Customer_ID
-- Customer_Name
-- Total_Value
-- Customer_Category
--
-- Requirements:
--
-- 1. Calculate total completed order value.
--
-- 2. Ignore cancelled orders.
--
-- 3. Use CASE WHEN to assign categories.
--
-- 4. Include all customers, even if they
--    have no completed orders.
--
-- 5. Use COALESCE() where necessary.

WITH CTE AS (
	SELECT C.Customer_ID, C.Customer_Name,
		   SUM(O.Order_Value) AS Total_Value
	FROM Customers C
    INNER JOIN Customer_Orders O
		ON C.Customer_ID = O.Customer_ID
		AND O.Order_Status = 'Completed'
    GROUP BY C.Customer_ID, C.Customer_Name
)
SELECT Customer_ID, Customer_Name, Total_Value,
	   CASE 
			WHEN Total_Value >= 7000 THEN 'Platinum'
            
            WHEN Total_Value >= 4500 THEN 'Gold'
            
            WHEN Total_Value >= 2500 THEN 'Silver'
			
            ELSE 'Bronze'
	  END AS Customer_Category
FROM CTE;


-- =========================================================
-- Q3
-- GAP & ISLAND
-- =========================================================

-- Find customers whose CURRENT order streak
-- contains at least 3 consecutive days.
--
-- Definition:
--
-- Current streak = The streak containing
-- the customer's most recent order date.
--
-- Return:
-- Customer_ID
-- Customer_Name
-- Current_Streak
-- Start_Date
-- End_Date
--
-- Requirements:
--
-- 1. Consider all orders regardless of status.
--
-- 2. Ignore duplicate order dates.
--
-- 3. Identify consecutive order dates.
--
-- 4. Use ROW_NUMBER() and DATE_SUB().
--
-- 5. Return only customers whose current
--    streak contains at least 3 days.
--
-- 6. Do not return an older streak even
--    if it contains 3 or more days.

WITH CTE AS (
	SELECT DISTINCT C.Customer_ID, C.Customer_Name, O.Order_Date
	FROM Customers C
    INNER JOIN Customer_Orders O
		ON C.Customer_ID = O.Customer_ID
),
CTE2 AS (
	SELECT *,
		   ROW_NUMBER() OVER(PARTITION BY Customer_ID
           ORDER BY Order_Date) AS RN
	FROM CTE
),
CTE3 AS (
	SELECT *,
		   DATE_SUB(Order_Date, INTERVAL RN DAY) AS GK
	FROM CTE2
),
CTE4 AS (
	SELECT Customer_ID, Customer_Name,
		   COUNT(*) AS Streak,
           MIN(Order_Date) AS Start_Date,
           MAX(Order_Date) AS End_Date
	FROM CTE3
    GROUP BY Customer_ID, Customer_Name, GK
),
CTE5 AS (
	SELECT *,
		   ROW_NUMBER() OVER(PARTITION BY Customer_ID
           ORDER BY End_Date DESC) AS Row_Num
	FROM CTE4
)
SELECT Customer_ID, Customer_Name, Streak AS Current_Streak,
	   Start_Date, End_Date
FROM CTE5
WHERE Streak >= 3
AND Row_Num = 1;
    

-- =========================================================
-- Q4
-- CONDITIONAL AGGREGATION
-- =========================================================

-- Generate a customer order performance report.
--
-- For every customer, calculate:
--
-- Total_Orders
-- Completed_Orders
-- Cancelled_Orders
-- Completed_Value
-- Cancelled_Value
--
-- Return:
-- Customer_ID
-- Customer_Name
-- Total_Orders
-- Completed_Orders
-- Cancelled_Orders
-- Completed_Value
-- Cancelled_Value
--
-- Requirements:
--
-- 1. Use conditional aggregation.
--
-- 2. Use SUM(CASE WHEN ...).
--
-- 3. Count completed and cancelled orders
--    separately.
--
-- 4. Calculate completed and cancelled
--    order values separately.
--
-- 5. Include customers who have no orders.
--
-- 6. Return zero instead of NULL for
--    missing counts and values.

SELECT C.Customer_ID, C.Customer_Name,
	   COUNT(O.Order_ID) AS Total_Orders,
       COUNT(
       CASE
			WHEN O.Order_Status = 'Completed'
			THEN 1
	   END) AS Completed_Orders,
       COUNT(
       CASE
			WHEN O.Order_Status = 'Cancelled'
			THEN 1
	   END) AS Cancelled_Orders,
       SUM(
       CASE
			WHEN O.Order_Status = 'Completed'
			THEN O.Order_Value
            ELSE 0
	   END) AS Completed_Value,
       SUM(
       CASE
			WHEN O.Order_Status = 'Cancelled'
			THEN O.Order_Value
            ELSE 0
	   END) AS Cancelled_Value
FROM Customers C
LEFT JOIN Customer_Orders O
	ON C.Customer_ID = O.Customer_ID
GROUP BY C.Customer_ID, C.Customer_Name


-- =========================================================
-- Q5
-- TRIGGER — ADVANCED AUDITING
-- =========================================================

-- Create an AFTER UPDATE trigger
-- on Customer_Orders.
--
-- Requirements:
--
-- 1. When Order_Value OR Order_Status changes,
--    insert one record into Order_Audit.
--
-- 2. Record:
--
--    Order_ID
--    OLD.Order_Value
--    NEW.Order_Value
--    OLD.Order_Status
--    NEW.Order_Status
--
-- 3. Set Action_Type = 'UPDATE'.
--
-- 4. Do NOT insert an audit row if neither
--    Order_Value nor Order_Status changed.
--
-- 5. Use OLD and NEW references.
--
-- 6. Use NULL-safe comparison (<=>) so the
--    trigger correctly handles NULL values.
--
-- =========================================================
-- TEST 1 — VALUE CHANGE
-- =========================================================

-- UPDATE Customer_Orders
-- SET Order_Value = 5000
-- WHERE Order_ID = 3014;


-- =========================================================
-- TEST 2 — STATUS CHANGE
-- =========================================================

-- UPDATE Customer_Orders
-- SET Order_Status = 'Cancelled'
-- WHERE Order_ID = 3015;


-- =========================================================
-- TEST 3 — NO CHANGE
-- =========================================================

-- UPDATE Customer_Orders
-- SET Order_Value = 5000
-- WHERE Order_ID = 3014;


-- =========================================================
-- VERIFY AUDIT
-- =========================================================

-- SELECT * FROM Order_Audit;


-- =========================================================
-- EXPECTED BEHAVIOUR
-- =========================================================

-- Test 1: Insert one audit record.
--
-- Test 2: Insert one audit record.
--
-- Test 3: Do NOT insert an audit record.
--
-- Total expected audit records = 2
--
-- Return:
-- CREATE TRIGGER statement
-- and test results.

DELIMITER //

CREATE TRIGGER Order_Audit_Update
AFTER UPDATE ON Customer_Orders
FOR EACH ROW
BEGIN
	IF NOT (OLD.Order_Value <=> NEW.Order_Value)
    OR NOT (OLD.Order_Status <=> NEW.Order_Status)
THEN
	INSERT INTO Order_Audit (Order_ID, Old_Value, New_Value, Old_Status, New_Status, Action_Type)
    VALUES (
		OLD.Order_ID,
        OLD.Order_Value,
        NEW.Order_Value,
        OLD.Order_Status,
        NEW.Order_Status,
        'UPDATE'
	);
    END IF;
END //

DELIMITER ;

SHOW TRIGGERS LIKE 'Customer_Orders';

UPDATE Customer_Orders
SET Order_Value = 5000
WHERE Order_ID = 3014;

UPDATE Customer_Orders
SET Order_Status = 'Cancelled'
WHERE Order_ID = 3015;

UPDATE Customer_Orders
SET Order_Value = 5000
WHERE Order_ID = 3014;

SELECT * FROM Order_Audit;


-- =========================================================
-- END OF SESSION 15
-- =========================================================