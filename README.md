# PostgreSQL Performance Optimization Lab

## Overview

This repository is a practical PostgreSQL performance laboratory created to apply and demonstrate the concepts learned while studying PostgreSQL, particularly query optimization, indexing, database design, and performance analysis.

The main purpose of this repository is not only to learn PostgreSQL concepts theoretically, but to experiment with them in a real PostgreSQL environment and measure their actual impact.

The experiments will follow a simple process:

1. Build a PostgreSQL database with a realistic dataset.
2. Write and execute queries against the database.
3. Analyze how PostgreSQL executes those queries.
4. Identify possible performance problems.
5. Apply a PostgreSQL optimization technique.
6. Run the same query again.
7. Compare the before and after execution plans and performance.
8. Measure the improvement using actual PostgreSQL execution statistics.

The experiments in this repository will continue to grow as I learn more PostgreSQL optimization techniques. The first experiment focuses on **indexing**, but it will not be the last one.

Future experiments may explore other techniques such as:

- Different index types
- Composite indexes
- Partial indexes
- Query rewriting
- Join optimization
- `EXPLAIN` and `EXPLAIN ANALYZE`
- PostgreSQL statistics
- Query planner behavior
- Database design improvements
- Other query optimization techniques learned during the PostgreSQL course

The goal is to build practical experience by testing each technique against the same performance laboratory rather than only learning the concepts theoretically.

---

# KPI Objective

This repository supports the following KPI objective:

> **Complete at least one specialized PostgreSQL course focused on query optimization, indexing, and database design, and apply the learned concepts to improve at least one production query by reducing its response time by 20% or more by Q4 2026.**

The performance laboratory provides a controlled environment where PostgreSQL optimization techniques can be tested and measured.

The first experiment focuses on indexing and demonstrates a significant reduction in query execution time.

> **Important:** The experiments in this repository are performed in a controlled local PostgreSQL environment. They demonstrate the application of PostgreSQL optimization techniques and measurable performance improvements. They are not presented as production measurements.

---

# 1. PostgreSQL Performance Environment

## 1.1. Why PostgreSQL?

PostgreSQL is the database system being studied as part of the PostgreSQL learning objective.

Instead of relying only on an online SQL editor, this project uses a real PostgreSQL server running locally in a Docker container. This allows the experiments to use actual PostgreSQL execution plans, indexes, statistics, and performance measurements.

The PostgreSQL server used for this laboratory is:

- PostgreSQL version: 17.10
- Database: `performance_lab`
- Host: `localhost`
- Port: `5433`

The PostgreSQL server runs inside Docker.

---

## 1.2. Why Use `psql`?

`psql` is the official command-line client for PostgreSQL.

It allows me to connect directly to the PostgreSQL server and:

- Execute SQL queries
- Create and modify database objects
- Insert and inspect data
- Create indexes
- Run `ANALYZE`
- Use `EXPLAIN`
- Use `EXPLAIN ANALYZE`
- Inspect query execution plans
- Measure query execution time

For this project, `psql` is especially important because the goal is to study how PostgreSQL actually executes queries.

For example:

```sql

EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;

```

This does not only execute the query. It also provides information about the execution plan and actual execution time.

## 1.3. Installing psql

`psql` is a PostgreSQL client and does not require installing the PostgreSQL server directly on the host machine.

The PostgreSQL server for this project runs inside Docker.

On Ubuntu, `psql` can be installed using the PostgreSQL client package:

```bash
sudo apt update
sudo apt install postgresql-client
```

After installation, verify that `psql` is available:

```bash
psql --version
```

Example:

```bash 
psql (PostgreSQL) 16.14
```

The local `psql` client in this project is version 16.14, while the PostgreSQL server running inside Docker is version 17.10.

The client is used to connect to the PostgreSQL 17 server.

# 2. Running the PostgreSQL Database

The PostgreSQL server is started using Docker Compose.

From the project directory:

```bash
docker compose up -d
```

The PostgreSQL container can then be checked using:

```bash
docker ps
```

![one](./images/create_db.png)

# 3. Connecting to the Database

The database can be accessed using:

```bash
psql -h localhost -p 5433 -U postgres -d performance_lab
```

After entering the PostgreSQL password which is `postgres`, the PostgreSQL prompt appears:

```bash
performance_lab=#
```

At this point, SQL commands can be executed directly against the performance laboratory database.

The PostgreSQL server version can also be verified using:

```bash
SELECT version();
```

![one](./images/create_db2.png)


# 4. Database Schema

The database schema is defined in:

**[DB_Scheam_File](./database/schema.sql)**

The purpose of the schema is to create a simple but sufficiently large dataset that can be used to experiment with query performance.

![one](./images/erd.png)

![one](./images/run_scheam_into_db.png)


# 5. Seed Data

The initial data is generated and inserted using:

**[DB_SeedData_File](./database/seed.sql)**

![one](./images/insert_seed_data.png)

![one](./images/insert_seed_data2.png)

# 6. Experiments

Here we will list all the experiments we will try in our DB as the following:

## 6.1. Experiment 01 — Indexing

**Purpose**

This is the first performance optimization experiment in this repository.

It focuses on one of the most important PostgreSQL optimization techniques:
``` 
Indexing
```
The purpose is to determine whether creating an index on a column used in a WHERE condition can improve query performance.
The experiment follows this process:
```
Run query without index
        ↓
Analyze execution plan
        ↓
Record execution time
        ↓
Create index
        ↓
Update PostgreSQL statistics
        ↓
Run the same query again
        ↓
Analyze execution plan
        ↓
Compare results
```


**Step 1 — Run the Query Before Optimization**

The first step is to execute the query without an index on customer_id.

The query is:
```sql
EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
```
And this is the output for that:

```
rahma-almamari@rahma-almamari-T1420i:~/rihal/PerformanceOptimization$ psql -h localhost -p 5433 -U postgres -d performance_lab
Password for user postgres: 
psql (16.14 (Ubuntu 16.14-0ubuntu0.24.04.1), server 17.10)
WARNING: psql major version 16, server major version 17.
         Some psql features might not work.
Type "help" for help.

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                      QUERY PLAN                                                       
-----------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16288.43 rows=11 width=47) (actual time=5.113..158.621 rows=6 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on orders  (cost=0.00..15287.33 rows=5 width=47) (actual time=34.552..146.759 rows=2 loops=3)
         Filter: (customer_id = 50000)
         Rows Removed by Filter: 333331
 Planning Time: 4.911 ms
 Execution Time: 158.973 ms
(8 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                      QUERY PLAN                                                      
----------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16288.43 rows=11 width=47) (actual time=2.283..40.478 rows=6 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on orders  (cost=0.00..15287.33 rows=5 width=47) (actual time=18.831..29.995 rows=2 loops=3)
         Filter: (customer_id = 50000)
         Rows Removed by Filter: 333331
 Planning Time: 0.095 ms
 Execution Time: 40.508 ms
(8 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                      QUERY PLAN                                                      
----------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16288.43 rows=11 width=47) (actual time=1.950..36.011 rows=6 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on orders  (cost=0.00..15287.33 rows=5 width=47) (actual time=13.409..28.608 rows=2 loops=3)
         Filter: (customer_id = 50000)
         Rows Removed by Filter: 333331
 Planning Time: 0.075 ms
 Execution Time: 36.034 ms
(8 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                      QUERY PLAN                                                      
----------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16288.43 rows=11 width=47) (actual time=2.930..37.231 rows=6 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on orders  (cost=0.00..15287.33 rows=5 width=47) (actual time=11.984..28.840 rows=2 loops=3)
         Filter: (customer_id = 50000)
         Rows Removed by Filter: 333331
 Planning Time: 0.077 ms
 Execution Time: 37.260 ms
(8 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                     QUERY PLAN                                                      
---------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16288.43 rows=11 width=47) (actual time=1.847..44.468 rows=6 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on orders  (cost=0.00..15287.33 rows=5 width=47) (actual time=8.168..34.793 rows=2 loops=3)
         Filter: (customer_id = 50000)
         Rows Removed by Filter: 333331
 Planning Time: 0.065 ms
 Execution Time: 44.491 ms
(8 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                     QUERY PLAN                                                      
---------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16288.43 rows=11 width=47) (actual time=3.079..38.145 rows=6 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on orders  (cost=0.00..15287.33 rows=5 width=47) (actual time=3.299..28.483 rows=2 loops=3)
         Filter: (customer_id = 50000)
         Rows Removed by Filter: 333331
 Planning Time: 0.148 ms
 Execution Time: 38.176 ms
(8 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                     QUERY PLAN                                                      
---------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16288.43 rows=11 width=47) (actual time=2.948..44.830 rows=6 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on orders  (cost=0.00..15287.33 rows=5 width=47) (actual time=6.733..35.549 rows=2 loops=3)
         Filter: (customer_id = 50000)
         Rows Removed by Filter: 333331
 Planning Time: 0.121 ms
 Execution Time: 44.859 ms
(8 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                     QUERY PLAN                                                      
---------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16288.43 rows=11 width=47) (actual time=2.311..36.899 rows=6 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on orders  (cost=0.00..15287.33 rows=5 width=47) (actual time=9.676..27.894 rows=2 loops=3)
         Filter: (customer_id = 50000)
         Rows Removed by Filter: 333331
 Planning Time: 0.111 ms
 Execution Time: 36.928 ms
(8 rows)

performance_lab=# 
```

The execution time was measured eight times.

**Before Indexing**
| Run | Execution Time |
| --: | -------------: |
|   1 |      158.973 ms|
|   2 |      40.508 ms |
|   3 |      36.034 ms |
|   4 |      37.260 ms |
|   5 |      44.491 ms |
|   6 |      38.176 ms |
|   7 |      44.859 ms |
|   8 |      36.928 ms |


**Step 2 — Create an Index**

The next step is to create an index on the column used by the query:

```sql
CREATE INDEX idx_orders_customer_id
ON orders(customer_id);
```

The index is named `idx_orders_customer_id` it is created on `orders.customer_id`, the purpose of the index is to provide PostgreSQL with a more efficient way to locate rows matching a specific `customer_id`.

```
performance_lab=# CREATE INDEX idx_orders_customer_id
ON orders(customer_id);
CREATE INDEX
performance_lab=# 
```

**Step 3 — Update PostgreSQL Statistics**

After creating the index, PostgreSQL statistics are updated using:

```sql
ANALYZE orders;
```

`ANALYZE` collects statistics about the table that PostgreSQL's query planner can use when deciding how to execute queries.

This helps the planner make an informed decision about whether the new index provides a better execution strategy.

```
performance_lab=# ANALYZE orders;
ANALYZE
performance_lab=# 
```

**Step 4 — Run the Same Query After Optimization**

The exact same query is executed again:
```sql
EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
```
The query itself has not changed. Only the database structure has changed by adding the index.

The Output:

```
performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                           QUERY PLAN                                                           
--------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on orders  (cost=4.51..47.56 rows=11 width=47) (actual time=0.153..0.241 rows=6 loops=1)
   Recheck Cond: (customer_id = 50000)
   Heap Blocks: exact=6
   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..4.51 rows=11 width=0) (actual time=0.127..0.127 rows=6 loops=1)
         Index Cond: (customer_id = 50000)
 Planning Time: 0.691 ms
 Execution Time: 0.303 ms
(7 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                           QUERY PLAN                                                           
--------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on orders  (cost=4.51..47.56 rows=11 width=47) (actual time=0.102..0.119 rows=6 loops=1)
   Recheck Cond: (customer_id = 50000)
   Heap Blocks: exact=6
   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..4.51 rows=11 width=0) (actual time=0.076..0.077 rows=6 loops=1)
         Index Cond: (customer_id = 50000)
 Planning Time: 0.340 ms
 Execution Time: 0.336 ms
(7 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                           QUERY PLAN                                                           
--------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on orders  (cost=4.51..47.56 rows=11 width=47) (actual time=0.055..0.064 rows=6 loops=1)
   Recheck Cond: (customer_id = 50000)
   Heap Blocks: exact=6
   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..4.51 rows=11 width=0) (actual time=0.038..0.039 rows=6 loops=1)
         Index Cond: (customer_id = 50000)
 Planning Time: 0.325 ms
 Execution Time: 0.280 ms
(7 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                           QUERY PLAN                                                           
--------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on orders  (cost=4.51..47.56 rows=11 width=47) (actual time=0.055..0.065 rows=6 loops=1)
   Recheck Cond: (customer_id = 50000)
   Heap Blocks: exact=6
   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..4.51 rows=11 width=0) (actual time=0.041..0.042 rows=6 loops=1)
         Index Cond: (customer_id = 50000)
 Planning Time: 0.170 ms
 Execution Time: 0.143 ms
(7 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                           QUERY PLAN                                                           
--------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on orders  (cost=4.51..47.56 rows=11 width=47) (actual time=0.056..0.094 rows=6 loops=1)
   Recheck Cond: (customer_id = 50000)
   Heap Blocks: exact=6
   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..4.51 rows=11 width=0) (actual time=0.042..0.046 rows=6 loops=1)
         Index Cond: (customer_id = 50000)
 Planning Time: 0.174 ms
 Execution Time: 0.175 ms
(7 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                           QUERY PLAN                                                           
--------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on orders  (cost=4.51..47.56 rows=11 width=47) (actual time=0.071..0.081 rows=6 loops=1)
   Recheck Cond: (customer_id = 50000)
   Heap Blocks: exact=6
   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..4.51 rows=11 width=0) (actual time=0.057..0.058 rows=6 loops=1)
         Index Cond: (customer_id = 50000)
 Planning Time: 0.184 ms
 Execution Time: 0.189 ms
(7 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                           QUERY PLAN                                                           
--------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on orders  (cost=4.51..47.56 rows=11 width=47) (actual time=0.072..0.082 rows=6 loops=1)
   Recheck Cond: (customer_id = 50000)
   Heap Blocks: exact=6
   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..4.51 rows=11 width=0) (actual time=0.057..0.057 rows=6 loops=1)
         Index Cond: (customer_id = 50000)
 Planning Time: 0.168 ms
 Execution Time: 0.166 ms
(7 rows)

performance_lab=# EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 50000;
                                                           QUERY PLAN                                                           
--------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on orders  (cost=4.51..47.56 rows=11 width=47) (actual time=0.043..0.051 rows=6 loops=1)
   Recheck Cond: (customer_id = 50000)
   Heap Blocks: exact=6
   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..4.51 rows=11 width=0) (actual time=0.032..0.032 rows=6 loops=1)
         Index Cond: (customer_id = 50000)
 Planning Time: 0.125 ms
 Execution Time: 0.189 ms
(7 rows)

performance_lab=# 
```

The execution time was measured eight times.

**After Indexing**
| Run | Execution Time |
| --: | -------------: |
|   1 |       0.303 ms |
|   2 |       0.336 ms |
|   3 |       0.280 ms |
|   4 |       0.143 ms |
|   5 |       0.175 ms |
|   6 |       0.189 ms |
|   7 |       0.166 ms |
|   8 |       0.189 ms |


**Step 5 — Before vs After**

The main comparison uses the median execution time.

1. Before Indexing

Sorted: 36.034, 36.928, 37.260, 38.176, 40.508, 44.491, 44.859, 158.973

Median: (38.176+40.508)/2 = 39.342 ms

2. After Indexing

Sorted: 0.143, 0.166, 0.175, 0.189, 0.189, 0.280, 0.303, 0.336

Median: (0.189+0.189)/2 = 0.189 ms


|     Result          | Median Execution Time |
| ------------------- | --------------------: |
| **Before Indexing** |         **39.342 ms** |
| **After Indexing**  |          **0.189 ms** |

The percentage reduction is calculated using:
```
Percentage Reduction = ((Before - After) / Before) × 100
```

Substituting the measured values:
```
Percentage Reduction = ((39.342 - 0.189) / 39.342) × 100 
Percentage Reduction = 99.52%
```

**Step 6 - KPI Target Achievement**

The KPI target for the optimization portion of the objective is:

```
Reduce the response time of at least one query by 20% or more.
```

The experiment achieved:

```
Target:       ≥ 20%
Actual:       ≈ 99.5%
```

Therefore: `99.4% > 20%`

The experiment successfully demonstrates a measurable performance improvement that significantly exceeds the required 20% target.




