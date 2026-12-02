SELECT ST_AsText(geom)
FROM geometries


--rplace the Y with x to get the x_coordinate of the point
SELECT ST_Y(geom) AS Y_Coordinate
FROM geometries
WHERE name = 'Point'

--lngth of a linestring(path b2n locations ) also ST_StartPoint/ ST_EndPoint/NPoints
SELECT ST_Length(geom)
FROM geometries
WHERE name = 'Linestring'

--============POLYGONS=======
SELECT ST_AsText(geom)
FROM geometries
WHERE name LIKE 'Polygon%'

--calculating area 
SELECT name, ST_Area(geom) --display name and the area
	FROM geometries
	WHERE name LIKE 'Polygon%'

--collection - multipoint, multilineString/multiploygon/geometrycolletion
SELECT name, ST_AsText(geom)
	FROM geometries
	WHERE name LIKE 'Collection%'



SELECT ST_AsGeoJSON(ST_GeomFromGML('<gml:Point><gml:coordinates>1,1</gml:coordinates></gml:Point>'));

-- SPATIAL JOINS - wher  things get nice

SELECT
  subways.name AS subway_name,
  neighborhoods.name AS neighborhood_name,
  neighborhoods.boroname AS borough
FROM nyc_neighborhoods AS neighborhoods
JOIN nyc_subway_stations AS subways
ON ST_Contains(neighborhoods.geom, subways.geom)
WHERE subways.name = 'Broad St';




