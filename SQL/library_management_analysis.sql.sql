-- CREATE TABLE 

DROP TABLE IF EXISTS books CASCADE;
CREATE TABLE books
	(
	isbn VARCHAR(25) PRIMARY KEY,
	book_title VARCHAR(75),
	category VARCHAR(10),
	rental_price NUMERIC(15, 2),
	status VARCHAR(15),
	author VARCHAR(30),
	publisher VARCHAR(30)
	);

ALTER TABLE books
ALTER COLUMN category TYPE VARCHAR (20);

DROP TABLE IF EXISTS branch CASCADE;
CREATE TABLE branch 
	(
	branch_id VARCHAR(15) PRIMARY KEY, 
	manager_id VARCHAR(15),
	branch_address VARCHAR(50),
	contact_no VARCHAR(15)
	);


DROP TABLE IF EXISTS employees CASCADE;
CREATE TABLE employees
	(
	emp_id VARCHAR(15) PRIMARY KEY,
	emp_name VARCHAR(35),
	position VARCHAR(15),
	salary NUMERIC(10, 2),
	branch_id VARCHAR(15)
	)

DROP TABLE IF EXISTS issued_status CASCADE;
CREATE TABLE issued_status
	(
	issued_id VARCHAR(15) PRIMARY KEY,
	issued_member_id VARCHAR(15), --FK
	issued_book_name VARCHAR(75),
	issued_date DATE,
	issued_book_isbn VARCHAR(25), --FK
	issued_emp_id VARCHAR(15) 	  --FK
	);


DROP TABLE IF EXISTS members CASCADE;
CREATE TABLE members
	(
	member_id VARCHAR(15) PRIMARY KEY,
	member_name	VARCHAR(30),
	member_address VARCHAR(30),
	reg_date DATE
	);
	
DROP TABLE IF EXISTS return_status CASCADE;
CREATE TABLE return_status
	(
	return_id VARCHAR(15) PRIMARY KEY,
	issued_id VARCHAR(15),
	return_book_name VARCHAR(15),
	return_date DATE,
	return_book_isbn VARCHAR(15)
	);

ALTER TABLE issued_status
ADD CONSTRAINT fk_books
FOREIGN KEY (issued_book_isbn)
REFERENCES books(isbn);

ALTER TABLE employees
ADD CONSTRAINT fk_branch
FOREIGN KEY (branch_id)
REFERENCES branch(branch_id);


ALTER TABLE issued_status
ADD CONSTRAINT fk_employees
FOREIGN KEY (issued_emp_id)
REFERENCES employees(emp_id);

ALTER TABLE issued_status
ADD CONSTRAINT fk_members
FOREIGN KEY (issued_member_id)
REFERENCES members(member_id);

ALTER TABLE return_status
ADD CONSTRAINT fk_issued_status 
FOREIGN KEY (issued_id)
REFERENCES issued_status(issued_id);

SELECT * FROM books;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM members;
SELECT * FROM issued_status;
SELECT * FROM return_status;


-- Project Task

-- Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"

INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
	VALUES
		('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')
SELECT * FROM books;

-- Task 2: Update an Existing Member's Address

SELECT * FROM members
LIMIT 5 ;

UPDATE members
SET member_address = '143 Giridhar'
WHERE member_id = 'C101';

SELECT * FROM members;

-- Task 3: Delete a Record from the Issued Status Table 
-- Objective: Delete the record with issued_id = 'IS140' from the issued_status table.

SELECT *
FROM issued_status

DELETE FROM issued_status
WHERE issued_id = 'IS140';

SELECT * 
FROM issued_status;

-- Task 4: Retrieve All Books Issued by a Specific Employee -- Objective: Select all books issued by the employee with emp_id = 'E107'.

SELECT * FROM issued_status
WHERE issued_emp_id = 'E107';


-- Task 5: List Members Who Have Issued More Than One Book -- Objective: Use GROUP BY to find members who have issued more than one book.
SELECT * FROM books;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM members;
SELECT * FROM issued_status;
SELECT * FROM return_status;

SELECT 
	issued_emp_id,
	COUNT(issued_id) AS total_books_issued
FROM issued_status
GROUP BY issued_emp_id 
HAVING COUNT(issued_id) > 1
ORDER BY COUNT(issued_id) DESC;

-- CTAS
-- Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**

-- Task 7. Retrieve All Books in a Specific Category:

    
-- Task 8: Find Total Rental Income by Category:



-- List Members Who Registered in the Last 180 Days:



-- task 10 List Employees with Their Branch Manager's Name and their branch details:


-- Task 11. Create a Table of Books with Rental Price Above a Certain Threshold 7USD:



-- Task 12: Retrieve the List of Books Not Yet Returned


