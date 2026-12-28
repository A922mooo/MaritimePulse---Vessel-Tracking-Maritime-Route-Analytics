USE Final_Project

-- PHASE 1 : DATA INITIATION -- 
/*========================================================
 MaritimePulse - Final Graduation Project
    Initial Data Exploration

    Purpose:
    Retrieve and inspect all six imported tables from the
    MaritimePulse database before performing normalization.

    Tables:
    1. Vessel_Tracklets
    2. Destination Ports
    3. Origin Ports
    4. Route_Prototypes
    5. Route_Metadata
    6. Route_Points

    Objective:
    - Understand the structure and contents of each table.
    - Identify columns and data types.
    - Examine relationships between tables.
    - Identify potential Primary Keys and Foreign Keys.
    - Prepare the data for database normalization.
=========================================================*/

-- 1. Vessel Tracklets
CREATE VIEW VESSEL_INFO AS
SELECT * FROM [dbo].[vessel_tracklets$];
SELECT * FROM VESSEL_INFO

-- 2. Destination Ports
CREATE VIEW Destination_Ports_INFO AS
SELECT * FROM [dbo].['Destination Ports$'];
SELECT * FROM Destination_Ports_INFO

-- 3. Origin Ports
CREATE VIEW Origin_Ports_INFO AS
SELECT * FROM [dbo].['Origin Ports$'];
SELECT * FROM Origin_Ports_INFO


-- 4. Route Prototypes
CREATE VIEW Prototypes_INFO AS
SELECT * FROM [dbo].[route_prototypes$];
SELECT * FROM Prototypes_INFO


-- 5. Route Metadata
CREATE VIEW Route_Metadata_INFO AS
SELECT * FROM [dbo].[route_metadata$];
SELECT * FROM Route_Metadata_INFO

-- 6. Route Points
CREATE VIEW Points_INFO AS
SELECT * FROM [dbo].[route_points$];
SELECT * FROM Points_INFO


----------------------------------------------
-- PHASE 2 : DATA PREPARATION --
/*=========================================================
    MaritimePulse - Final Graduation Project
    Data Preparation & Database Normalization

    Tables:
    1. vessel_tracklets$
    2. route_points$

    Objective:
    Validate idtracklet and idpoint and establish each
    column as the Primary Key of its respective table.

    Steps:
    1. Check for duplicate idtracklet and idpoint values.
    2. Check for NULL values in both columns.
    3. Modify both columns to NOT NULL.
    4. Add a PRIMARY KEY constraint to each column.

    Expected Result:
    - idtracklet contains no duplicate values.
    - idpoint contains no duplicate values.
    - Neither column allows NULL values.
    - idtracklet uniquely identifies each record
      in vessel_tracklets$.
    - idpoint uniquely identifies each record
      in route_points$.
=========================================================*/


-- Step 1: Check for duplicate idtracklet values
-- Identifies IDs appearing more than once.

With Check_Duplicates AS (
SELECT
    idtracklet,
    COUNT(*) AS Duplicate_Counts
FROM [dbo].[vessel_tracklets$]
GROUP BY idtracklet
HAVING COUNT(*) >= 2
)

SELECT * FROM Check_Duplicates


-- Step 2: Check for NULL values
-- Ensures that idtracklet has no missing identifiers.

WITH Check_NULLS AS (
SELECT
    COUNT(*) AS Null_Counts
FROM [dbo].[vessel_tracklets$]
WHERE idtracklet IS NULL)

SELECT * FROM Check_NULLS


-- Step 3: Modify idtracklet to NOT NULL
-- Prevents NULL values from being inserted.

ALTER TABLE [dbo].[vessel_tracklets$]
ALTER COLUMN idtracklet INT NOT NULL;


-- Step 4: Add UNIQUE constraint
-- Ensures that all idtracklet values are unique.

ALTER TABLE [dbo].[vessel_tracklets$]
ADD CONSTRAINT UQ_idtracklet UNIQUE (idtracklet);


-- Step 5: Add PRIMARY KEY constraint
-- Establishes idtracklet as the table's Primary Key.

ALTER TABLE [dbo].[vessel_tracklets$]
ADD CONSTRAINT PK_Idtracklet PRIMARY KEY (idtracklet);

--------------------------------------------------------
-- 1. Check for duplicate idpoint values
-- If this query returns rows, you must resolve duplicates before creating the PK.

With Check_Duplicates AS (
SELECT
    idpoint,
    COUNT(*) AS Duplicate_Counts
FROM [dbo].[route_points$]
GROUP BY idpoint
HAVING COUNT(*) >= 2
)
SELECT * FROM Check_Duplicates


-- 2. Check for NULL values
-- The Primary Key cannot contain NULL values.

With Check_NULLS AS (
SELECT
    COUNT(*) AS Null_Counts
FROM [dbo].[route_points$]
WHERE idpoint IS NULL)

select * from Check_NULLS


-- 3. Change idpoint to INT NOT NULL
-- Only if its current data type is compatible with INT.
ALTER TABLE [dbo].[route_points$]
ALTER COLUMN idpoint INT NOT NULL;


-- 4. Create the Primary Key
-- This automatically enforces uniqueness and NOT NULL.
ALTER TABLE [dbo].[route_points$]
ADD CONSTRAINT PK_IdPoint PRIMARY KEY (idpoint);

----------------------------------------------------------

/*=========================================================
    MaritimePulse - Final Graduation Project
    Data Preparation & Database Normalization

    Tables:
    1. route_metadata$
    2. route_prototypes$
    3. vessel_tracklets$

    Objective:
    Validate the route column across all three tables and
    establish a Primary Key in route_metadata$ and Foreign
    Key relationships in route_prototypes$ and
    vessel_tracklets$.

    Steps:
    1. Check for duplicate route values in all three tables.
    2. Check for NULL values in all three route columns.
    3. Modify all route columns to VARCHAR(10) NOT NULL.
    4. Add a PRIMARY KEY constraint to route_metadata$.
    5. Add a FOREIGN KEY constraint to route_prototypes$
       referencing route_metadata$(route).
    6. Add a FOREIGN KEY constraint to vessel_tracklets$
       referencing route_metadata$(route).

    Expected Result:
    - route is unique in route_metadata$.
    - route does not allow NULL values in all three tables.
    - route uniquely identifies each record in
      route_metadata$.
    - Every route in route_prototypes$ must exist in
      route_metadata$.
    - Every route in vessel_tracklets$ must exist in
      route_metadata$.
    - Referential integrity is maintained across all
      three tables.
=========================================================*/


-- 1. Check for duplicate route values

With Check_Duplicates AS (
SELECT
    route,
    COUNT(*) AS Duplicate_Counts
FROM [dbo].[route_metadata$]
GROUP BY route
HAVING COUNT(*) >= 2)

SELECT * FROM Check_Duplicates


-- 2. Check for NULL values
With Check_NULLS AS (
SELECT
    COUNT(*) AS Null_Counts
FROM [dbo].[route_metadata$]
WHERE route IS NULL)

SELECT * FROM Check_NULLS


-- 3. Modify route to VARCHAR(10) NOT NULL
ALTER TABLE [dbo].[route_metadata$]
ALTER COLUMN route VARCHAR(10) NOT NULL;


-- 4. Add a UNIQUE constraint
-- Ensures that every route value is unique.
ALTER TABLE [dbo].[route_metadata$]
ADD CONSTRAINT UQ_Route UNIQUE (route);


-- 5. Add a PRIMARY KEY constraint
-- Uniquely identifies each record in the table.
ALTER TABLE [dbo].[route_metadata$]
ADD CONSTRAINT PK_Route PRIMARY KEY (route);

-----------------------------------------------------------


-- 1. Check for duplicate route values
-- A route can appear multiple times in route_prototypes$,
-- because multiple prototypes may belong to the same route.
With Check_Duplicates AS (
SELECT
    route,
    COUNT(*) AS Duplicate_Counts
FROM [dbo].[route_prototypes$]
GROUP BY route
HAVING COUNT(*) >= 2)

select * from Check_Duplicates


-- 2. Check for NULL values
-- Checks whether route contains NULL values.
With Check_NULLS AS (
SELECT
    COUNT(*) AS Null_Counts
FROM [dbo].[route_prototypes$]
WHERE route IS NULL)

SELECT * FROM Check_NULLS


-- 3. Modify route to VARCHAR(10) NOT NULL
-- Ensures that every prototype record has a route value.
ALTER TABLE [dbo].[route_prototypes$]
ALTER COLUMN route VARCHAR(10) NOT NULL;

ALTER TABLE [dbo].[route_points$]
ALTER COLUMN route VARCHAR(10) NOT NULL;


-------------------------------------------------------------------

/*=========================================================
    MaritimePulse - Final Graduation Project
    Data Preparation & Database Normalization

    Table:
    1. route_classification

    Objective:
    Create a centralized route classification lookup table
    and establish Foreign Key relationships with all
    route-related tables.

    Steps:
    1. Create route_classification with:
       - route as the Primary Key.
       - route_type as a required column.

    2. Insert all route classifications:
       - R_0: Off-route.
       - R_01 to R_17: Actual Route.

    3. Establish Foreign Key relationships:
       - vessel_tracklets$ → route_classification.
       - route_metadata$ → route_classification.
       - route_prototypes$ → route_classification.
       - route_points$ → route_classification.

    Expected Result:
    - Each route label is uniquely identified.
    - Every route has a defined classification.
    - All route values in the related tables must exist
      in route_classification.
    - R_0 is supported as an Off-route classification.
    - Referential integrity is maintained across all
      route-related tables.

=========================================================*/

-- 1. Create a lookup table to classify route labels.
Create Table [dbo].[route_classification] (
route varchar(10)  PRIMARY KEY,
route_type varchar(20) NOT NULL
)

-- 2. Insert all route classifications (R_0 to R_17).
INSERT INTO [dbo].[route_classification] (route , route_type)
VALUES
('R_0' , 'Off_route'),
('R_01', 'Actual Route'),
('R_02', 'Actual Route'),
('R_03', 'Actual Route'),
('R_04', 'Actual Route'),
('R_05', 'Actual Route'),
('R_06', 'Actual Route'),
('R_07', 'Actual Route'),
('R_08', 'Actual Route'),
('R_09', 'Actual Route'),
('R_10', 'Actual Route'),
('R_11', 'Actual Route'),
('R_12', 'Actual Route'),
('R_13', 'Actual Route'),
('R_14', 'Actual Route'),
('R_15', 'Actual Route'),
('R_16', 'Actual Route'),
('R_17', 'Actual Route');

-- 3. Link vessel_tracklets$ to route_classification.
ALTER TABLE dbo.[vessel_tracklets$]
ADD CONSTRAINT FK_Route_Vessel FOREIGN KEY (route)
REFERENCES [route_classification](route)

-- 4. Link route_metadata$ to route_classification.
ALTER TABLE dbo.[route_metadata$]
ADD CONSTRAINT FK_Route_Vessel_Data
FOREIGN KEY (route)
REFERENCES [route_classification](route)

-- 5. Link route_prototypes$ to route_classification.
ALTER TABLE dbo.[route_prototypes$]
ADD CONSTRAINT FK_Route_Vessel_Prototype
FOREIGN KEY (route)
REFERENCES [route_classification](route)

-- 6. Link route_points$ to route_classification.
ALTER TABLE dbo.[route_points$]
ADD CONSTRAINT FK_Route_Vessel_Points
FOREIGN KEY (route)
REFERENCES [route_classification](route)

-------------------------------------------------------

 /*=========================================================
    MaritimePulse - Final Graduation Project
    Data Preparation & Database Normalization

    Tables:
    1. Route_Location
    2. Ports

    Objective:
    Create a centralized location lookup table to classify
    ports and ocean areas, then establish Foreign Key
    relationships with Ports and route_metadata$.

    Steps:
    1. Create Route_Location with:
       - location_name as the Primary Key.
       - location_type as a required column.

    2. Insert location classifications:
       - Seven locations classified as Ports.
       - ocean_north and ocean_south classified as Ocean Areas.

    3. Create Ports with:
       - portname as the Primary Key.
       - offname, longitude, latitude, and locode as attributes.

    4. Standardize the data types of the port and location
       columns in the source and route_metadata$ tables.

    5. Populate Ports using the records from Origin Ports$.

    6. Establish Foreign Key relationships:
       - Ports.portname → Route_Location.location_name.
       - route_metadata$.originport → Route_Location.location_name.
       - route_metadata$.destinationport → Route_Location.location_name.

    Expected Result:
    - Each location is uniquely identified.
    - Locations are classified as either Port or Ocean Area.
    - Ports contains the port details and geographical coordinates.
    - Route metadata references valid origin and destination locations.
    - Ocean areas are supported without being incorrectly
      stored as port records.
    - Referential integrity is maintained across the tables.

=========================================================*/

-- 1. Create a lookup table to classify ports and ocean areas.

CREATE TABLE [dbo].[Route_Location] (
    location_name VARCHAR(50) PRIMARY KEY,
    location_type VARCHAR(20) NOT NULL
);

-- 2. Insert all port and ocean area locations.
INSERT INTO [dbo].[Route_Location]
    (location_name, location_type)
VALUES
    ('DOUARNENEZ', 'Port'),
    ('MOLENE', 'Port'),
    ('USHANT', 'Port'),
    ('BREST', 'Port'),
    ('CAMARET', 'Port'),
    ('CONQUET', 'Port'),
    ('SEIN', 'Port'),
    ('ocean_north', 'Ocean Area'),
    ('ocean_south', 'Ocean Area');


-- 3. Create a Ports table to store port details and coordinates.
CREATE TABLE [dbo].[Ports] (
    portname VARCHAR(50) PRIMARY KEY,
    offname VARCHAR(100),
    longitude DECIMAL(10,6),
    latitude DECIMAL(10,6),
    locode VARCHAR(10) NULL
    );

-- 4. Standardize the data types and enforce NOT NULL constraints.
ALTER TABLE [dbo].['Origin Ports$']
ALTER COLUMN portname varchar(50) not null

ALTER TABLE [dbo].['Destination Ports$']
ALTER COLUMN portname varchar(50) not null

ALTER TABLE [dbo].[route_metadata$]
ALTER COLUMN originport varchar(50) not null

ALTER TABLE [dbo].[route_metadata$]
ALTER COLUMN destinationport varchar(50) not null


-- 5. Populate Ports using the records from Origin Ports$.
insert into [dbo].[Ports] (portname,offname,longitude ,latitude ,locode )
select portname,offname,longitude ,latitude ,locode from [dbo].['Origin Ports$']


-- 6. Link Ports to Route_Location through a Foreign Key.
ALTER TABLE [dbo].[Ports]
ADD CONSTRAINT FK_Ports_Locations
FOREIGN KEY (portname) REFERENCES [dbo].[Route_Location](location_name)


-- 7. Link route_metadata$ origin locations to Route_Location.
ALTER TABLE [dbo].[route_metadata$]
ADD CONSTRAINT FK_Route_Origin
FOREIGN KEY (originport)
REFERENCES [dbo].[Route_Location](location_name)

-- 8. Link route_metadata$ destination locations to Route_Location.
ALTER TABLE [dbo].[route_metadata$]
ADD CONSTRAINT FK_Route_Destination
FOREIGN KEY (destinationport)
REFERENCES [dbo].[Route_Location](location_name)


---------------------------------------------------------------------

-- Data Inspection--
SELECT * FROM VESSEL_INFO --Vessel_Tracklets
SELECT * FROM Destination_Ports_INFO --Destination_Ports
SELECT * FROM Origin_Ports_INFO --Origin_Ports
SELECT * FROM Prototypes_INFO --Prototypes
SELECT * FROM Route_Metadata_INFO --Route_Metadata
SELECT * FROM Points_INFO --Points

-- Converting the Time_Stamp to Datetime
update route_points$
set ts=try_convert(datetime2,ts,100)    

SELECT ts
from route_points$

---------------------------------------------------------

-- PHASE 3: EXPLORATORY DATA ANALYSIS & SQL ANALYSIS --
/*=========================================================
    MaritimePulse - Final Graduation Project
    Exploratory Data Analysis & SQL-Based Insights

    Objective:
    Analyze AIS vessel tracklets and route information
    to identify vessel movement patterns and route behavior.

    Analysis:
    1. Analyze SOG, COG, and Heading.
    2. Identify maximum and minimum vessel speeds.
    3. Compare vessel movement across routes.
    4. Analyze tracklet recording durations.
    5. Identify unusual vessel movement patterns.

=========================================================*/

--------------------------------------------------------------------
-- =========================================================
-- SECTION: VESSEL, ROUTE & AIS POINTS ANALYSIS
/*
    MaritimePulse - Final Graduation Project

    Overview:
    Analyze vessel tracklets, maritime routes, and
    recorded AIS points to explore vessel movement
    characteristics, route activity, and spatial-temporal
    patterns within the maritime dataset.
*/
-- =========================================================
----------------------------------------------------------------
-- Count the total number of unique tracklets.
WITH Number_Of_Tracklets AS (
SELECT Count(distinct idtracklet) as Number_of_Tracklets
FROM vessel_tracklets$ )

SELECT * FROM Number_Of_Tracklets

----------------------------------------

-- Count the number of unique tracklets for each route.
With Number_of_Tracklets_By_Routes AS (
SELECT route , count(distinct idtracklet) as Number_of_Tracklets
from vessel_tracklets$
group by route)

SELECT * FROM Number_of_Tracklets_By_Routes
order by Number_of_Tracklets DESC

-----------------------------------------
-- Calculate the maximum SOG and COG recorded across the five observations in each tracklet.
WITH MAX_SOG_COG_by_Tracklets AS (
SELECT TOP 10 idtracklet, MAX(Max_SOG) AS Maximum_SOG , MAX(Max_COG) AS Maximum_COG

FROM ( 
SELECT idtracklet,
(SELECT MAX(speed) from ( values (speed1) ,(speed2), (speed3) , (speed4) , (speed5)) as Tracklet(speed) ) as Max_SOG,

(SELECT MAX(course) from ( values (course1) , (course2) , (course3) , (course4) , (course5)) as Tracklet(course) ) as Max_COG

FROM vessel_tracklets$ ) AS Id_Tracklets_Data
group by idtracklet
ORDER BY MAX(Max_SOG) DESC)

SELECT * FROM MAX_SOG_COG_by_Tracklets
ORDER BY Maximum_SOG DESC

------------------------------------------

-- Identify the maximum recorded SOG and COG for each route.
WITH MAX_SOG_COG_by_Routes AS (
SELECT route , MAX(Max_SOG) AS Maximum_SOG , MAX(Max_COG) AS Maximum_COG

FROM (
SELECT route , (SELECT MAX(speed) from ( values (speed1) ,(speed2), (speed3) , (speed4) , (speed5)) as Tracklet(speed) ) as Max_SOG,

(SELECT MAX(course) from ( values (course1) , (course2) , (course3) , (course4) , (course5)) as Tracklet(course) ) as Max_COG

from vessel_tracklets$ ) as Routes_Data
group by route)

SELECT * FROM MAX_SOG_COG_by_Routes
order by Maximum_SOG DESC

-----------------------------------------------

-- Identify the minimum recorded SOG and COG for each route.
WITH MIN_SOG_COG_by_Routes AS (
SELECT route , MIN(Min_SOG) AS Minimum_SOG , MIN(Min_COG) AS Minimum_COG

FROM (
SELECT route , (SELECT MIN(speed) from ( values (speed1) ,(speed2), (speed3) , (speed4) , (speed5)) as Tracklet(speed) ) as Min_SOG,

(SELECT Min(course) from ( values (course1) , (course2) , (course3) , (course4) , (course5)) as Tracklet(course) ) as Min_COG

from vessel_tracklets$ ) as Routes_Data
group by route)

SELECT * FROM MIN_SOG_COG_by_Routes
order by Minimum_SOG ASC
---------------------------------------------------------------
-- Analyze highest speed and course statistics across the five AIS observations.
SELECT
    Observation_Number,

    MAX(SOG) AS Maximum_Speed,
    AVG(SOG) AS Average_Speed,

    MAX(COG) AS Maximum_Course,

    CASE
        WHEN ABS(AVG(SIN(RADIANS(COG)))) < 0.000000001
         AND ABS(AVG(COS(RADIANS(COG)))) < 0.000000001
        THEN NULL

        WHEN DEGREES(ATN2(
            AVG(SIN(RADIANS(COG))),
            AVG(COS(RADIANS(COG)))
        )) < 0
        THEN DEGREES(ATN2(
            AVG(SIN(RADIANS(COG))),
            AVG(COS(RADIANS(COG)))
        )) + 360

        ELSE DEGREES(ATN2(
            AVG(SIN(RADIANS(COG))),
            AVG(COS(RADIANS(COG)))
        ))
    END AS Circular_Mean_COG

FROM vessel_tracklets$ AS vt

CROSS APPLY (
    VALUES
        (1, vt.speed1, vt.course1),
        (2, vt.speed2, vt.course2),
        (3, vt.speed3, vt.course3),
        (4, vt.speed4, vt.course4),
        (5, vt.speed5, vt.course5)
) AS Observations(Observation_Number, SOG, COG)

GROUP BY Observation_Number
ORDER BY Observation_Number ASC;
-----------------------------------------------------------------

-- Analyze lowest speed and course statistics across the five AIS observations.
SELECT
    Observation_Number,

    MIN(SOG) AS Minimum_Speed,
    AVG(SOG) AS Average_Speed,

    MIN(COG) AS Minimum_Course,

    CASE
        WHEN ABS(AVG(SIN(RADIANS(COG)))) < 0.000000001
         AND ABS(AVG(COS(RADIANS(COG)))) < 0.000000001
        THEN NULL

        WHEN DEGREES(ATN2(
            AVG(SIN(RADIANS(COG))),
            AVG(COS(RADIANS(COG)))
        )) < 0
        THEN DEGREES(ATN2(
            AVG(SIN(RADIANS(COG))),
            AVG(COS(RADIANS(COG)))
        )) + 360

        ELSE DEGREES(ATN2(
            AVG(SIN(RADIANS(COG))),
            AVG(COS(RADIANS(COG)))
        ))
    END AS Circular_Mean_COG

FROM vessel_tracklets$ AS vt

CROSS APPLY (
    VALUES
        (1, vt.speed1, vt.course1),
        (2, vt.speed2, vt.course2),
        (3, vt.speed3, vt.course3),
        (4, vt.speed4, vt.course4),
        (5, vt.speed5, vt.course5)
) AS Observations(Observation_Number, SOG, COG)

GROUP BY Observation_Number
ORDER BY Observation_Number ASC;

-----------------------------------------------------------------
-- Analyze the number of recorded tracklets based on the year and month of their AIS observations.
WITH Number_Of_Tracklets_in_Years_and_Months AS (
    SELECT
        YEAR(rp.Timestamp_DateTime) AS Years,
        MONTH(rp.Timestamp_DateTime) AS Months,
        COUNT(DISTINCT vt.idtracklet) AS Number_of_Tracklets,
        DENSE_RANK() over (partition by  YEAR(rp.Timestamp_DateTime) order by  COUNT(DISTINCT vt.idtracklet) DESC)
        AS Rank_of_Year
    FROM vessel_tracklets$ AS vt
    INNER JOIN route_points$ AS rp
        ON rp.route = vt.route
    GROUP BY
        YEAR(rp.Timestamp_DateTime),
        MONTH(rp.Timestamp_DateTime)
)

SELECT *
FROM Number_Of_Tracklets_in_Years_and_Months
ORDER BY Years, Months DESC
----------------------------------------------------
-- Total number of Points : 11381
WITH TOTAL_NUMBER_OF_POINTS_IN_ROUTES AS (
    SELECT    
        COUNT(DISTINCT rp.idpoint) AS Total_Number_of_Points
    FROM route_points$ AS rp
)
SELECT *
FROM TOTAL_NUMBER_OF_POINTS_IN_ROUTES
ORDER BY Total_Number_of_Points DESC;

-----------------------------------------------------
-- Identify routes with at least 500 distinct recorded AIS points and rank them by the number of points.
WITH NUMBER_OF_POINTS_IN_ROUTES AS (
    SELECT
        rp.route,
        COUNT(DISTINCT rp.idpoint) AS Number_of_Points_Recorded
    FROM route_points$ AS rp
    GROUP BY rp.route
    HAVING COUNT(DISTINCT rp.idpoint) >= 500
)

SELECT *
FROM NUMBER_OF_POINTS_IN_ROUTES
ORDER BY Number_of_Points_Recorded DESC;
-----------------------------------------------------------------------

-- Calculate the number of recorded AIS points for each year and month.
WITH Number_of_Points_in_Years_and_Months AS (
    SELECT
        YEAR(Timestamp_DateTime) AS Years,
        MONTH(Timestamp_DateTime) AS Months,
        COUNT(DISTINCT idpoint) AS Number_of_Points
    FROM route_points$
    GROUP BY
        YEAR(Timestamp_DateTime),
        MONTH(Timestamp_DateTime)
)

SELECT *
FROM Number_of_Points_in_Years_and_Months
ORDER BY Number_of_Points DESC;

-----------------------------------------------------------------------
-- Rank routes by the number of recorded tracklets.
-- Identify the busiest routes.
WITH Route_Traffic_Ranking AS (
select vt.route , count(distinct vt.idtracklet) as Number_of_Tracklets,
DENSE_RANK() OVER (ORDER BY count(distinct vt.idtracklet) DESC) AS Route_Traffic_Rank
from vessel_tracklets$ vt
GROUP BY vt.route
)
SELECT * FROM Route_Traffic_Ranking
ORDER BY Number_of_Tracklets DESC
------------------------------------------------------------------------
-- Calculate the duration between the first and last observation for each tracklet.
WITH Duration_Difference AS (
SELECT 
vm.idtracklet,
vm.ts1_datetime as First_Observation , 
vm.ts5_datetime as Last_Observation , 
DATEDIFF(MINUTE , ts1_datetime , ts5_datetime) as Duration_Minutes
FROM vessel_tracklets$ as vm
)
SELECT * FROM Duration_Difference
ORDER BY Duration_Minutes DESC

-------------------------------------------------------------------------
-- Identify the top 10 route prototype_points with the highest recorded SOG.
WITH TOP10_POINTS_WITH_HIGH_SPEED_RECORD AS (
    SELECT TOP 10
        rp.idpoint,
        rp.route,
        rp.sog AS Maximum_Speed
    FROM route_points$ AS rp
    ORDER BY rp.sog DESC
)
SELECT *
FROM TOP10_POINTS_WITH_HIGH_SPEED_RECORD
ORDER BY Maximum_Speed DESC;
--------------------------------------------------------------------------
-- Identify the top 10 route points with the highest recorded COG.
WITH TOP10_POINTS_WITH_HIGH_COURSE_RECORD AS (
    SELECT TOP 10
        rp.idpoint,
        rp.route,
        rp.cog AS Maximum_Course
    FROM route_points$ AS rp
    ORDER BY rp.cog DESC
)
SELECT *
FROM TOP10_POINTS_WITH_HIGH_COURSE_RECORD
ORDER BY Maximum_Course DESC;
---------------------------------------------------------------------------
-- =========================================================
-- ROUTE DETAILS INFORMATION
/*
    Objective:
    Analyze a specific maritime route.

    Analysis:
    1. Calculate maximum speed and course per tracklet.
    2. Identify maximum speed and course per route.
    3. Count distinct tracklets and route points.
    4. Retrieve origin and destination ports.
*/
-- =========================================================
CREATE PROCEDURE Get_Route_Analytics
    @route VARCHAR(10)
AS
BEGIN

WITH Tracklets_Details AS (
Select vm.idtracklet, vm.route,
(SELECT MAX(speed) from (values (vm.speed1) ,(vm.speed2) , (vm.speed3) , (vm.speed4) , (vm.speed5)) as Observation(Speed))
AS Max_Speed,
(SELECT MAX(course) from (values (vm.course1) ,(vm.course2) , (vm.course3) , (vm.course4) , (vm.course5)) as Observation(course)) 
AS Max_Course
from vessel_tracklets$ as vm
where vm.route = @route
)

SELECT td.route,
rm.originport,
rm.destinationport,
MAX(td.Max_Speed) as Maximum_Speed, MAX(td.Max_Course) as Maximum_Course,
COUNT(DISTINCT td.idtracklet) as Number_of_Tracklets_Recorded,
COUNT(DISTINCT rp.idpoint) AS Number_of_Points_Recorded

FROM Tracklets_Details AS td
LEFT JOIN route_metadata$ as rm
on td.route = rm.route
LEFT JOIN route_points$ as rp
on td.route = rp.route

GROUP BY td.route,rm.originport,rm.destinationport

END

-- Execute the procedure.
EXEC Get_Route_Analytics @route = 'R_01'; ---- enter your route
-----------------------------------------------------------------------

-- =========================================================
-- SECTION: PORT-BASED ROUTE ANALYSIS
/*
    MaritimePulse - Final Graduation Project

    Overview:
    Analyze maritime routes and their origin and
    destination ports to explore port connectivity,
    route characteristics, and maritime movement
    patterns across the port network.
*/
-- =========================================================

-- Count recorded tracklets for each origin-destination port pair.
WITH Number_of_Tracklets_in_Each_Ports AS (
SELECT
    rm.originport,
    rm.destinationport,
    COUNT(DISTINCT vt.idtracklet) AS Number_Of_Tracklets
FROM route_metadata$ AS rm
INNER JOIN vessel_tracklets$ AS vt
    ON vt.route = rm.route
GROUP BY
    rm.originport,
    rm.destinationport
)
SELECT * FROM Number_of_Tracklets_in_Each_Ports
ORDER BY Number_Of_Tracklets DESC

------------------------------------------------------
-- Identify the maximum recorded SOG and COG for each origin-destination port pair.
WITH MAXIMUM_SOG_AND_COG_By_Ports AS (
    SELECT
        rm.originport,
        rm.destinationport,
        MAX(rp.SOG) AS Maximum_SOG,
        MAX(rp.COG) AS Maximum_COG
    FROM route_metadata$ AS rm
    INNER JOIN route_points$ AS rp
        ON rp.route = rm.route
    GROUP BY
        rm.originport,
        rm.destinationport
)

SELECT *
FROM MAXIMUM_SOG_AND_COG_By_Ports
ORDER BY Maximum_SOG DESC;

-------------------------------------------------------
-- This identify the top 10 longest routes and classify them based on their recorded distance.
WITH TOP10_Longest_Distance AS (
    SELECT TOP 10
        rm.route,
        rm.originport,
        rm.destinationport,
        MAX(rm.length) AS Highest_Distance,
        CASE
            WHEN MAX(rm.length) >= 35000 THEN 'Very-long-distance route'
            WHEN MAX(rm.length) >= 25000 THEN 'Medium-distance route'
            ELSE 'Short-distance route'
        END AS Distance_Status
    FROM route_metadata$ AS rm
    GROUP BY
        rm.route,
        rm.originport,
        rm.destinationport
    ORDER BY MAX(rm.length) DESC
)

SELECT *
FROM TOP10_Longest_Distance
ORDER BY Highest_Distance DESC;
--------------------------------------------------------
-- This identify the top 5 Shortest routes and classify them based on their recorded distance.
WITH TOP5_WITH_SHORTEST_DISTANCE AS (
select TOP 5 rm.route,
        rm.originport,
        rm.destinationport,
         MIN(rm.length) AS Distance_Recorded
from route_metadata$ as rm
    GROUP BY
        rm.route,
        rm.originport,
        rm.destinationport
ORDER BY MAX(rm.length) ASC
)
SELECT * FROM TOP5_WITH_SHORTEST_DISTANCE
ORDER BY Distance_Recorded ASC
----------------------------------------------------------
-- Compare the average route distance departing from each origin port against the overall average.
WITH Average_Route_Distance_Originports AS (
    SELECT
        rm.originport,
        AVG(rm.length) AS Average_Distance
    FROM route_metadata$ AS rm
    GROUP BY rm.originport
)
SELECT originport , Average_Distance , AVG(Average_Distance) OVER() Overall_Average,
CASE
    WHEN Average_Distance >= AVG(Average_Distance) OVER() THEN 'Above_Average'
    WHEN Average_Distance = AVG(Average_Distance) OVER() THEN 'Average'
    ELSE 'Below_Average'
END AS Status
FROM Average_Route_Distance_Originports
ORDER BY Average_Distance DESC;

-- Compare the average route distance departing from each destination port against the overall average.
WITH Average_Route_Distance_DestinationPorts AS (
    SELECT
        rm.destinationport,
        AVG(rm.length) AS Average_Distance
    FROM route_metadata$ AS rm
    GROUP BY rm.destinationport
)
SELECT destinationport , Average_Distance , AVG(Average_Distance) OVER() Overall_Average,
CASE
    WHEN Average_Distance >= AVG(Average_Distance) OVER() THEN 'Above_Average'
    WHEN Average_Distance = AVG(Average_Distance) OVER() THEN 'Average'
    ELSE 'Below_Average'
END AS Status
FROM Average_Route_Distance_DestinationPorts
ORDER BY Average_Distance DESC;

----------------------------------------------------------
-- Count the recorded route points for each origin-destination port pair.
WITH Number_of_Points_for_Each_Port_Pair AS (
    SELECT
        rm.originport,
        rm.destinationport,
        COUNT(DISTINCT rp.idpoint) AS Number_of_Points_Recorded
    FROM route_metadata$ AS rm
    INNER JOIN route_points$ AS rp
        ON rp.route = rm.route
    GROUP BY
        rm.originport,
        rm.destinationport
)
SELECT *
FROM Number_of_Points_for_Each_Port_Pair
ORDER BY Number_of_Points_Recorded DESC;
--------------------------------------------------------
-- Identify the most frequently used origin ports based on outgoing routes.

WITH Frequently_Used_Origin_Ports AS (
SELECT rm.originport , COUNT(DISTINCT route) as Number_of_Outgoing_Routes
FROM route_metadata$ as rm
GROUP BY  rm.originport
)
SELECT * FROM Frequently_Used_Origin_Ports
ORDER BY Number_of_Outgoing_Routes DESC

-- Identify the most frequently used destination ports based on incoming routes.
WITH Frequently_Used_Destination_Ports AS (
SELECT rm.destinationport , COUNT(DISTINCT route) as Number_of_Incoming_Routes
FROM route_metadata$ as rm
GROUP BY  rm.destinationport
)
SELECT * FROM Frequently_Used_Destination_Ports
ORDER BY Number_of_Incoming_Routes DESC

-----------------------------------------------------------------------

-- =========================================================
-- ORIGIN PORTS DETAILS INFORMATION
/*
    Objective:
    Analyze maritime activity and route characteristics
    associated with each origin port.

    Analysis:
    1. Calculate the highest recorded route distance.
    2. Identify maximum vessel speed and course.
    3. Count distinct tracklets and route points.
    4. Count route prototypes and connected routes.
    5. Compare average route distance across origin ports.
*/
-- =========================================================

Create Procedure Get_Origin_Ports_Data 
   @originport VARCHAR(25)
AS
BEGIN
  WITH Ports_Tracklets AS(
  SELECT rm.originport , COUNT(DISTINCT idtracklet) as Number_of_Tracklets
  FROM route_metadata$ AS rm
  inner join vessel_tracklets$ as vt
  on vt.route = rm.route
  GROUP BY rm.originport 
  ),
   Ports_Points AS (
  SELECT rm.originport , COUNT(DISTINCT idpoint) as Number_of_Points
  FROM route_metadata$ AS rm
  inner join route_points$ as rp
  on rp.route = rm.route
  GROUP BY rm.originport 
  ),
  Ports_Prototypes_Points AS (
  SELECT rm.originport , COUNT(DISTINCT pointnumber) as Number_of_Prototype_Points
  FROM route_metadata$ AS rm
  inner join route_prototypes$ as rp
  on rp.route = rm.route
  GROUP BY rm.originport 
  )
SELECT
    rm.originport,
        MAX(rm.length) AS Highest_Distance,
   pt.Number_of_Tracklets,
   pp.Number_of_Prototype_Points,
   p.Number_of_Points,
        MAX(rp.SOG) AS Maximum_Speed,
        MAX(rp.COG) AS Maximum_Course
FROM route_metadata$ AS rm
INNER JOIN route_points$ AS rp
    ON rp.route = rm.route
LEFT JOIN Ports_Tracklets AS pt
    ON pt.originport = rm.originport
LEFT JOIN Ports_Prototypes_Points AS pp
    ON pp.originport = rm.originport
LEFT JOIN Ports_Points AS p
    ON p.originport = rm.originport
WHERE @originport = rm.originport
GROUP BY
    rm.originport,
    pt.Number_of_Tracklets,
    pp.Number_of_Prototype_Points,
    p.Number_of_Points

END

EXEC Get_Origin_Ports_Data @originport= 'BREST' 

------------------------------------------------------------

Create Procedure Get_Destination_Ports_Data 
   @destinationport VARCHAR(25)
AS
BEGIN
  WITH Ports_Tracklets AS(
  SELECT rm.destinationport , COUNT(DISTINCT idtracklet) as Number_of_Tracklets
  FROM route_metadata$ AS rm
  inner join vessel_tracklets$ as vt
  on vt.route = rm.route
  GROUP BY rm.destinationport 
  ),
   Ports_Points AS (
  SELECT rm.destinationport , COUNT(DISTINCT idpoint) as Number_of_Points
  FROM route_metadata$ AS rm
  inner join route_points$ as rp
  on rp.route = rm.route
  GROUP BY rm.destinationport 
  ),
  Ports_Prototypes_Points AS (
  SELECT rm.destinationport , COUNT(DISTINCT pointnumber) as Number_of_Prototype_Points
  FROM route_metadata$ AS rm
  inner join route_prototypes$ as rp
  on rp.route = rm.route
  GROUP BY rm.destinationport 
  )
SELECT
    rm.destinationport ,
    MAX(rm.length) AS Highest_Distance,
  pt.Number_of_Tracklets,
  pp.Number_of_Prototype_Points,
  p.Number_of_Points,
    MAX(rp.SOG) AS Maximum_Speed,
    MAX(rp.COG) AS Maximum_Course

FROM route_metadata$ AS rm
INNER JOIN route_points$ AS rp
    ON rp.route = rm.route
LEFT JOIN Ports_Tracklets AS pt
    ON pt.destinationport = rm.destinationport
LEFT JOIN Ports_Prototypes_Points AS pp
    ON pp.destinationport = rm.destinationport
LEFT JOIN Ports_Points AS p
    ON p.destinationport = rm.destinationport
WHERE @destinationport = rm.destinationport
GROUP BY
    rm.destinationport,
    pt.Number_of_Tracklets,
    pp.Number_of_Prototype_Points,
    p.Number_of_Points
END

EXEC Get_Destination_Ports_Data @destinationport = 'ocean_south' 
------------------------------------------------------------------------





