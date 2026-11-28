CREATE DATABASE library;
USE library;
SHOW TABLES;
SHOW DATABASES;

CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    author VARCHAR(100),
    total_copies INT NOT NULL,
    available_copies INT NOT NULL
);

DESCRIBE books;

CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    member_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE
);

DESCRIBE members;

CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT,
    member_id INT,
    loan_date DATE,
    due_date DATE,
    return_date DATE,
    status VARCHAR(20) DEFAULT 'Issued',

    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

SHOW TABLES;

DELIMITER //

CREATE PROCEDURE add_book(
    IN p_title VARCHAR(100),
    IN p_author VARCHAR(100),
    IN p_copies INT
)
BEGIN

    IF p_title IS NULL OR TRIM(p_title) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book title cannot be empty';

    ELSEIF p_copies <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Copies must be greater than zero';

    ELSE

        INSERT INTO books
        (title, author, total_copies, available_copies)
        VALUES
        (p_title, p_author, p_copies, p_copies);

    END IF;

END //

DELIMITER ;

CALL add_book('Java Programming', 'James Gosling', 5);

SELECT * FROM books;
INSERT INTO members (member_name, email)
VALUES ('Rahul Sharma', 'rahul@gmail.com');

DELIMITER //

CREATE PROCEDURE loan_book(
    IN p_book_id INT,
    IN p_member_id INT
)
BEGIN
    DECLARE v_available INT;
    DECLARE v_member_count INT;

    -- Check whether member exists
    SELECT COUNT(*) INTO v_member_count
    FROM members
    WHERE member_id = p_member_id;

    IF v_member_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member does not exist';

    ELSE

        -- Check book availability
        SELECT available_copies INTO v_available
        FROM books
        WHERE book_id = p_book_id;

        IF v_available IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book does not exist';

        ELSEIF v_available <= 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book is not available';

        ELSE

            -- Create loan record
            INSERT INTO loans
            (book_id, member_id, loan_date, due_date, status)
            VALUES
            (p_book_id, p_member_id, CURDATE(),
             DATE_ADD(CURDATE(), INTERVAL 14 DAY), 'Issued');

            -- Reduce available copies
            UPDATE books
            SET available_copies = available_copies - 1
            WHERE book_id = p_book_id;

        END IF;
    END IF;

END //

DELIMITER ;

SELECT * FROM books;
SELECT * FROM members;

CALL loan_book(1, 1);

SELECT * FROM loans;

SELECT * FROM books;

DELIMITER //

CREATE PROCEDURE return_book(
    IN p_loan_id INT
)
BEGIN
    DECLARE v_book_id INT;
    DECLARE v_status VARCHAR(20);

    -- Find loan details
    SELECT book_id, status
    INTO v_book_id, v_status
    FROM loans
    WHERE loan_id = p_loan_id;

    -- Check whether already returned
    IF v_status = 'Returned' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book already returned';

    ELSE

        -- Update loan record
        UPDATE loans
        SET return_date = CURDATE(),
            status = 'Returned'
        WHERE loan_id = p_loan_id;

        -- Increase available copies
        UPDATE books
        SET available_copies = available_copies + 1
        WHERE book_id = v_book_id;

    END IF;

END //

DELIMITER ;

CALL return_book(1);
SELECT * FROM loans;

SELECT * FROM books;

DELIMITER //

CREATE FUNCTION calculate_due_date(
    p_loan_date DATE,
    p_days INT
)
RETURNS DATE
DETERMINISTIC
BEGIN
    RETURN DATE_ADD(p_loan_date, INTERVAL p_days DAY);
END //

DELIMITER ;

SELECT calculate_due_date('2026-11-28', 14);

DELIMITER //

CREATE FUNCTION get_available_copies(
    p_book_id INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_copies INT;

    SELECT available_copies
    INTO v_copies
    FROM books
    WHERE book_id = p_book_id;

    RETURN v_copies;
END //

DELIMITER ;

SELECT get_available_copies(1);

USE library;

-- Test 1: Add a new book
CALL add_book('Python Programming', 'Guido van Rossum', 3);

-- Test 2: Add a member
INSERT INTO members (member_name, email)
VALUES ('Priya Sharma', 'priya@gmail.com');

-- Test 3: Issue the newly added book
CALL loan_book(3, 2);

-- Test 4: Check loan records
SELECT * FROM loans;

-- Test 5: Return the borrowed book
CALL return_book(2);

-- Test 6: Verify final book availability
SELECT * FROM books;

-- Test 7: Verify final loan status
SELECT * FROM loans;

SHOW PROCEDURE STATUS
WHERE Db = 'library';

SHOW FUNCTION STATUS
WHERE Db = 'library';

SHOW PROCEDURE STATUS
WHERE Db = 'library';

SELECT * FROM books;