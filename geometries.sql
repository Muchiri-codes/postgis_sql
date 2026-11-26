SELECT name FROM nyc_neighborhoods
--This is the general querrying pattern---
--SELECT <some columns> FROM <SOME table/data source> WHERE <some conditions>'--

--names of the neighborhoods in Brooklyn--
SELECT name FROM nyc_neighborhoods WHERE boroname = 'Brooklyn';

--no. of letters
SELECT char_Length(name) FROM nyc_neighborhoods WHERE boroname='Brooklyn';

SELECT avg(char_Length(name)), stddev(char_Length(name))
	FROM nyc_neighborhoods
	WHERE boroname ='Brooklyn';

--How many records are in the nyc_streets table?
SELECT COUNT(*) FROM nyc_streets;

--How many streets in NYC start with ‘B’?
SELECT COUNT(name) 
	FROM nyc_streets
	WHERE name LIKE 'B%'

--What is the population of the City of New York?
SELECT SUM(popn_total) AS total_population
FROM nyc_census_blocks;

--What is the population of the Bronx?
SELECT SUM(popn_total) AS popn_bronx
FROM nyc_census_blocks
WHERE boroname ='The Bronx';

--How many “neighborhoods” are in each borough?
SELECT boroname, COUNT(*)
FROM nyc_neighborhoods
GROUP BY boroname 

--For each borough, what percentage of the population is white?
SELECT 
	boroname,
	100.0 * SUM(popn_white)/SUM(popn_total) AS WHite_pct
FROM nyc_census_blocks
GROUP BY boroname

--===============================GEOMETRIES==============================
SELECT * FROM geometry_columns

















	