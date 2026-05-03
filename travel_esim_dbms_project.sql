-- =============================================================
--  DBMS PROJECT: TRAVEL eSIM & SIM SUBSCRIPTION MANAGEMENT
--  Course : UCS310 – Database Management Systems
--  Student: Sumedh Bhatia (1024030054)
--  TIET, Patiala
-- =============================================================

-- ─────────────────────────────────────────────────────────────
--  SECTION 1 – DATABASE SETUP
-- ─────────────────────────────────────────────────────────────

DROP DATABASE IF EXISTS travel_esim_db;
CREATE DATABASE travel_esim_db;
USE travel_esim_db;


-- ─────────────────────────────────────────────────────────────
--  SECTION 2 – DDL: CREATE TABLES (Normalized up to 3NF)
-- ─────────────────────────────────────────────────────────────

-- 2.1  USER
CREATE TABLE USER (
    user_id   INT          AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    email     VARCHAR(150) NOT NULL UNIQUE,
    phone     VARCHAR(15)  NOT NULL,
    created_at DATETIME    DEFAULT CURRENT_TIMESTAMP
);

-- 2.2  COUNTRY
CREATE TABLE COUNTRY (
    country_id   INT         AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL UNIQUE
);

-- 2.3  PLAN
CREATE TABLE PLAN (
    plan_id       INT            AUTO_INCREMENT PRIMARY KEY,
    country_id    INT            NOT NULL,
    plan_name     VARCHAR(150)   NOT NULL,
    validity_days INT            NOT NULL CHECK (validity_days > 0),
    price         DECIMAL(10,2)  NOT NULL CHECK (price >= 0),
    CONSTRAINT fk_plan_country FOREIGN KEY (country_id)
        REFERENCES COUNTRY(country_id) ON DELETE RESTRICT
);

-- 2.4  ORDERS
CREATE TABLE ORDERS (
    order_id     INT           AUTO_INCREMENT PRIMARY KEY,
    user_id      INT           NOT NULL,
    order_date   DATETIME      DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) DEFAULT 0.00,
    status       ENUM('PENDING','CONFIRMED','CANCELLED') DEFAULT 'PENDING',
    CONSTRAINT fk_order_user FOREIGN KEY (user_id)
        REFERENCES USER(user_id) ON DELETE RESTRICT
);

-- 2.5  ORDER_ITEM
CREATE TABLE ORDER_ITEM (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT NOT NULL,
    plan_id       INT NOT NULL,
    quantity      INT NOT NULL CHECK (quantity > 0),
    CONSTRAINT fk_oi_order FOREIGN KEY (order_id)
        REFERENCES ORDERS(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_oi_plan  FOREIGN KEY (plan_id)
        REFERENCES PLAN(plan_id) ON DELETE RESTRICT
);

-- 2.6  PAYMENT
CREATE TABLE PAYMENT (
    payment_id   INT            AUTO_INCREMENT PRIMARY KEY,
    order_id     INT            NOT NULL,
    payment_date DATETIME       DEFAULT CURRENT_TIMESTAMP,
    amount       DECIMAL(10,2)  NOT NULL CHECK (amount > 0),
    status       ENUM('PENDING','SUCCESS','FAILED') DEFAULT 'PENDING',
    CONSTRAINT fk_pay_order FOREIGN KEY (order_id)
        REFERENCES ORDERS(order_id) ON DELETE RESTRICT
);

-- 2.7  SIM_PROFILE
CREATE TABLE SIM_PROFILE (
    sim_id   INT         AUTO_INCREMENT PRIMARY KEY,
    sim_type ENUM('eSIM','Physical') NOT NULL,
    status   ENUM('AVAILABLE','ASSIGNED','INACTIVE') DEFAULT 'AVAILABLE'
);

-- 2.8  ACTIVATION
CREATE TABLE ACTIVATION (
    activation_id   INT      AUTO_INCREMENT PRIMARY KEY,
    sim_id          INT      NOT NULL,
    order_id        INT      NOT NULL,
    activation_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status          ENUM('ACTIVE','INACTIVE','FAILED') DEFAULT 'ACTIVE',
    CONSTRAINT fk_act_sim   FOREIGN KEY (sim_id)
        REFERENCES SIM_PROFILE(sim_id) ON DELETE RESTRICT,
    CONSTRAINT fk_act_order FOREIGN KEY (order_id)
        REFERENCES ORDERS(order_id) ON DELETE RESTRICT
);

-- 2.9  SUPPORT_TICKET
CREATE TABLE SUPPORT_TICKET (
    ticket_id  INT         AUTO_INCREMENT PRIMARY KEY,
    user_id    INT         NOT NULL,
    order_id   INT,
    issue_type VARCHAR(100) NOT NULL,
    status     ENUM('OPEN','IN_PROGRESS','RESOLVED','CLOSED') DEFAULT 'OPEN',
    created_at DATETIME    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_st_user  FOREIGN KEY (user_id)
        REFERENCES USER(user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_st_order FOREIGN KEY (order_id)
        REFERENCES ORDERS(order_id) ON DELETE SET NULL
);


-- ─────────────────────────────────────────────────────────────
--  SECTION 3 – DML: SAMPLE DATA INSERTS
-- ─────────────────────────────────────────────────────────────

-- 3.1  Users
INSERT INTO USER (name, email, phone) VALUES
('Sumedh Bhatia',  'sumedh@email.com',  '9876543210'),
('Ananya Sharma',  'ananya@email.com',  '9812345678'),
('Rohan Mehta',    'rohan@email.com',   '9998887770'),
('Priya Kapoor',   'priya@email.com',   '9111222333'),
('Arjun Singh',    'arjun@email.com',   '9555666777');

-- 3.2  Countries
INSERT INTO COUNTRY (country_name) VALUES
('United States'),
('United Kingdom'),
('Japan'),
('Germany'),
('Australia');

-- 3.3  Plans
INSERT INTO PLAN (country_id, plan_name, validity_days, price) VALUES
(1, 'USA 5GB 7-Day',      7,  599.00),
(1, 'USA 15GB 30-Day',   30, 1499.00),
(2, 'UK 3GB 5-Day',       5,  499.00),
(2, 'UK 10GB 15-Day',    15,  999.00),
(3, 'Japan 8GB 10-Day',  10,  799.00),
(4, 'Germany 5GB 7-Day',  7,  649.00),
(5, 'Australia 10GB 14-Day', 14, 899.00);

-- 3.4  SIM Profiles
INSERT INTO SIM_PROFILE (sim_type, status) VALUES
('eSIM',     'AVAILABLE'),
('eSIM',     'AVAILABLE'),
('Physical', 'AVAILABLE'),
('eSIM',     'AVAILABLE'),
('Physical', 'AVAILABLE');

-- 3.5  Orders
INSERT INTO ORDERS (user_id, order_date, status) VALUES
(1, '2025-01-10 10:00:00', 'CONFIRMED'),
(2, '2025-01-12 14:30:00', 'CONFIRMED'),
(3, '2025-01-15 09:00:00', 'PENDING'),
(4, '2025-02-01 11:00:00', 'CONFIRMED'),
(5, '2025-02-05 16:00:00', 'CANCELLED');

-- 3.6  Order Items
INSERT INTO ORDER_ITEM (order_id, plan_id, quantity) VALUES
(1, 1, 1),   -- Sumedh: USA 5GB
(1, 5, 1),   -- Sumedh: Japan 8GB
(2, 3, 2),   -- Ananya: UK 3GB x2
(3, 6, 1),   -- Rohan:  Germany
(4, 7, 1),   -- Priya:  Australia
(5, 2, 1);   -- Arjun:  USA 15GB (cancelled)

-- 3.7  Update order totals manually for existing data
UPDATE ORDERS SET total_amount = 1398.00 WHERE order_id = 1;  -- 599+799
UPDATE ORDERS SET total_amount =  998.00 WHERE order_id = 2;  -- 499*2
UPDATE ORDERS SET total_amount =  649.00 WHERE order_id = 3;
UPDATE ORDERS SET total_amount =  899.00 WHERE order_id = 4;
UPDATE ORDERS SET total_amount = 1499.00 WHERE order_id = 5;

-- 3.8  Payments
INSERT INTO PAYMENT (order_id, payment_date, amount, status) VALUES
(1, '2025-01-10 10:05:00', 1398.00, 'SUCCESS'),
(2, '2025-01-12 14:35:00',  998.00, 'SUCCESS'),
(3, '2025-01-15 09:10:00',  649.00, 'FAILED'),
(4, '2025-02-01 11:05:00',  899.00, 'SUCCESS');

-- 3.9  Activations (manually for confirmed & paid orders)
INSERT INTO ACTIVATION (sim_id, order_id, activation_date, status) VALUES
(1, 1, '2025-01-10 10:10:00', 'ACTIVE'),
(2, 2, '2025-01-12 14:40:00', 'ACTIVE'),
(3, 4, '2025-02-01 11:10:00', 'ACTIVE');

-- Update SIM status for assigned ones
UPDATE SIM_PROFILE SET status = 'ASSIGNED' WHERE sim_id IN (1, 2, 3);

-- 3.10 Support Tickets
INSERT INTO SUPPORT_TICKET (user_id, order_id, issue_type, status) VALUES
(3, 3, 'Payment Failed',       'OPEN'),
(1, 1, 'eSIM Not Activating',  'RESOLVED'),
(5, 5, 'Order Cancellation',   'CLOSED');


-- ─────────────────────────────────────────────────────────────
--  SECTION 4 – SELECT QUERIES
-- ─────────────────────────────────────────────────────────────

-- 4.1  All users with their order count
SELECT
    u.user_id,
    u.name,
    u.email,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM USER u
LEFT JOIN ORDERS o ON u.user_id = o.user_id
GROUP BY u.user_id, u.name, u.email
ORDER BY total_spent DESC;

-- 4.2  Order details with user name and plan info (multi-table JOIN)
SELECT
    o.order_id,
    u.name         AS customer_name,
    p.plan_name,
    c.country_name,
    oi.quantity,
    (p.price * oi.quantity) AS line_total,
    o.status       AS order_status
FROM ORDERS o
JOIN USER       u  ON o.user_id    = u.user_id
JOIN ORDER_ITEM oi ON o.order_id   = oi.order_id
JOIN PLAN       p  ON oi.plan_id   = p.plan_id
JOIN COUNTRY    c  ON p.country_id = c.country_id
ORDER BY o.order_id;

-- 4.3  Revenue per country (aggregate + GROUP BY)
SELECT
    c.country_name,
    COUNT(DISTINCT o.order_id)  AS orders_count,
    SUM(p.price * oi.quantity)  AS total_revenue
FROM COUNTRY c
JOIN PLAN       p  ON p.country_id = c.country_id
JOIN ORDER_ITEM oi ON oi.plan_id   = p.plan_id
JOIN ORDERS     o  ON o.order_id   = oi.order_id
WHERE o.status = 'CONFIRMED'
GROUP BY c.country_name
HAVING total_revenue > 0
ORDER BY total_revenue DESC;

-- 4.4  Users who have placed at least one order (subquery)
SELECT name, email
FROM USER
WHERE user_id IN (
    SELECT DISTINCT user_id FROM ORDERS
);

-- 4.5  Plans ordered more than once (HAVING)
SELECT
    p.plan_name,
    c.country_name,
    SUM(oi.quantity) AS total_qty_sold
FROM ORDER_ITEM oi
JOIN PLAN    p ON oi.plan_id   = p.plan_id
JOIN COUNTRY c ON p.country_id = c.country_id
GROUP BY p.plan_id, p.plan_name, c.country_name
HAVING total_qty_sold > 0
ORDER BY total_qty_sold DESC;

-- 4.6  Open support tickets with user info
SELECT
    st.ticket_id,
    u.name,
    st.issue_type,
    st.status,
    st.created_at
FROM SUPPORT_TICKET st
JOIN USER u ON st.user_id = u.user_id
WHERE st.status IN ('OPEN','IN_PROGRESS');

-- 4.7  Payment success rate per order
SELECT
    o.order_id,
    u.name,
    o.total_amount,
    p.status AS payment_status,
    p.payment_date
FROM ORDERS o
JOIN USER    u ON o.user_id  = u.user_id
LEFT JOIN PAYMENT p ON o.order_id = p.order_id
ORDER BY o.order_id;


-- ─────────────────────────────────────────────────────────────
--  SECTION 5 – VIEWS
-- ─────────────────────────────────────────────────────────────

-- 5.1  View: Order Summary
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT
    o.order_id,
    u.name         AS customer_name,
    u.email,
    o.order_date,
    o.total_amount,
    o.status       AS order_status,
    p.status       AS payment_status
FROM ORDERS o
JOIN USER    u ON o.user_id  = u.user_id
LEFT JOIN PAYMENT p ON o.order_id = p.order_id;

SELECT * FROM vw_order_summary;

-- 5.2  View: Active SIM Activations
CREATE OR REPLACE VIEW vw_active_sims AS
SELECT
    a.activation_id,
    sp.sim_type,
    u.name          AS customer_name,
    a.activation_date,
    a.status
FROM ACTIVATION a
JOIN SIM_PROFILE sp ON a.sim_id   = sp.sim_id
JOIN ORDERS      o  ON a.order_id = o.order_id
JOIN USER        u  ON o.user_id  = u.user_id
WHERE a.status = 'ACTIVE';

SELECT * FROM vw_active_sims;


-- ─────────────────────────────────────────────────────────────
--  SECTION 6 – STORED FUNCTION
--  fn_calculate_order_total: returns computed total for an order
-- ─────────────────────────────────────────────────────────────

DROP FUNCTION IF EXISTS fn_calculate_order_total;

DELIMITER $$
CREATE FUNCTION fn_calculate_order_total(p_order_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;

    SELECT SUM(p.price * oi.quantity)
    INTO   v_total
    FROM   ORDER_ITEM oi
    JOIN   PLAN p ON oi.plan_id = p.plan_id
    WHERE  oi.order_id = p_order_id;

    RETURN IFNULL(v_total, 0.00);
END$$
DELIMITER ;

-- Test the function
SELECT fn_calculate_order_total(1) AS computed_total_order1;
SELECT fn_calculate_order_total(2) AS computed_total_order2;


-- ─────────────────────────────────────────────────────────────
--  SECTION 7 – STORED PROCEDURES
-- ─────────────────────────────────────────────────────────────

-- 7.1  sp_add_order_item: add a plan to an order & refresh total
DROP PROCEDURE IF EXISTS sp_add_order_item;

DELIMITER $$
CREATE PROCEDURE sp_add_order_item(
    IN  p_order_id INT,
    IN  p_plan_id  INT,
    IN  p_quantity INT,
    OUT p_result   VARCHAR(200)
)
BEGIN
    DECLARE v_order_exists INT DEFAULT 0;
    DECLARE v_plan_exists  INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: An unexpected SQL error occurred.';
    END;

    -- Validate order
    SELECT COUNT(*) INTO v_order_exists
    FROM ORDERS WHERE order_id = p_order_id AND status != 'CANCELLED';

    -- Validate plan
    SELECT COUNT(*) INTO v_plan_exists
    FROM PLAN WHERE plan_id = p_plan_id;

    IF v_order_exists = 0 THEN
        SET p_result = 'ERROR: Order not found or is cancelled.';
    ELSEIF v_plan_exists = 0 THEN
        SET p_result = 'ERROR: Plan not found.';
    ELSEIF p_quantity <= 0 THEN
        SET p_result = 'ERROR: Quantity must be greater than zero.';
    ELSE
        START TRANSACTION;
            INSERT INTO ORDER_ITEM (order_id, plan_id, quantity)
            VALUES (p_order_id, p_plan_id, p_quantity);

            UPDATE ORDERS
            SET total_amount = fn_calculate_order_total(p_order_id)
            WHERE order_id = p_order_id;
        COMMIT;
        SET p_result = CONCAT('SUCCESS: Item added. New total = ',
                              fn_calculate_order_total(p_order_id));
    END IF;
END$$
DELIMITER ;

-- Test the procedure
CALL sp_add_order_item(3, 4, 1, @out_msg);
SELECT @out_msg AS procedure_result;

-- ─────────────────────────────────────────────────
-- 7.2  sp_place_order: create a new order for a user
--       with one initial plan item
-- ─────────────────────────────────────────────────
DROP PROCEDURE IF EXISTS sp_place_order;

DELIMITER $$
CREATE PROCEDURE sp_place_order(
    IN  p_user_id  INT,
    IN  p_plan_id  INT,
    IN  p_quantity INT,
    OUT p_order_id INT,
    OUT p_result   VARCHAR(200)
)
BEGIN
    DECLARE v_user_exists INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_order_id = -1;
        SET p_result   = 'ERROR: Transaction failed and was rolled back.';
    END;

    SELECT COUNT(*) INTO v_user_exists FROM USER WHERE user_id = p_user_id;

    IF v_user_exists = 0 THEN
        SET p_order_id = -1;
        SET p_result = 'ERROR: User does not exist.';
    ELSE
        START TRANSACTION;
            INSERT INTO ORDERS (user_id, order_date, status)
            VALUES (p_user_id, NOW(), 'PENDING');

            SET p_order_id = LAST_INSERT_ID();

            INSERT INTO ORDER_ITEM (order_id, plan_id, quantity)
            VALUES (p_order_id, p_plan_id, p_quantity);

            UPDATE ORDERS
            SET total_amount = fn_calculate_order_total(p_order_id)
            WHERE order_id = p_order_id;
        COMMIT;
        SET p_result = CONCAT('SUCCESS: Order #', p_order_id, ' placed.');
    END IF;
END$$
DELIMITER ;

-- Test: place a new order for user 2 with plan 5
CALL sp_place_order(2, 5, 1, @new_order_id, @order_result);
SELECT @new_order_id AS new_order_id, @order_result AS result;


-- ─────────────────────────────────────────────────────────────
--  SECTION 8 – TRIGGERS
-- ─────────────────────────────────────────────────────────────

-- 8.1  TRIGGER: After a payment is marked SUCCESS,
--       automatically create an ACTIVATION record
--       and mark the order CONFIRMED.
DROP TRIGGER IF EXISTS trg_after_payment_success;

DELIMITER $$
CREATE TRIGGER trg_after_payment_success
AFTER INSERT ON PAYMENT
FOR EACH ROW
BEGIN
    DECLARE v_available_sim INT DEFAULT 0;

    IF NEW.status = 'SUCCESS' THEN
        -- Find an available SIM
        SELECT sim_id INTO v_available_sim
        FROM SIM_PROFILE
        WHERE status = 'AVAILABLE'
        LIMIT 1;

        IF v_available_sim > 0 THEN
            -- Create activation record
            INSERT INTO ACTIVATION (sim_id, order_id, activation_date, status)
            VALUES (v_available_sim, NEW.order_id, NOW(), 'ACTIVE');

            -- Mark SIM as assigned
            UPDATE SIM_PROFILE SET status = 'ASSIGNED'
            WHERE sim_id = v_available_sim;

            -- Confirm the order
            UPDATE ORDERS SET status = 'CONFIRMED'
            WHERE order_id = NEW.order_id;
        END IF;
    END IF;
END$$
DELIMITER ;

-- Test the trigger: insert a successful payment for order 3
INSERT INTO PAYMENT (order_id, payment_date, amount, status)
VALUES (3, NOW(), 649.00, 'SUCCESS');

-- Verify trigger results
SELECT * FROM ACTIVATION  ORDER BY activation_id DESC LIMIT 3;
SELECT * FROM ORDERS      WHERE order_id = 3;
SELECT * FROM SIM_PROFILE;


-- 8.2  TRIGGER: Log when a support ticket status changes
--       (uses a simple audit-style update; no extra table needed
--        to keep scope clean — we just track the transition here)
DROP TRIGGER IF EXISTS trg_ticket_status_update;

DELIMITER $$
CREATE TRIGGER trg_ticket_status_update
BEFORE UPDATE ON SUPPORT_TICKET
FOR EACH ROW
BEGIN
    -- Prevent re-opening a CLOSED ticket
    IF OLD.status = 'CLOSED' AND NEW.status != 'CLOSED' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot reopen a CLOSED support ticket.';
    END IF;
END$$
DELIMITER ;

-- Test: update an OPEN ticket to IN_PROGRESS
UPDATE SUPPORT_TICKET SET status = 'IN_PROGRESS' WHERE ticket_id = 1;
SELECT * FROM SUPPORT_TICKET;


-- ─────────────────────────────────────────────────────────────
--  SECTION 9 – CURSOR (with LOOP logic)
--  Generate a revenue summary report across all countries
-- ─────────────────────────────────────────────────────────────

DROP PROCEDURE IF EXISTS sp_revenue_report;

DELIMITER $$
CREATE PROCEDURE sp_revenue_report()
BEGIN
    DECLARE v_country   VARCHAR(100);
    DECLARE v_revenue   DECIMAL(10,2);
    DECLARE v_done      INT DEFAULT 0;

    -- Cursor over per-country revenue
    DECLARE cur_revenue CURSOR FOR
        SELECT
            c.country_name,
            SUM(p.price * oi.quantity) AS revenue
        FROM COUNTRY c
        JOIN PLAN       p  ON p.country_id = c.country_id
        JOIN ORDER_ITEM oi ON oi.plan_id   = p.plan_id
        JOIN ORDERS     o  ON o.order_id   = oi.order_id
        WHERE o.status = 'CONFIRMED'
        GROUP BY c.country_name;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    -- Temporary results table
    DROP TEMPORARY TABLE IF EXISTS tmp_revenue_report;
    CREATE TEMPORARY TABLE tmp_revenue_report (
        country_name VARCHAR(100),
        total_revenue DECIMAL(10,2)
    );

    OPEN cur_revenue;

    read_loop: LOOP
        FETCH cur_revenue INTO v_country, v_revenue;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO tmp_revenue_report VALUES (v_country, v_revenue);
    END LOOP read_loop;

    CLOSE cur_revenue;

    -- Return the report
    SELECT
        country_name,
        total_revenue,
        RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
    FROM tmp_revenue_report
    ORDER BY total_revenue DESC;

    DROP TEMPORARY TABLE IF EXISTS tmp_revenue_report;
END$$
DELIMITER ;

-- Run the report
CALL sp_revenue_report();


-- ─────────────────────────────────────────────────────────────
--  SECTION 10 – TRANSACTION MANAGEMENT
-- ─────────────────────────────────────────────────────────────

-- 10.1  Successful transaction with SAVEPOINT
START TRANSACTION;

    SAVEPOINT sp_before_ticket;

    INSERT INTO SUPPORT_TICKET (user_id, order_id, issue_type, status)
    VALUES (2, 2, 'Data Speed Issue', 'OPEN');

    SAVEPOINT sp_after_ticket;

    -- Simulate a plan price update (admin correction)
    UPDATE PLAN SET price = 549.00 WHERE plan_id = 1;

COMMIT;

SELECT * FROM SUPPORT_TICKET ORDER BY ticket_id DESC LIMIT 3;
SELECT plan_id, plan_name, price FROM PLAN WHERE plan_id = 1;

-- 10.2  Partial ROLLBACK using SAVEPOINT
START TRANSACTION;

    SAVEPOINT sp_start;

    UPDATE PLAN SET price = 999.00 WHERE plan_id = 2;  -- intentional test

    SAVEPOINT sp_after_update;

    -- Suppose we decide the price change was wrong
    ROLLBACK TO SAVEPOINT sp_after_update;

    -- Only commit the state before the bad update
ROLLBACK;

-- Verify price unchanged
SELECT plan_id, plan_name, price FROM PLAN WHERE plan_id = 2;

-- 10.3  ROLLBACK on error simulation
START TRANSACTION;

    INSERT INTO ORDERS (user_id, order_date, status)
    VALUES (1, NOW(), 'PENDING');

    SET @bad_order = LAST_INSERT_ID();

    -- This will succeed, order created
    SAVEPOINT sp_order_created;

    -- Simulate a bad FK (plan_id = 9999 does not exist) → will error
    -- Wrapped in proc; here we simply rollback manually for demo
    ROLLBACK;

SELECT 'ROLLBACK test complete — no orphan order created.' AS demo_result;


-- ─────────────────────────────────────────────────────────────
--  SECTION 11 – ADDITIONAL UTILITY QUERIES
-- ─────────────────────────────────────────────────────────────

-- 11.1  Total revenue (all confirmed orders)
SELECT SUM(total_amount) AS total_revenue
FROM ORDERS
WHERE status = 'CONFIRMED';

-- 11.2  Most popular plan
SELECT
    p.plan_name,
    c.country_name,
    SUM(oi.quantity) AS units_sold
FROM ORDER_ITEM oi
JOIN PLAN    p ON oi.plan_id   = p.plan_id
JOIN COUNTRY c ON p.country_id = c.country_id
GROUP BY p.plan_id, p.plan_name, c.country_name
ORDER BY units_sold DESC
LIMIT 1;

-- 11.3  Users with no orders
SELECT u.user_id, u.name, u.email
FROM USER u
WHERE u.user_id NOT IN (SELECT DISTINCT user_id FROM ORDERS);

-- 11.4  Average order value per user
SELECT
    u.name,
    COUNT(o.order_id)       AS num_orders,
    AVG(o.total_amount)     AS avg_order_value
FROM USER u
JOIN ORDERS o ON u.user_id = o.user_id
GROUP BY u.user_id, u.name
ORDER BY avg_order_value DESC;

-- 11.5  SIM Inventory status
SELECT
    sim_type,
    status,
    COUNT(*) AS count
FROM SIM_PROFILE
GROUP BY sim_type, status;

-- 11.6  Unresolved support tickets older than 7 days
SELECT
    st.ticket_id,
    u.name,
    st.issue_type,
    st.status,
    DATEDIFF(NOW(), st.created_at) AS days_open
FROM SUPPORT_TICKET st
JOIN USER u ON st.user_id = u.user_id
WHERE st.status IN ('OPEN','IN_PROGRESS')
  AND DATEDIFF(NOW(), st.created_at) > 7;

-- ─────────────────────────────────────────────────────────────
--  END OF PROJECT
-- =============================================================
