-- =========================================
-- STEP 1: CREATE RAW TABLE
-- =========================================

-- import table from wizard

-- =========================================
-- STEP 2: CREATE WORKING COPY
-- =========================================

CREATE TABLE layoffs_clean AS
SELECT *
FROM layoffs;

-- =========================================
-- STEP 3: REMOVE DUPLICATES
-- =========================================

CREATE TEMPORARY TABLE temp_duplicates AS
SELECT company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions,
       ROW_NUMBER() OVER (
           PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions
           ORDER BY company
       ) AS row_num
FROM layoffs_clean;

DELETE lc
FROM layoffs_clean lc
JOIN temp_duplicates td
  ON lc.company = td.company
 AND lc.location = td.location
 AND lc.industry = td.industry
 AND COALESCE(lc.total_laid_off, -1) = COALESCE(td.total_laid_off, -1)
 AND COALESCE(lc.percentage_laid_off, '') = COALESCE(td.percentage_laid_off, '')
 AND lc.date = td.date
 AND lc.stage = td.stage
 AND lc.country = td.country
 AND COALESCE(lc.funds_raised_millions, -1) = COALESCE(td.funds_raised_millions, -1)
WHERE td.row_num > 1;

DROP TEMPORARY TABLE temp_duplicates;

-- =========================================
-- STEP 4: TRIM WHITESPACES
-- =========================================

UPDATE layoffs_clean
SET
    company = TRIM(company),
    location = TRIM(location),
    industry = TRIM(industry),
    stage = TRIM(stage),
    country = TRIM(country);

-- =========================================
-- STEP 5: STANDARDIZE TEXT VALUES
-- =========================================

UPDATE layoffs_clean
SET industry = 'Crypto'
WHERE LOWER(industry) LIKE '%crypto%';

UPDATE layoffs_clean
SET country = 'United States'
WHERE LOWER(country) IN ('us', 'usa', 'united states of america');

UPDATE layoffs_clean
SET country = 'United Kingdom'
WHERE LOWER(country) IN ('uk', 'england', 'great britain');

UPDATE layoffs_clean
SET industry = 'Technology'
WHERE LOWER(industry) IN ('tech', 'it', 'software', 'saas');

-- =========================================
-- STEP 6: CLEAN DATE FORMAT
-- =========================================

ALTER TABLE layoffs_clean
ADD COLUMN date_parsed DATE;

UPDATE layoffs_clean
SET date_parsed = STR_TO_DATE(date, '%m/%d/%Y');

ALTER TABLE layoffs_clean
DROP COLUMN date;

ALTER TABLE layoffs_clean
CHANGE COLUMN date_parsed date DATE;

-- =========================================
-- STEP 7: HANDLE NULLS & EMPTY STRINGS
-- =========================================

UPDATE layoffs_clean
SET
    industry = NULLIF(TRIM(industry), ''),
    stage = NULLIF(TRIM(stage), ''),
    country = NULLIF(TRIM(country), ''),
    percentage_laid_off = NULLIF(TRIM(percentage_laid_off), '');

-- =========================================
-- STEP 8: REMOVE INVALID ROWS
-- =========================================

DELETE FROM layoffs_clean
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

DELETE FROM layoffs_clean
WHERE total_laid_off < 0;

-- =========================================
-- STEP 9: HANDLE PERCENTAGE FORMAT
-- =========================================

-- Remove '%' sign and convert to decimal (e.g., '25%' → 0.25)
ALTER TABLE layoffs_clean
ADD COLUMN percentage_dec DECIMAL(5,2);

UPDATE layoffs_clean
SET percentage_dec = CAST(REPLACE(percentage_laid_off, '%', '') AS DECIMAL(5,2)) / 100;

ALTER TABLE layoffs_clean
DROP COLUMN percentage_laid_off;

ALTER TABLE layoffs_clean
CHANGE COLUMN percentage_dec percentage_laid_off DECIMAL(5,2);

-- =========================================
-- STEP 10: FINAL REVIEW OF NULLS OR OUTLIERS
-- =========================================

SELECT *
FROM layoffs_clean
WHERE company IS NULL OR country IS NULL OR date IS NULL
LIMIT 20;

-- =========================================
-- STEP 11: CREATE FINAL CLEAN TABLE
-- =========================================

CREATE TABLE layoffs_final AS
SELECT
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    date,
    stage,
    country,
    funds_raised_millions
FROM layoffs_clean;
