-- ============================================================
-- CREATE TABLES
-- WARNING: THIS DELETES EXISTING TABLE DATA.
-- ============================================================

-- BOOKS

DROP TABLE IF EXISTS books CASCADE;
CREATE TABLE books
(
    isbn VARCHAR(25) PRIMARY KEY,
    book_title VARCHAR(75),
    category VARCHAR(20),
    rental_price NUMERIC(15, 2),
    status VARCHAR(15),
    author VARCHAR(30),
    publisher VARCHAR(30),

    CONSTRAINT chk_rental_price
        CHECK (rental_price >= 0)
);


-- BRANCH

DROP TABLE IF EXISTS branch CASCADE;
CREATE TABLE branch
(
    branch_id VARCHAR(15) PRIMARY KEY,
    manager_id VARCHAR(15),
    branch_address VARCHAR(50),
    contact_no VARCHAR(15)
);


-- EMPLOYEES

DROP TABLE IF EXISTS employees CASCADE;
CREATE TABLE employees
(
    emp_id VARCHAR(15) PRIMARY KEY,
    emp_name VARCHAR(35),
    position VARCHAR(15),
    salary NUMERIC(10, 2),
    branch_id VARCHAR(15),

    CONSTRAINT chk_salary
        CHECK (salary >= 0),

    CONSTRAINT fk_branch
        FOREIGN KEY (branch_id)
        REFERENCES branch(branch_id)
);


--  MEMBERS

DROP TABLE IF EXISTS members CASCADE;
CREATE TABLE members
(
    member_id VARCHAR(15) PRIMARY KEY,
    member_name VARCHAR(30),
    member_address VARCHAR(30),
    reg_date DATE
);


--  ISSUED STATUS

DROP TABLE IF EXISTS issued_status CASCADE;
CREATE TABLE issued_status
(
    issued_id VARCHAR(15) PRIMARY KEY,
    issued_member_id VARCHAR(15),
    issued_book_name VARCHAR(75),
    issued_date DATE,
    issued_book_isbn VARCHAR(25),
    issued_emp_id VARCHAR(15),

    CONSTRAINT fk_books
        FOREIGN KEY (issued_book_isbn)
        REFERENCES books(isbn),

    CONSTRAINT fk_employees
        FOREIGN KEY (issued_emp_id)
        REFERENCES employees(emp_id),

    CONSTRAINT fk_members
        FOREIGN KEY (issued_member_id)
        REFERENCES members(member_id)
);


--  RETURN STATUS

DROP TABLE IF EXISTS return_status CASCADE;
CREATE TABLE return_status
(
    return_id VARCHAR(15) PRIMARY KEY,
    issued_id VARCHAR(15) UNIQUE,
    return_book_name VARCHAR(75),
    return_date DATE,
    return_book_isbn VARCHAR(25),
    book_quality VARCHAR(15),

    CONSTRAINT fk_issued_status
        FOREIGN KEY (issued_id)
        REFERENCES issued_status(issued_id)
);


--  BRANCH MANAGER FOREIGN KEY
-- Added after employees are created to handle
-- the circular relationship between branch and employees.

ALTER TABLE branch
ADD CONSTRAINT fk_branch_manager
FOREIGN KEY (manager_id)
REFERENCES employees(emp_id);


-- ============================================================
--  VIEW ALL TABLES
-- ============================================================

SELECT * FROM books;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM members;
SELECT * FROM issued_status;
SELECT * FROM return_status;


-- ============================================================
--  PROJECT TASKS
-- ============================================================


-- ============================================================
-- TASK 1: INSERT A NEW BOOK RECORD
-- ============================================================

INSERT INTO books
(
    isbn,
    book_title,
    category,
    rental_price,
    status,
    author,
    publisher
)
VALUES
(
    '978-1-60129-456-2',
    'To Kill a Mockingbird',
    'Classic',
    6.00,
    'yes',
    'Harper Lee',
    'J.B. Lippincott & Co.'
)
ON CONFLICT (isbn) DO NOTHING
RETURNING *;


-- ============================================================
-- TASK 2: UPDATE AN EXISTING MEMBER'S ADDRESS
-- ============================================================

UPDATE members
SET member_address = '143 Giridhar'
WHERE member_id = 'C101'
RETURNING *;


-- ============================================================
-- TASK 3: DELETE A RECORD FROM ISSUED STATUS
-- Delete only if the book has not been returned.
-- Also restore the book's availability.
-- ============================================================

WITH deleted_issue AS
(
    DELETE FROM issued_status AS i
    WHERE i.issued_id = 'IS140'
      AND NOT EXISTS
      (
          SELECT 1
          FROM return_status AS r
          WHERE r.issued_id = i.issued_id
      )
    RETURNING i.issued_book_isbn
)
UPDATE books AS b
SET status = 'yes'
FROM deleted_issue AS d
WHERE b.isbn = d.issued_book_isbn
RETURNING b.isbn, b.book_title, b.status;


-- ============================================================
-- TASK 4: RETRIEVE ALL BOOKS ISSUED BY A SPECIFIC EMPLOYEE
-- ============================================================

SELECT
    issued_id,
    issued_member_id,
    issued_book_name,
    issued_book_isbn,
    issued_date,
    issued_emp_id
FROM issued_status
WHERE issued_emp_id = 'E107'
ORDER BY issued_date DESC;


-- ============================================================
-- TASK 5: LIST MEMBERS WHO HAVE ISSUED MORE THAN ONE BOOK
-- ============================================================

SELECT
    m.member_id,
    m.member_name,
    COUNT(i.issued_id) AS total_books_issued
FROM members AS m
INNER JOIN issued_status AS i
    ON m.member_id = i.issued_member_id
GROUP BY
    m.member_id,
    m.member_name
HAVING COUNT(i.issued_id) > 1
ORDER BY total_books_issued DESC;


-- ============================================================
-- TASK 6: CREATE A BOOK ISSUE SUMMARY TABLE USING CTAS
-- ============================================================

DROP TABLE IF EXISTS books_count;

CREATE TABLE books_count AS
SELECT
    b.isbn,
    b.book_title,
    b.category,
    COUNT(i.issued_id) AS total_issued
FROM books AS b
LEFT JOIN issued_status AS i
    ON b.isbn = i.issued_book_isbn
GROUP BY
    b.isbn,
    b.book_title,
    b.category;

SELECT *
FROM books_count
ORDER BY total_issued DESC;


-- ============================================================
-- TASK 7: RETRIEVE BOOKS IN A SPECIFIC CATEGORY
-- ============================================================

-- Category-wise book count

SELECT
    category,
    COUNT(isbn) AS total_books
FROM books
GROUP BY category
ORDER BY total_books DESC;


-- Retrieve books from the History category

SELECT
    isbn,
    book_title,
    category,
    author,
    rental_price,
    status
FROM books
WHERE category = 'History'
ORDER BY book_title;


-- ============================================================
-- TASK 8: FIND TOTAL RENTAL INCOME BY CATEGORY
-- ============================================================

SELECT
    b.category,
    COUNT(i.issued_id) AS total_books_issued,
    SUM(b.rental_price) AS total_rental_income
FROM books AS b
INNER JOIN issued_status AS i
    ON b.isbn = i.issued_book_isbn
GROUP BY b.category
ORDER BY total_rental_income DESC;


-- ============================================================
-- TASK 9: LIST MEMBERS REGISTERED IN THE LAST 180 DAYS
-- ============================================================

SELECT
    member_id,
    member_name,
    member_address,
    reg_date
FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days'
  AND reg_date <= CURRENT_DATE
ORDER BY reg_date DESC;


-- Sample members for testing.
-- CURRENT_DATE keeps the examples relevant whenever
-- the script is run again.

INSERT INTO members
(
    member_id,
    member_name,
    member_address,
    reg_date
)
VALUES
(
    'C120',
    'Virat Kohli',
    '143 Main St',
    CURRENT_DATE
),
(
    'C121',
    'Kohli',
    '137 Main St',
    CURRENT_DATE - INTERVAL '29 days'
)
ON CONFLICT (member_id) DO NOTHING
RETURNING *;


-- ============================================================
-- TASK 10: LIST EMPLOYEES WITH THEIR BRANCH MANAGER'S NAME
-- AND BRANCH DETAILS
-- ============================================================

SELECT
    e.emp_id,
    e.emp_name AS employee_name,
    e.position,
    b.branch_id,
    b.branch_address,
    b.contact_no,
    m.emp_name AS manager_name
FROM employees AS e
INNER JOIN branch AS b
    ON e.branch_id = b.branch_id
LEFT JOIN employees AS m
    ON b.manager_id = m.emp_id
ORDER BY
    b.branch_id,
    e.emp_name;


-- ============================================================
-- TASK 11: CREATE A TABLE OF BOOKS WITH RENTAL PRICE ABOVE 7
-- ============================================================

DROP TABLE IF EXISTS threshold_price_books;

CREATE TABLE threshold_price_books AS
SELECT *
FROM books
WHERE rental_price > 7.00;

SELECT *
FROM threshold_price_books
ORDER BY rental_price DESC;


-- ============================================================
-- TASK 12: RETRIEVE BOOKS THAT HAVE NOT YET BEEN RETURNED
-- ============================================================

SELECT
    i.issued_id,
    i.issued_book_name,
    i.issued_member_id,
    i.issued_date,
    i.issued_book_isbn
FROM issued_status AS i
WHERE NOT EXISTS
(
    SELECT 1
    FROM return_status AS r
    WHERE r.issued_id = i.issued_id
)
ORDER BY i.issued_date;


-- ============================================================
-- TASK 13: IDENTIFY MEMBERS WITH OVERDUE BOOKS
-- BUSINESS RULE: BOOKS MUST BE RETURNED WITHIN 30 DAYS.
-- ============================================================

SELECT
    m.member_id,
    m.member_name,
    b.book_title,
    i.issued_date,
    i.issued_date + 30 AS due_date,
    CURRENT_DATE - (i.issued_date + 30) AS days_overdue
FROM issued_status AS i
INNER JOIN members AS m
    ON i.issued_member_id = m.member_id
INNER JOIN books AS b
    ON i.issued_book_isbn = b.isbn
LEFT JOIN return_status AS r
    ON i.issued_id = r.issued_id
WHERE r.return_id IS NULL
  AND CURRENT_DATE > i.issued_date + 30
ORDER BY days_overdue DESC;


-- ============================================================
-- TASK 14: UPDATE BOOK STATUS WHEN A BOOK IS RETURNED
-- STORED PROCEDURE: add_return_records
-- ============================================================

CREATE OR REPLACE PROCEDURE add_return_records
(
    p_return_id VARCHAR(15),
    p_issued_id VARCHAR(15),
    p_book_quality VARCHAR(15)
)
LANGUAGE plpgsql
AS $$

DECLARE
    v_isbn VARCHAR(25);
    v_book_name VARCHAR(75);

BEGIN

    -- Find the issue and lock its record.

    SELECT
        issued_book_isbn,
        issued_book_name
    INTO
        v_isbn,
        v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id
    FOR UPDATE;


    -- Check whether the issue exists.

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Issue ID % does not exist.',
            p_issued_id;
    END IF;


    -- Prevent duplicate returns.

    IF EXISTS
    (
        SELECT 1
        FROM return_status
        WHERE issued_id = p_issued_id
    ) THEN
        RAISE EXCEPTION
            'Issue ID % has already been returned.',
            p_issued_id;
    END IF;


    -- Insert the return record.

    INSERT INTO return_status
    (
        return_id,
        issued_id,
        return_date,
        return_book_name,
        return_book_isbn,
        book_quality
    )
    VALUES
    (
        p_return_id,
        p_issued_id,
        CURRENT_DATE,
        v_book_name,
        v_isbn,
        p_book_quality
    );


    -- Update book availability.

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;


    RAISE NOTICE
        'Book "%" has been returned successfully.',
        v_book_name;

END;
$$;


-- TEST TASK 14
-- Replace the sample IDs with an existing unreturned issue.
-- CALL add_return_records('RS138', 'IS135', 'Good');


-- Verify return records.

SELECT *
FROM return_status
ORDER BY return_date DESC;


-- ============================================================
-- TASK 15: BRANCH PERFORMANCE REPORT
-- SHOW BOOKS ISSUED, BOOKS RETURNED AND RENTAL REVENUE.
-- ============================================================

DROP TABLE IF EXISTS branch_reports;

CREATE TABLE branch_reports AS

WITH branch_metrics AS
(
    SELECT
        e.branch_id,

        COUNT(DISTINCT i.issued_id)
            AS total_books_issued,

        COUNT(DISTINCT r.return_id)
            AS total_books_returned,

        COALESCE(
            SUM(bk.rental_price),
            0
        ) AS total_rental_revenue

    FROM employees AS e

    LEFT JOIN issued_status AS i
        ON e.emp_id = i.issued_emp_id

    LEFT JOIN books AS bk
        ON i.issued_book_isbn = bk.isbn

    LEFT JOIN return_status AS r
        ON i.issued_id = r.issued_id

    GROUP BY e.branch_id
)

SELECT
    b.branch_id,
    b.branch_address,
    b.manager_id,
    m.emp_name AS manager_name,

    COALESCE(bm.total_books_issued, 0)
        AS total_books_issued,

    COALESCE(bm.total_books_returned, 0)
        AS total_books_returned,

    COALESCE(bm.total_rental_revenue, 0)
        AS total_rental_revenue

FROM branch AS b

LEFT JOIN employees AS m
    ON b.manager_id = m.emp_id

LEFT JOIN branch_metrics AS bm
    ON b.branch_id = bm.branch_id;


-- View branch performance report.

SELECT *
FROM branch_reports
ORDER BY total_rental_revenue DESC;


-- ============================================================
-- TASK 16: CREATE A TABLE OF ACTIVE MEMBERS USING CTAS
-- ACTIVE MEMBERS = MEMBERS WHO ISSUED AT LEAST ONE BOOK
-- DURING THE PREVIOUS TWO MONTHS.
-- ============================================================

DROP TABLE IF EXISTS active_members;

CREATE TABLE active_members AS

SELECT
    m.member_id,
    m.member_name,
    m.member_address,
    m.reg_date

FROM members AS m

WHERE EXISTS
(
    SELECT 1
    FROM issued_status AS i
    WHERE i.issued_member_id = m.member_id
      AND i.issued_date >= CURRENT_DATE - INTERVAL '2 months'
      AND i.issued_date <= CURRENT_DATE
);


-- View active members.

SELECT *
FROM active_members
ORDER BY member_name;


-- ============================================================
-- TASK 17: FIND EMPLOYEES WITH THE MOST BOOK ISSUES PROCESSED
-- DISPLAY THE TOP THREE EMPLOYEES AND THEIR BRANCH DETAILS.
-- ============================================================

SELECT
    e.emp_id,
    e.emp_name,
    e.position,
    b.branch_id,
    b.branch_address,
    COUNT(i.issued_id) AS total_books_processed

FROM employees AS e

INNER JOIN branch AS b
    ON e.branch_id = b.branch_id

LEFT JOIN issued_status AS i
    ON e.emp_id = i.issued_emp_id

GROUP BY
    e.emp_id,
    e.emp_name,
    e.position,
    b.branch_id,
    b.branch_address

ORDER BY
    total_books_processed DESC,
    e.emp_id

LIMIT 3;

