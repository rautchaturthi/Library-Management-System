# Library Management System using MySQL

## Project Overview
The Library Management System is a database project developed using MySQL. It manages books, library members, and book lending operations through stored procedures and reusable functions.

The project demonstrates database programming concepts, business rule implementation, and SQL operations using MySQL Workbench.

## Technologies Used
- MySQL
- MySQL Workbench
- SQL

## Database Structure

Database Name: `library`

The project contains three tables:

### 1. Books
Stores book information and availability.
- `book_id` – Unique book ID
- `title` – Book title
- `author` – Author name
- `total_copies` – Total copies
- `available_copies` – Available copies

### 2. Members
Stores library member information.
- `member_id` – Unique member ID
- `member_name` – Member name
- `email` – Unique email address

### 3. Loans
Stores book borrowing and returning records.
- `loan_id` – Unique loan ID
- `book_id` – Borrowed book ID
- `member_id` – Borrowing member ID
- `loan_date` – Date of issue
- `due_date` – Expected return date
- `return_date` – Actual return date
- `status` – Loan status

## Stored Procedures

Three stored procedures are implemented:

1. **add_book**
   - Adds new books to the database.
   - Validates book title and number of copies.
   - Initializes available copies.

2. **loan_book**
   - Issues books to library members.
   - Checks member existence and book availability.
   - Creates loan records.
   - Updates available book copies.
   - Sets a due date 14 days after the loan date.

3. **return_book**
   - Processes book returns using loan ID.
   - Updates the return date and loan status.
   - Restores available book copies.

## Reusable Functions

1. **calculate_due_date**
   - Calculates the due date using a loan date and borrowing period.

2. **get_available_copies**
   - Returns the number of available copies for a given book ID.

## Testing and Verification

The procedures and functions were tested using sample data in MySQL Workbench.

Testing included:
- Adding new books.
- Issuing books to members.
- Checking book availability.
- Returning borrowed books.
- Verifying loan records and book availability.
- Verifying the existence of all stored procedures and functions.

## How to Run the Project

1. Install MySQL Server and MySQL Workbench.
2. Open the `library_management.sql` file in MySQL Workbench.
3. Execute the SQL script.
4. Select the `library` database.
5. Test the stored procedures and functions using sample data.

## Project Outcome

Successfully implemented a Library Management System using MySQL stored procedures, functions, conditional statements, and database operations to manage book additions, borrowing, and returns.
