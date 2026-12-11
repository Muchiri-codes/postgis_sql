--they most apply to polygons
-- rules include :
    -- Polygon rings must close
    -- Rings that define  holes should be inside rings 
    ---rings may not self intersect
    -- rings may not touch other rings, except at a point
    -- elements of multi-polygons may not touch each other

SELECT ST_Area(ST_GeometryFromText(
  'POLYGON((0 0, 0 1, 1 1,  2 1, 2 2, 1 2, 1 1, 1 0, 0 0))'
));
  
--Detecting validity
SELECT ST_IsValid(ST_GeometryFromText(
  'POLYGON((0 0, 0 1, 1 1,  2 1, 2 2, 1 2, 1 1, 1 0, 0 0))'
));
--false means invalid 

-- To know the reason for the invalidity
SELECT ST_IsValidReason(ST_GeometryFromText(
  'POLYGON((0 0, 0 1, 1 1,  2 1, 2 2, 1 2, 1 1, 1 0, 0 0))'
));

--Find all the invalid polygons and what their problem is
SELECT name, boroname, ST_IsValidReason(geom)
FROM nyc_neighborhoods
WHERE NOT ST_IsValid(geom);

--Reparing invalidity
  --involves stripping a polygon down to its simplest structures (rings) ensuring the rings follow the rules of validity, then building up new polygons that follow the rules of ring enclosure

-- Column for old invalid form
ALTER TABLE nyc_neighborhoods
  ADD COLUMN geom_invalid geometry
  DEFAULT NULL;

-- Fix invalid and save the original
UPDATE nyc_neighborhoods
  SET geom = ST_MakeValid(geom),
      geom_invalid = geom
  WHERE NOT ST_IsValid(geom);

-- Review
SELECT geom, ST_IsValidReason(geom_invalid)
  FROM nyc_neighborhoods
  WHERE geom_invalid IS NOT NULL;

  --Openjump Is the best tool for reparing invalidities