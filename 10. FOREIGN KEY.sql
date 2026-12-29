==================================================
        MYSQL FOREIGN KEY - COMPLETE NOTES
==================================================

1. WHAT IS A FOREIGN KEY?
--------------------------------------------------

A Foreign Key (FK) is a column or group of columns
in one table that references a Primary Key or
UNIQUE key in another table.

Purpose:
- Establish relationships between tables.
- Maintain referential integrity.
- Prevent invalid references between tables.


2. PARENT TABLE AND CHILD TABLE
--------------------------------------------------

PARENT TABLE:
- Contains the referenced key.
- Provides values referenced by the child table.

CHILD TABLE:
- Contains the Foreign Key.
- References the Parent table.

Example:

Employees (Parent Table)

emp_id    emp_name
-------------------
1         Arun
2         Ravi


Salary (Child Table)

salary_id    emp_id    salary
-----------------------------
101          1         30000
102          2         40000

Employees.emp_id = Primary Key
Salary.emp_id    = Foreign Key

Golden Rule:

Parent = Referenced Table
Child  = Referencing Table


3. CREATE TABLE WITH FOREIGN KEY
--------------------------------------------------

CREATE TABLE Employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50)
);

CREATE TABLE Salary (
    salary_id INT PRIMARY KEY,
    emp_id INT,
    salary INT,
    FOREIGN KEY (emp_id)
        REFERENCES Employees(emp_id)
);


4. FOREIGN KEY CONSTRAINT
--------------------------------------------------

Foreign Keys prevent invalid references.

Example:

INSERT INTO Salary
VALUES (103, 5, 50000);

Result: ERROR

Reason:
emp_id = 5 does not exist in Employees.

A Foreign Key value must match an existing
referenced value or be NULL if allowed.


5. ON DELETE RESTRICT
--------------------------------------------------

Prevents deleting a parent row if related
child rows exist.

Example:

DELETE FROM Employees
WHERE emp_id = 1;

Result: ERROR

Reason:
Salary contains a record referencing emp_id = 1.

Note:
In MySQL, RESTRICT is the default behavior
when no ON DELETE action is specified.


6. ON DELETE CASCADE
--------------------------------------------------

Automatically deletes related child rows
when a parent row is deleted.

Syntax:

FOREIGN KEY (emp_id)
REFERENCES Employees(emp_id)
ON DELETE CASCADE

Example:

DELETE FROM Employees
WHERE emp_id = 1;

Result:

Employees:
- emp_id = 1 is deleted.

Salary:
- Related salary_id = 101 is also deleted.

Remember:

CASCADE = Delete Parent + Related Child Rows


7. ON DELETE SET NULL
--------------------------------------------------

When a parent row is deleted, related child
rows remain, but their Foreign Key becomes NULL.

Syntax:

FOREIGN KEY (emp_id)
REFERENCES Employees(emp_id)
ON DELETE SET NULL

Example:

DELETE FROM Employees
WHERE emp_id = 2;

Salary Before:

salary_id    emp_id    salary
102          2         40000

Salary After:

salary_id    emp_id    salary
102          NULL      40000

Important:
The Foreign Key column must allow NULL values.

Remember:

SET NULL = Keep Child Row + Set FK to NULL


8. ON UPDATE CASCADE
--------------------------------------------------

Automatically updates Foreign Key values
in child rows when the referenced parent
key changes.

Syntax:

FOREIGN KEY (emp_id)
REFERENCES Employees(emp_id)
ON UPDATE CASCADE

Example:

UPDATE Employees
SET emp_id = 10
WHERE emp_id = 1;

Before:

Employees.emp_id = 1
Salary.emp_id    = 1

After:

Employees.emp_id = 10
Salary.emp_id    = 10

Remember:

ON UPDATE CASCADE = Update Parent Key
                    + Update Child FK


9. PRIMARY KEY VS FOREIGN KEY
--------------------------------------------------

PRIMARY KEY:
- Uniquely identifies each row.
- Cannot contain NULL.
- Cannot contain duplicate values.
- One Primary Key constraint per table.

FOREIGN KEY:
- References a key in another table.
- Can contain duplicate values.
- Can contain NULL unless restricted.
- Multiple Foreign Keys allowed per table.


10. CAN A TABLE BE BOTH PARENT AND CHILD?
--------------------------------------------------

YES!

Example:

Departments -> Employees -> Salary

Departments:
- Parent of Employees.

Employees:
- Child of Departments.
- Parent of Salary.

Salary:
- Child of Employees.

A table can participate in multiple relationships.


11. FOREIGN KEY ACTIONS - QUICK REVISION
--------------------------------------------------

ON DELETE RESTRICT
-> Prevents deletion of referenced parent rows.

ON DELETE CASCADE
-> Deletes related child rows automatically.

ON DELETE SET NULL
-> Sets related child Foreign Keys to NULL.

ON UPDATE CASCADE
-> Updates related child Foreign Keys automatically.

NO ACTION
-> In MySQL, behaves like RESTRICT.


12. IMPORTANT INTERVIEW POINTS
--------------------------------------------------

Q1. Can a Foreign Key contain duplicates?
Answer: YES.

Q2. Can a Foreign Key contain NULL?
Answer: YES, if the column allows NULL.

Q3. Can a table have multiple Foreign Keys?
Answer: YES.

Q4. Can a table be both Parent and Child?
Answer: YES.

Q5. What is Referential Integrity?
Answer:
It ensures that non-NULL Foreign Key values
reference valid keys in the Parent table.

Q6. What is the difference between CASCADE
    and SET NULL?

CASCADE:
Deletes related child records.

SET NULL:
Keeps child records but sets their FK to NULL.

Q7. What happens if a referenced parent row
    is deleted without ON DELETE CASCADE?

Answer:
MySQL prevents deletion when related child
rows exist, unless another delete action
such as SET NULL is configured.


==================================================
                GOLDEN RULES
==================================================

PRIMARY KEY = Unique identification

FOREIGN KEY = Relationship between tables

PARENT = Referenced table

CHILD = Referencing table

RESTRICT = Prevent deletion

CASCADE = Delete related child rows

SET NULL = Keep child rows, set FK to NULL

UPDATE CASCADE = Automatically update child FK

==================================================
                  END OF NOTES
==================================================
