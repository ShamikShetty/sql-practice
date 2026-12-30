# sql-practice
SQL practice solutions: window functions, CTEs, data modeling

# SQL Practice

Practice solutions for SQL interview problems, grouped by topic. Each file has a short comment on the approach and any mistake I made on the way.

## Folders
- `01-window-functions/`: ranking, LAG/LEAD, running totals, NTILE, top-N per group
- More topics are added as I go (CTEs, deduplication, pivots, data modeling)

## Window functions cheat sheet

**ROW_NUMBER**: gives every row a unique number (1, 2, 3...), even when values tie.
```sql
SELECT *, ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS rn
FROM employee;
```

**RANK**: ties get the same rank, then the next rank is skipped (1, 2, 2, 4).
```sql
SELECT *, RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk
FROM employee;
```

**DENSE_RANK**: ties get the same rank and no rank is skipped (1, 2, 2, 3).
```sql
SELECT *, DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk
FROM employee;
```

**LAG**: reads a value from the previous row.
```sql
SELECT id, temperature, recordDate,
       LAG(temperature) OVER (ORDER BY recordDate) AS prev_temp
FROM Weather;
```

**LEAD**: reads a value from the next row.
```sql
SELECT id, temperature, recordDate,
       LEAD(temperature) OVER (ORDER BY recordDate) AS next_temp
FROM Weather;
```

**Running total**: an aggregate with ORDER BY inside OVER sums from the first row to the current row.
```sql
SELECT *, SUM(amount) OVER (PARTITION BY member_id ORDER BY pay_date) AS running_total
FROM payments;
```

**Moving average**: a frame clause limits the window (current row plus the 2 before it).
```sql
AVG(amount) OVER (PARTITION BY member_id ORDER BY pay_date
                  ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
```

**NTILE**: splits the ordered rows into n buckets of near-equal size. It splits by row position, not by amount. If the rows don't divide evenly, the first buckets get one extra row.
```sql
SELECT *, NTILE(4) OVER (ORDER BY total_paid DESC) AS quartile
FROM member_costs;
```

## ROWS vs RANGE
`ROWS` counts physical rows. `RANGE` treats rows with the same ORDER BY value as peers, so tied rows share a total.
```
-- Values 10, 20, 20, 30, running sum ordered by value:
-- ROWS  -> 10, 30, 50, 80
-- RANGE -> 10, 50, 50, 80
```
Note: with ORDER BY and no frame clause, the default is RANGE from the start to the current row, so `AVG(...) OVER (ORDER BY ...)` is a cumulative average, not a moving one.

## Lessons from my mistakes
- Don't use GROUP BY with a window function to get top rows per group. The window function already does the per-group work.
- LAG and LEAD need ORDER BY inside OVER, or "previous" has no meaning.
- Use MAX() around the final column when a problem wants one value, or NULL if none exists (second highest salary).
- Date subtraction depends on the database: PostgreSQL `date1 - date2` gives days, MySQL needs `DATEDIFF(date1, date2)`.
- Put the final ORDER BY in the outer query. ORDER BY inside a subquery or CTE doesn't decide the output order.
