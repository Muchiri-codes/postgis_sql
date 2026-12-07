# postgis_sql
This folder contains every sql-related query that I write towards gettin better with postgis

## SPATIAL JOINS
ST_Intersects and ST_DWithin do the heavy lifting in most real queries.

## Read join functionalities like plain english
ST_Within(a.geom, b.geom) - is A within B?
ST_DWithin(A, B, dist) - Is A within dist of B - eg station that is within 500 ft ffrom neigborhood -
  ST_DWithin(s.geom, n.geom, 500)

  ### peculiar 
ST_Contains(A, B) - does A contain B

### TYPES OF JOINS
1. JOIN (Inner Join) — Keep Only Matches
    USE CASE: You only want rows that have a spatial match.

2. LEFT JOIN — keeps every row from the first (LEFT) table, even if nothing in the second table matches. Where there is no match, columns from the right table become NULL, and COUNT(s.geom) gives 0 instead of omitting the row.

3. CROSS JOIN LATERAL — "For Each Row on the Left, Run a Subquery Using That Row"
  A normal subquery cannot see a column from the outer query's current row. LATERAL lets a subquery reference n.geom (the current neighborhood row) and return its own top result—such as the single closest station via ORDER BY s.geom <-> n.geom LIMIT 1.
  
4. RIGHT JOIN - Returns all rows from the right table and matched rows from the left (unmatched left columns are NULL) and the count is 0 instead of omitting the row.

5. FULL JOIN (FULL OUTER JOIN) keeps every row on both tables and where there is no match, the value is defaulted to null and the count is 0 instead of being ommitted. Used when auditing or comparing two datasets to see both what matched and what is missing on either side (for example, checking which neighborhoods have no stations and which stations fall outside any neighborhood polygon).

6. CROSS JOIN - just pairs every row from the first table with the rows in the second table.
    if first table has 3 rows and the second has 4 rows, the total rows become 12