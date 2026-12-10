# LibraTrack | Library Management & Analytics with PostgreSQL

A PostgreSQL project exploring library operations through relational database design, advanced SQL queries, and business-focused analysis.

## Project Overview

**LibraTrack** is a Library Management and Analytics project built using PostgreSQL. It explores how SQL can transform everyday library records into meaningful operational insights.

The project covers book circulation, member activity, overdue books, employee performance, and branch operations through **17 SQL tasks**, progressing from database design and CRUD operations to advanced queries and stored procedures.

## Tech Stack

- **Database:** PostgreSQL
- **SQL Environment:** pgAdmin 4
- **Language:** SQL
- **Version Control:** Git & GitHub

## Database Structure

The database consists of six relational tables:

| Table           | Purpose                                                  |
|-----------------|----------------------------------------------------------|
| `books`         | Book details, categories, rental prices and availability |
| `branch`        | Library branch and manager information                   |
| `employees`     | Employee details, roles, salaries and branch assignments |
| `members`       | Member information and registration dates                |
| `issued_status` | Book issuance and employee transaction records           |
| `return_status` | Book return dates and condition records                  |

The schema uses primary keys, foreign keys, unique constraints and check constraints to maintain data integrity.

## Business Problems & SQL Analysis

The project addresses practical library management questions:

| Area                    | Business Questions                                                                           |
|-------------------------|----------------------------------------------------------------------------------------------|
| Book Analysis           | Which books and categories receive the most issues? Which books have higher rental prices?   |
| Member Analysis         | Who issues multiple books? Who are the recently registered and active members?               |
| Circulation             | Which books remain unreturned? Which issues are overdue?                                     |
| Employee Performance    | Which employees process the most book issues?                                                |
| Branch Performance      | How many books are issued and returned by each branch? What is the estimated rental revenue? |

## Key SQL Skills Demonstrated

The project applies a range of PostgreSQL techniques:

- **Database Design:** Relational tables, primary keys, foreign keys and constraints.
- **Data Manipulation:** INSERT, UPDATE, DELETE, ON CONFLICT and RETURNING.
- **Joins & Aggregations:** INNER JOIN, LEFT JOIN, self joins, GROUP BY, HAVING, COUNT and SUM.
- **Advanced Queries:** Subqueries, EXISTS, NOT EXISTS and Common Table Expressions (CTEs).
- **Database Reporting:** CREATE TABLE AS SELECT (CTAS), summary tables and branch performance reports.
- **Date Analysis:** Registration trends, active members and overdue calculations.
- **PL/pgSQL:** Stored procedures, conditional validation, exception handling and row-level locking with `FOR UPDATE`.

## Highlight: Automated Book Return Procedure

One of the key implementations is the `add_return_records` stored procedure.

It automates the book return process by:

1. Validating the issue record.
2. Locking the issue row to protect concurrent processing.
3. Preventing duplicate return records.
4. Inserting return details.
5. Updating book availability after a successful return.

This demonstrates how PostgreSQL can enforce business rules and automate database operations.

## Business Rules & Assumptions

- The assumed book return period is 30 days.
- A book with status `yes` is available; `no` means unavailable.
- Active members are those who issued at least one book within the previous two months.
- Rental revenue is estimated using the current book rental price and issue records.

**Analytical limitation:** Revenue is an estimate rather than actual collected income, because the project does not include a payment transaction table. Book availability is tracked at ISBN level rather than by individual physical copy.


## Repository Structure

```text
Library-Management-Analysis-Using-PostgreSQL/
│
├── Data/
│   └── books.csv
│   └── branch.csv
│   └── employees.csv
│   └── issued_status.csv
│   └── members.csv
│   └── return_status.csv
├── SQL Analysis/
│   └── library_management_analysis.sql
├── LICENSE
└── README.md
```

## How to Run

**Prerequisites:** PostgreSQL and pgAdmin 4.

1. Create a database named `LibraTrack_db`.
2. Connect to the database using pgAdmin 4.
3. Open `library_management_analysis.sql` in Query Tool.
4. Execute the script.
5. Explore the query outputs, summary tables and stored procedure.

> **Note:** The setup script drops and recreates existing project tables. Run it in a test database or back up your data before execution.

## Future Enhancements

- Introduce individual book-copy inventory tracking.
- Add payment and fine management.
- Store historical rental prices for accurate revenue analysis.
- Create views and indexes for reporting and query optimisation.
- Extend analysis with window functions.
- Develop a Power BI dashboard for interactive reporting.

