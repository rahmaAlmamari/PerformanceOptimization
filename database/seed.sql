-- ============================================================
-- PostgreSQL Performance Optimization Lab
-- Seed Data
-- ============================================================


-- ============================================================
-- Customers
-- 100,000 customers
-- ============================================================

INSERT INTO customers (
    first_name,
    last_name,
    email,
    city,
    country,
    created_at
)
SELECT
    'Customer',
    'User ' || gs,
    'customer' || gs || '@example.com',

    (
        ARRAY[
            'Muscat',
            'Sohar',
            'Salalah',
            'Nizwa',
            'Sur',
            'Barka'
        ]
    )[floor(random() * 6 + 1)::INTEGER],

    'Oman',

    CURRENT_TIMESTAMP
        - (random() * INTERVAL '5 years')

FROM generate_series(1, 100000) AS gs;


-- ============================================================
-- Products
-- 10,000 products
-- ============================================================

INSERT INTO products (
    name,
    category,
    price,
    stock_quantity,
    created_at
)
SELECT
    'Product ' || gs,

    (
        ARRAY[
            'Electronics',
            'Furniture',
            'Clothing',
            'Books',
            'Food',
            'Sports'
        ]
    )[floor(random() * 6 + 1)::INTEGER],

    round(
        (random() * 1000 + 10)::NUMERIC,
        2
    ),

    floor(random() * 1000)::INTEGER,

    CURRENT_TIMESTAMP
        - (random() * INTERVAL '3 years')

FROM generate_series(1, 10000) AS gs;


-- ============================================================
-- Employees
-- 5,000 employees
-- ============================================================

INSERT INTO employees (
    first_name,
    last_name,
    department,
    salary,
    hired_at
)
SELECT
    'Employee',
    'User ' || gs,

    (
        ARRAY[
            'Engineering',
            'Finance',
            'Sales',
            'HR',
            'Operations',
            'Marketing'
        ]
    )[floor(random() * 6 + 1)::INTEGER],

    round(
        (random() * 4000 + 500)::NUMERIC,
        2
    ),

    CURRENT_DATE
        - floor(random() * 3650)::INTEGER

FROM generate_series(1, 5000) AS gs;


-- ============================================================
-- Orders
-- 1,000,000 orders
-- ============================================================

INSERT INTO orders (
    customer_id,
    employee_id,
    status,
    total_amount,
    ordered_at
)
SELECT

    floor(random() * 100000 + 1)::BIGINT,

    floor(random() * 5000 + 1)::BIGINT,

    (
        ARRAY[
            'pending',
            'processing',
            'completed',
            'cancelled'
        ]
    )[floor(random() * 4 + 1)::INTEGER],

    round(
        (random() * 2000 + 10)::NUMERIC,
        2
    ),

    CURRENT_TIMESTAMP
        - (random() * INTERVAL '3 years')

FROM generate_series(1, 1000000);


-- ============================================================
-- Order Items
-- 3,000,000 order items
-- ============================================================

INSERT INTO order_items (
    order_id,
    product_id,
    quantity,
    unit_price
)
SELECT

    floor(random() * 1000000 + 1)::BIGINT,

    floor(random() * 10000 + 1)::BIGINT,

    floor(random() * 5 + 1)::INTEGER,

    round(
        (random() * 1000 + 5)::NUMERIC,
        2
    )

FROM generate_series(1, 3000000);


-- ============================================================
-- Update PostgreSQL statistics
-- ============================================================

ANALYZE customers;
ANALYZE products;
ANALYZE employees;
ANALYZE orders;
ANALYZE order_items;