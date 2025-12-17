ALTER TABLE `vendor` 
DROP COLUMN Gender;
-- ====================================================================================================================
-- Removing duplicates in metadata
USE work;  -- Replace 'work' with your actual database name

-- Step 2: Create a temporary table with distinct rows
CREATE TABLE Unique_SKUs_Attributes_List_temp AS
SELECT DISTINCT
    PRFLCD, 
	`Profile Name`, 
	SKUID, 
	`SKU Name`, 
	Business, 
	Category, 
	Segment, 
	`Form Group`, 
	Form, 
	`Brand Positioning`, 
	Brand, 
	`Sub-Brand`, 
	`Sub-Brand Group`, 
	`Target Consumer Group`
FROM `vendor`;

-- Step 3: Drop the original table
DROP TABLE `vendor`;

-- Step 4: Rename the temporary table to the original table name
ALTER TABLE Unique_SKUs_Attributes_List_temp
RENAME TO `vendor`;

-- ========================================================================================================
-- printing duplicates of metadata
SELECT 
    COUNT(*) - COUNT(DISTINCT CONCAT_WS(',',
        PRFLCD, 
        `Profile Name`, 
        SKUID, 
        `SKU Name`, 
        Business, 
        Category, 
        Segment, 
        `Form Group`, 
        Form, 
        `Brand Positioning`, 
        Brand, 
        `Sub-Brand`, 
        `Sub-Brand Group`, 
        `Target Consumer Group`
    )) AS duplicate_rows_vendordata
FROM `vendor`;

select * from work.`vendor`;
-- =================================================================================================================================
-- Merging two data
CREATE TABLE `MergedData` AS
SELECT
    a.*,  -- Select all columns from the first table
    b.`Profile Name`,
    b.`SKU Name`,
    b.`Business`,
    b.`Category`,
    b.`Segment`,
    b.`Form Group`,
    b.`Form`,
    b.`Brand Positioning`,
    b.`Brand`,
    b.`Sub-Brand`,
    b.`Sub-Brand Group`,
    b.`Target Consumer Group`
FROM `data - copy` a
LEFT JOIN `vendor` b
ON a.`PRFLCD` = b.`PRFLCD` AND a.`SKUID` = b.`SKUID`;

-- print number of columns in MergedData
SELECT COUNT(*) AS column_count
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'MergedData';

-- print number of rows in merged data
SELECT COUNT(*)
FROM work.`MergedData`;

-- print total duplicates ans(NULL)
SELECT SUM(duplicate_count - 1) AS total_duplicates
FROM (
    SELECT
        COUNT(*) as duplicate_count
    FROM `MergedData`
    GROUP BY
        `PRFLCD`,
        `SKUID`,
        `OFFRPERDID`, `FRCSTLVLID`, `HISTCORRCTNID`, `VEHID`, `SPRDNR`,
        `OFFRID`, `OFFRPRFLPRCPTID`, `OFFRSKULINEID`, `FSVEHID`,
        `FSSPRDNR`, `SLSCLSCD`, `PGWGHTPCT`, `FSPROMTNTYPID`,
        `FSPROMTNSUBTYPID`, `FSORDRBLDRTYPID`, `AGGPRCID`, `AVGPRCAMT`,
        `DISCNTPCT`, `COMSNPRGRMIND`, `FRNTCVRIND`, `BACKCVRIND`,
        `MICRNCPSLTNIND`, `VERTSPRDIND`, `WINGTYPID`, `GATEFLDTYPID`,
        `SPCLPGTYPID`, `BKINTOBKTYPID`, `FSBRCHRSCTNID`, `TVIND`, `MGZNIND`,
        `CLBRTYTSTMNLTYPID`, `XPERTTSTMNLTYPID`, `CUSTTSTMNLIND`,
        `FSBESTPRCTYPID`, `WSLIND`, `NEWPRODIND`, `FSSGMTLINEID`,
        `FSVISLSTNTYPID`, `FSSHDEFCUSID`, `THREESIXTYVIEWIND`, `EDUCTNUSEIND`,
        `EDUCTNFORMULAIND`, `EDUCTNBENEFITSIND`, `SHADESCOUNT`,
        `INTRDCTNPERDID`, `COIOFFSET`, `OFFRDESCTXT`, `OFFRSKUSETID`,
        `SLSPRCAMT`, `NRFORQTY`, `PRCPTCNT`, `MLTPLSPRDIND`, `REGPRCAMT`,
        `TOTCOSTAMT`, `UNITSPLTPCT`, `GRSSLSAMT`, `UNITQTY`, `SLSTYPID`,
        `CREATUSERID`, `CREATTS`, `LASTUPDTUSERID`, `LASTUPDTTS`, `FSVEHCLSCD`,
        `MLTPLVEHIND`, `MLTPLCUSTVEHIND`, `ENRGYCHRTPOSTNNM`, `PYMTTYP`,
        `Profile Name`, `SKU Name`, `Business`, `Category`, `Segment`,
        `Form Group`, `Form`, `Brand Positioning`, `Brand`, `Sub-Brand`,
        `Sub-Brand Group`, `Target Consumer Group`
    HAVING COUNT(*) > 1
) as subquery;

-- duplicated count based on (OFFRSKULINEID) becaues 11 rows increased after mergeing the data
SELECT COUNT(*)
FROM (
    SELECT `OFFRSKULINEID`
    FROM `MergedData`
    GROUP BY `OFFRSKULINEID`
    HAVING COUNT(`OFFRSKULINEID`) > 1
) as duplicates;

-- 22 Duplicates
SELECT `OFFRSKULINEID`
FROM `MergedData`
WHERE `OFFRSKULINEID` IN (
    SELECT `OFFRSKULINEID`
    FROM `MergedData`
    GROUP BY `OFFRSKULINEID`
    HAVING COUNT(`OFFRSKULINEID`) > 1
);

-- printing the 11 duplicates
SELECT distinct `OFFRSKULINEID`
FROM (
    SELECT `OFFRSKULINEID`
    FROM `MergedData`
    GROUP BY `OFFRSKULINEID`
    HAVING COUNT(`OFFRSKULINEID`) > 1
) as duplicates;

-- ============================================================================================================
-- Getting index of respective duplicate skuid
ALTER TABLE `vendor`
ADD COLUMN `index_id` INT;

SET SQL_SAFE_UPDATES = 0;

SET @index = -1;
UPDATE `vendor`
SET `index_id` = (@index := @index + 1);
SET SQL_SAFE_UPDATES = 1;

CREATE TEMPORARY TABLE temp_index_update (
    temp_id INT AUTO_INCREMENT PRIMARY KEY,
    unique_id INT
);

INSERT INTO temp_index_update (unique_id)
SELECT `index_id` -- Replace `id` with your actual unique key column
FROM `vendor`;

DROP TEMPORARY TABLE IF EXISTS temp_index_update;
-- =============================================================================================================================================================
-- index value created for merged data
-- Step 1: Add a new column `index_id` to the `mergeddata` table
ALTER TABLE mergeddata
ADD COLUMN index_id INT;

-- Step 2: Disable safe updates to allow the UPDATE statement without a WHERE clause
SET SQL_SAFE_UPDATES = 0;

-- Step 3: Initialize a variable to hold the index value
SET @index = -1;

-- Step 4: Update `mergeddata` to set `index_id` incrementally
UPDATE mergeddata
SET index_id = (@index := @index + 1);

-- Step 5: Enable safe updates again for safety
SET SQL_SAFE_UPDATES = 1;

-- Step 6: Create a temporary table to hold the mapping between original unique ids and new index ids
CREATE TEMPORARY TABLE temp_index_update (
    temp_id INT AUTO_INCREMENT PRIMARY KEY,
    OFFRSKULINEID INT,
    index_id INT
);

-- Step 7: Insert into the temporary table the original unique ids and their corresponding index ids
INSERT INTO temp_index_update (OFFRSKULINEID, index_id)
SELECT OFFRSKULINEID, index_id
FROM (
    SELECT OFFRSKULINEID, index_id,
           ROW_NUMBER() OVER (ORDER BY index_id) AS row_num -- Ensure a consistent order by index_id
    FROM mergeddata
) AS ranked_data;

-- Step 8: Drop the temporary table once the mapping is stored
DROP TEMPORARY TABLE IF EXISTS temp_index_update;
-- ===================================================================================================================
SELECT distinct `index_id`
FROM `MergedData`
WHERE `OFFRSKULINEID` IN (
    SELECT `OFFRSKULINEID`
    FROM `MergedData`
    GROUP BY `OFFRSKULINEID`
    HAVING COUNT(`OFFRSKULINEID`) > 1
);

-- ====================================================================

SELECT DISTINCT M.`index_id`, M.`SKUID`
FROM `MergedData` M
WHERE M.`OFFRSKULINEID` IN (
    SELECT `OFFRSKULINEID`
    FROM `MergedData`
    GROUP BY `OFFRSKULINEID`
    HAVING COUNT(`OFFRSKULINEID`) > 1
);

-- =======================================================================================

SELECT DISTINCT v.index_id
FROM `vendor` v
JOIN (
    SELECT SKUID
    FROM MergedData
    WHERE OFFRSKULINEID IN (
        SELECT OFFRSKULINEID
        FROM MergedData
        GROUP BY OFFRSKULINEID
        HAVING COUNT(*) > 1
    )
) AS md_duplicates ON v.SKUID = md_duplicates.SKUID;

select * from `vendor`;
-- ================================================
SET SQL_SAFE_UPDATES = 0;

DELETE FROM `vendor`
WHERE `index_id` IN (8527, 18469);

ALTER TABLE `vendor` 
DROP COLUMN index_id;

SELECT count(*) from `vendor`;

-- ================================================

-- final merge

CREATE TABLE `MergedData2` AS
SELECT
    a.*,  -- Select all columns from the first table
    b.`Profile Name`,
    b.`SKU Name`,
    b.`Business`,
    b.`Category`,
    b.`Segment`,
    b.`Form Group`,
    b.`Form`,
    b.`Brand Positioning`,
    b.`Brand`,
    b.`Sub-Brand`,
    b.`Sub-Brand Group`,
    b.`Target Consumer Group`
FROM `data - copy` a
LEFT JOIN `vendor` b
ON a.`PRFLCD` = b.`PRFLCD` AND a.`SKUID` = b.`SKUID`;


-- print number of columns in MergedData
SELECT COUNT(*) AS column_count
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'MergedData2';

-- print number of rows
SELECT COUNT(*)
FROM work.`MergedData2`;
-- =======================================================================================
-- filter the data

CREATE TABLE `filtered_data` AS
SELECT * FROM `mergeddata2`
WHERE `Category` = 'INNERWEAR' AND `Segment` = 'INTIMATE APPAREL';

SELECT COUNT(*) AS column_count
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'filtered_data';

SELECT COUNT(*) AS row_count
FROM `filtered_data`;

select * from work.`filtered_data`;

