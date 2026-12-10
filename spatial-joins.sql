SELECT subways.name AS subway_name
  neighborhoods.name AS neihborhood_name
  neighborhoods.boroname AS borough

FROM nyc_neighborhoods AS neighborhoods
JOIN nyc_subway_stations AS subways
ON ST_Contains(neighborhoods.geom, subways.geom)
WHERE subways.name = 'Broad St'

--ST_Contains(A, B) true when  B is inside A
SELECT s.name AS station_name s.routes --select a row in a given table, s&n are just holderss 
FROM nyc_subway_stations AS s
JOIN nyc_neighborhoods AS n --connect neighbrohoods table to the stations table
  ON ST_Contains(n.geom, s.geom) --s in inside n 
WHERE  n.name ='Little Italy';

--ST_Intersects -finds every census block (c) whose shape touches or overlaps Battery Park (n).
SELECT SUM(c.popn_total) AS intersecting_population
FROM nyc_neighborhoods AS n
JOIN nyc_census_blocks AS c
  ON ST_Intersects(n.geom, c.geom)
WHERE n.name ='Battery Park'

--1. A transit app wants to tag every subway station with its neighborhood name and borough.
SELECT s.name AS station_name , n.name AS neighborhood, borough
FROM nyc_subway_stations as s
JOIN nyc_neighborhood AS n
   ON ST_Contains(n.geom, s.geom)

--2. An urban planner wants to rank neighborhoods by how many subway stations sit inside them.
SELECT 
  n.name AS neighborhood, 
  n.borough,
  COUNT(s.geom) AS Station_count
FROM nyc_neighborhoods AS n
LEFT JOIN nyc_subway_stations AS s
  ON ST_Contains(n.geom, s.geom)
GROUP BY n.name, n.borough
ORDER BY station_count DESC;


--3. emergency responders need a quick headcount of residents living in census blocks that intersect Battery Park
SELECT 
  n.name AS neighborhoods,
  SUM(c.popn_total) AS intersecting_population
FROM nyc_neighborhoods AS n
JOIN nyc_census_blocks AS c
  ON ST_Intersects(n.geom, c.geom)
WHERE n.name = "Battery Park"
GROUP BY n.name;


--4. A transit agency wants to see how many people live within a short ~500-foot walk of Times Sq - 42nd St.
SELECT 
  s.name AS Station_name,
  SUM(c.popn_total) AS Nearby_residents_500ft
FROM nyc_subway_stations AS s
JOIN nyc_census_blocks AS c
  ON ST_DWithin(c.geom, s.geom, 500)
WHERE s.name = 'Times Sq - 42nd St'


--5. A commuter guide wants every neighborhood that has at least one station serving the 6 train.
SELECT 
  n.name AS neighborhood,
  s.name AS borough

FROM nyc_neighborhoods AS n
JOIN nyc_subway_stations AS s
  ON ST_Coontains(n.geom, s.geom)
WHERE s.routes = '6'
  OR s.routes LIKE '6,%'
  OR s.routes LIKE '%,6,%'
  OR s.routes LIKE '%,6'


--6. A city maintenance team needs all street segments (nyc_streets) that cross into SoHo to schedule paving work.
SELECT
  s.name AS Streets_name,
  s.type AS Street_type
  n.name AS neighborhood
FROM nyc_streets AS s
JOIN nyc_neighborhoods AS n
  ON ST_Contains(s.geom, n.geom)
WHERE n.name = 'SoHo';

--7. A logistics planner looks for express subway stations located within 300 feet of a primary street or motorway for bus-to-rail transfers.

SELECT 
  s.name AS street_name,
  s.routes,
  STRING_AGG(DISTINCT st.name, ', ') AS nearby_major_roads
FROM nyc_subway_stations AS s
JOIN nyc_streets AS st
  ON ST_DWithin(s.geom, st.geom, 300)
WHERE st.type IN ('primary', 'motorway')
GROUP BY s.gid, s.name, s.routes

--8. A redistricting analyst checks which census blocks share a boundary edge with Central Park without sitting completely inside it.
SELECT 
  c.name AS census_block,
  c.popn_total AS total_population,
  n.name AS Adjacent_neighborhoods
FROM nyc_census_blocks AS c
JOIN nyc_neighborhoods AS n
  ON ST_Touches(c.geom, n.geom)
WHERE n.name ='Central Park';


--9. Nearest subway station to each neighbrhood
SELECT 
  n.name AS neighborhood,
  n.boroname AS borough,
  nearest.station_name,
  ROUND(nearest.distance_ft::numeric, 1) AS distance_ft
FROM nyc_neighborhoods AS n
CROSS JOIN LATERAL(
  SELECT
    s.name AS station_name, 
    ST_Distance(n.geom, s.geom) AS distance_ft
  FROM nyc_subway_stations AS s
  --Sort subway stations by their spatial distance from the current neighbourhood and return only the closest one
  ORDER BY s.geom <-> n.geom --<-> calculates the geometry distance used for ordering
  LIMIT 1
) AS nearest
ORDER BY n.name


--List the station name and neighborhood name for all subway stations inside neighborhoods located in Brooklyn. Avoid duplicate station rows if a match happens more than once.
SELECT DISTINCT
  s.name AS stationName,
  n.name AS neighborhood_name
FROM nyc_subway_stations AS s
JOIN nyc_neighborhoods AS n
ON ST_Within(s.geom, n.geom) --is s.geom in n.geom
WHERE n.boroname = 'Brooklyn'


--Find the total popn_asian across all census blocks located within 250 meters of the subway station named 'Canal St'. --28463
SELECT 
  s.gid,
  s.name AS station_name,
  SUM(cb.popn_asian) AS asian_population
FROM nyc_census_blocks AS cb
JOIN nyc_subway_stations AS s
  ON ST_DWithin(cb.geom, s.geom, 250)
WHERE s.name = 'Canal St'
GROUP BY s.gid, s.name, s.routes;
--List each distinct street name and type from nyc_streets that intersects the neighborhood 'Chinatown'.

SELECT DISTINCT 
  st.name AS street_name,
  st.type AS street_type
FROM nyc_streets AS st
JOIN nyc_neighborhoods AS n
ON ST_Intersects(st.geom, n.geom)
WHERE n.name = 'Chinatown'

--For every neighborhood in nyc_neighborhoods, return the neighborhood name, boroname, and the count of intersecting census blocks. Make sure neighborhoods with zero matches still appear.

SELECT 
  n.name AS neighborhood,
  n.boroname,
  COUNT(cb.geom) AS intersecting_blocks
FROM nyc_neighborhoods AS n
LEFT JOIN nyc_census_blocks AS cb
  ON ST_Intersects(n.geom, cb.geom)
GROUP BY n.gid, n.name, n.boroname
ORDER BY intersctig_blocks DESC, n.name


--Find the single closest subway station (name and routes) to the street named 'Broadway' (or to a specific street segment), along with its distance in meters.
SELECT
  nearest.name AS station_name,
  nearest.routes,
  ROUND(nearest.distance_m::numeric, 2) AS distance_m
FROM nyc_streets AS st
CROSS JOIN LATERAL (
  SELECT
    s2.name,
    s2.routes,
    ST_Distance(s2.geom, st.geom) AS distance_m
  FROM nyc_subway_stations AS s2
  ORDER BY s2.geom <-> st.geom
  LIMIT 1
) AS nearest
WHERE st.name = 'Broadway'
ORDER BY nearest.distance_m
LIMIT 1;