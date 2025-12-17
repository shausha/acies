-- 0. How will you filter for the specific product group assigned to you.
CREATE TABLE `filtered_data` AS SELECT * FROM
    `mergeddata2`
WHERE
    `Category` = 'INNERWEAR'
        AND `Segment` = 'INTIMATE APPAREL';

SELECT 
    COUNT(*) AS column_count
FROM
    INFORMATION_SCHEMA.COLUMNS
WHERE
    TABLE_NAME = 'filtered_data';

SELECT 
    COUNT(*) AS row_count
FROM
    `filtered_data`;

SELECT 
    *
FROM
    work.`filtered_data`;

-- 1. How many columns does each data have & 2. How many rows does each data have
-- Column
SELECT 
    'vendor' AS Metadata, COUNT(*) AS column_count
FROM
    INFORMATION_SCHEMA.COLUMNS
WHERE
    table_name = 'vendor'
        AND table_schema = 'work' 
UNION ALL SELECT 
    'data - copy' AS Transaction_data, COUNT(*) AS column_count
FROM
    INFORMATION_SCHEMA.COLUMNS
WHERE
    table_name = 'data - copy'
        AND table_schema = 'work' 
UNION ALL SELECT 
    'mergeddata2' AS Merged_data, COUNT(*) AS column_count
FROM
    INFORMATION_SCHEMA.COLUMNS
WHERE
    table_name = 'mergeddata2'
        AND table_schema = 'work' 
UNION ALL SELECT 
    'filtered_data' AS filtered_data, COUNT(*) AS column_count
FROM
    INFORMATION_SCHEMA.COLUMNS
WHERE
    table_name = 'filtered_data'
        AND table_schema = 'work';

-- Row
SELECT 
    'vendor' AS table_name, COUNT(*) AS row_count
FROM
    `work`.`vendor` 
UNION ALL SELECT 
    'data - copy' AS table_name, COUNT(*) AS row_count
FROM
    `work`.`data - copy` 
UNION ALL SELECT 
    'mergeddata2' AS table_name, COUNT(*) AS row_count
FROM
    `work`.`mergeddata2` 
UNION ALL SELECT 
    'filtered_data' AS table_name, COUNT(*) AS row_count
FROM
    `work`.`filtered_data`;

-- 3. What is the unique identifier in the dataset

SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT CONCAT(`PRFLCD`,
                `SKUID`,
                `OFFRPERDID`,
                `FRCSTLVLID`,
                `HISTCORRCTNID`,
                `VEHID`,
                `SPRDNR`,
                `OFFRID`,
                `OFFRPRFLPRCPTID`,
                `OFFRSKULINEID`,
                `FSVEHID`,
                `FSSPRDNR`,
                `SLSCLSCD`,
                `PGWGHTPCT`,
                `FSPROMTNTYPID`,
                `FSPROMTNSUBTYPID`,
                `FSORDRBLDRTYPID`,
                `AGGPRCID`,
                `AVGPRCAMT`,
                `DISCNTPCT`,
                `COMSNPRGRMIND`,
                `FRNTCVRIND`,
                `BACKCVRIND`,
                `MICRNCPSLTNIND`,
                `VERTSPRDIND`,
                `WINGTYPID`,
                `GATEFLDTYPID`,
                `SPCLPGTYPID`,
                `BKINTOBKTYPID`,
                `FSBRCHRSCTNID`,
                `TVIND`,
                `MGZNIND`,
                `CLBRTYTSTMNLTYPID`,
                `XPERTTSTMNLTYPID`,
                `CUSTTSTMNLIND`,
                `FSBESTPRCTYPID`,
                `WSLIND`,
                `NEWPRODIND`,
                `FSSGMTLINEID`,
                `FSVISLSTNTYPID`,
                `FSSHDEFCUSID`,
                `THREESIXTYVIEWIND`,
                `EDUCTNUSEIND`,
                `EDUCTNFORMULAIND`,
                `EDUCTNBENEFITSIND`,
                `SHADESCOUNT`,
                `INTRDCTNPERDID`,
                `COIOFFSET`,
                `OFFRDESCTXT`,
                `OFFRSKUSETID`,
                `SLSPRCAMT`,
                `NRFORQTY`,
                `PRCPTCNT`,
                `MLTPLSPRDIND`,
                `REGPRCAMT`,
                `TOTCOSTAMT`,
                `UNITSPLTPCT`,
                `GRSSLSAMT`,
                `UNITQTY`,
                `SLSTYPID`,
                `CREATUSERID`,
                `CREATTS`,
                `LASTUPDTUSERID`,
                `LASTUPDTTS`,
                `FSVEHCLSCD`,
                `MLTPLVEHIND`,
                `MLTPLCUSTVEHIND`,
                `ENRGYCHRTPOSTNNM`,
                `PYMTTYP`,
                `Profile Name`,
                `SKU Name`,
                `Business`,
                `Category`,
                `Segment`,
                `Form Group`,
                `Form`,
                `Brand Positioning`,
                `Brand`,
                `Sub-Brand`,
                `Sub-Brand Group`,
                `Target Consumer Group`)) AS unique_combinations
FROM
    mergeddata2;
	
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'work'  -- Replace wi0th your actual database name
  AND TABLE_NAME = 'filtered_data'          -- Replace with your table name
  AND COLUMN_NAME NOT IN (
    SELECT COLUMN_NAME
    FROM filtered_data
    GROUP BY COLUMN_NAME
    HAVING COUNT(*) > 1
  );

-- 4. What is the level of the data

-- 5. How many 'period' of data is present in your data
SELECT COUNT(DISTINCT OFFRPERDID) AS Period_Count
FROM work.`filtered_data`;

-- 6. What are the various inter-related variables in the data? How are they related?

--  7. Calculate the different Measures of Central Tendency, Measures of Dispersion
-- Measure of Central Tendency    
SELECT 
    'AVGPRCAMT' AS Variable,
    AVG(AVGPRCAMT) AS Mean,
    MIN(AVGPRCAMT) AS Min,
    MAX(AVGPRCAMT) AS Max,
    (MAX(AVGPRCAMT) + MIN(AVGPRCAMT)) / 2 AS Median,  -- Calculate median differently
    COUNT(AVGPRCAMT) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'DISCNTPCT' AS Variable,
    AVG(DISCNTPCT) AS Mean,
    MIN(DISCNTPCT) AS Min,
    MAX(DISCNTPCT) AS Max,
    (MAX(DISCNTPCT) + MIN(DISCNTPCT)) / 2 AS Median,
    COUNT(DISCNTPCT) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'SLSPRCAMT' AS Variable,
    AVG(SLSPRCAMT) AS Measure,
    MIN(SLSPRCAMT) AS Min,
    MAX(SLSPRCAMT) AS Max,
    (MAX(SLSPRCAMT) + MIN(SLSPRCAMT)) / 2 AS Median,
    COUNT(SLSPRCAMT) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'NRFORQTY' AS Variable,
    AVG(NRFORQTY) AS Measure,
    MIN(NRFORQTY) AS Min,
    MAX(NRFORQTY) AS Max,
    (MAX(NRFORQTY) + MIN(NRFORQTY)) / 2 AS Median,
    COUNT(NRFORQTY) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'REGPRCAMT' AS Variable,
    AVG(REGPRCAMT) AS Measure,
    MIN(REGPRCAMT) AS Min,
    MAX(REGPRCAMT) AS Max,
    (MAX(REGPRCAMT) + MIN(REGPRCAMT)) / 2 AS Median,
    COUNT(REGPRCAMT) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'TOTCOSTAMT' AS Variable,
    AVG(TOTCOSTAMT) AS Measure,
    MIN(TOTCOSTAMT) AS Min,
    MAX(TOTCOSTAMT) AS Max,
    (MAX(TOTCOSTAMT) + MIN(TOTCOSTAMT)) / 2 AS Median,
    COUNT(TOTCOSTAMT) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'GRSSLSAMT' AS Variable,
    AVG(GRSSLSAMT) AS Measure,
    MIN(GRSSLSAMT) AS Min,
    MAX(GRSSLSAMT) AS Max,
    (MAX(GRSSLSAMT) + MIN(GRSSLSAMT)) / 2 AS Median,
    COUNT(GRSSLSAMT) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'UNITQTY' AS Variable,
    AVG(UNITQTY) AS Measure,
    MIN(UNITQTY) AS Min,
    MAX(UNITQTY) AS Max,
    (MAX(UNITQTY) + MIN(UNITQTY)) / 2 AS Median,
    COUNT(UNITQTY) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'PGWGHTPCT' AS Variable,
    AVG(PGWGHTPCT) AS Measure,
    MIN(PGWGHTPCT) AS Min,
    MAX(PGWGHTPCT) AS Max,
    (MAX(PGWGHTPCT) + MIN(PGWGHTPCT)) / 2 AS Median,
    COUNT(PGWGHTPCT) AS Count
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'Active Reps' AS Variable,
    AVG(`Active Reps`) AS Measure,
    MIN(`Active Reps`) AS Min,
    MAX(`Active Reps`) AS Max,
    (MAX(`Active Reps`) + MIN(`Active Reps`)) / 2 AS Median,
    COUNT(`Active Reps`) AS Count
FROM 
    `filtered_data`;
    
    
-- Measure of Dispersion
SELECT 
    'AVGPRCAMT' AS Variable,
    VAR_POP(AVGPRCAMT) AS Variance,
    STDDEV_POP(AVGPRCAMT) AS StdDev,
    MAX(AVGPRCAMT) - MIN(AVGPRCAMT) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'DISCNTPCT' AS Variable,
    VAR_POP(DISCNTPCT) AS Variance,
    STDDEV_POP(DISCNTPCT) AS StdDev,
    MAX(DISCNTPCT) - MIN(DISCNTPCT) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'SLSPRCAMT' AS Variable,
    VAR_POP(SLSPRCAMT) AS Variance,
    STDDEV_POP(SLSPRCAMT) AS StdDev,
    MAX(SLSPRCAMT) - MIN(SLSPRCAMT) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'NRFORQTY' AS Variable,
    VAR_POP(NRFORQTY) AS Variance,
    STDDEV_POP(NRFORQTY) AS StdDev,
    MAX(NRFORQTY) - MIN(NRFORQTY) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'REGPRCAMT' AS Variable,
    VAR_POP(REGPRCAMT) AS Variance,
    STDDEV_POP(REGPRCAMT) AS StdDev,
    MAX(REGPRCAMT) - MIN(REGPRCAMT) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'TOTCOSTAMT' AS Variable,
    VAR_POP(TOTCOSTAMT) AS Variance,
    STDDEV_POP(TOTCOSTAMT) AS StdDev,
    MAX(TOTCOSTAMT) - MIN(TOTCOSTAMT) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'GRSSLSAMT' AS Variable,
    VAR_POP(GRSSLSAMT) AS Variance,
    STDDEV_POP(GRSSLSAMT) AS StdDev,
    MAX(GRSSLSAMT) - MIN(GRSSLSAMT) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'UNITQTY' AS Variable,
    VAR_POP(UNITQTY) AS Variance,
    STDDEV_POP(UNITQTY) AS StdDev,
    MAX(UNITQTY) - MIN(UNITQTY) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'PGWGHTPCT' AS Variable,
    VAR_POP(PGWGHTPCT) AS Variance,
    STDDEV_POP(PGWGHTPCT) AS StdDev,
    MAX(PGWGHTPCT) - MIN(PGWGHTPCT) AS `Range`
FROM 
    `filtered_data`

UNION ALL

SELECT 
    'Active Reps' AS Variable,
    VAR_POP(`Active Reps`) AS Variance,
    STDDEV_POP(`Active Reps`) AS StdDev,
    MAX(`Active Reps`) - MIN(`Active Reps`) AS `Range`
FROM 
    `filtered_data`;

-- 8. How many different SKUs are there in the portfolio assigned to you
SELECT COUNT(DISTINCT SKUID) AS num_unique_skus
FROM `filtered_data`;

-- 9. What are the top selling SKUs in the portfolio assigned to you
SELECT SKUID, SUM(GRSSLSAMT) AS total_sales_amount
FROM `filtered_data`
GROUP BY SKUID
ORDER BY total_sales_amount DESC
LIMIT 10;

-- 10. What is the total # of customers purchasing the products in the portfolio assigned to you
SELECT COUNT(DISTINCT CONCAT_WS('_', OFFRPERDID, SKUID, SLSPRCAMT, NRFORQTY, PRFLCD, OFFRSKULINEID)) AS total_unique_customers
FROM `filtered_data`;

-- 14. What are the different derived variables you can create from the data. Elaborate with reasons on how you think it will be useful for the business
UPDATE `filtered_data`
SET AVGPRCAMT = (SLSPRCAMT + REGPRCAMT) / 2;

select * from `filtered_data`;