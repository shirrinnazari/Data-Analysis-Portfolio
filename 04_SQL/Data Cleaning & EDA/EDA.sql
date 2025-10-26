-- =========================================
-- STEP 1: Basic Table Overview
-- =========================================

DESCRIBE layoffs_final;

SELECT COUNT(*) AS total_rows FROM layoffs_final;

-- Check for NULL values in each column
SELECT
    SUM(company IS NULL) AS null_company,
    SUM(location IS NULL) AS null_location,
    SUM(industry IS NULL) AS null_industry,
    SUM(total_laid_off IS NULL) AS null_total_laid_off,
    SUM(percentage_laid_off IS NULL) AS null_percentage_laid_off,
    SUM(date IS NULL) AS null_date,
    SUM(stage IS NULL) AS null_stage,
    SUM(country IS NULL) AS null_country,
    SUM(funds_raised_millions IS NULL) AS null_funds
FROM layoffs_final;

-- =========================================
-- STEP 2: Summary Statistics
-- =========================================

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT company) AS distinct_companies,
    COUNT(DISTINCT country) AS distinct_countries,
    COUNT(DISTINCT industry) AS distinct_industries,
    ROUND(AVG(total_laid_off), 2) AS avg_laid_off,
    MAX(total_laid_off) AS max_laid_off,
    MIN(total_laid_off) AS min_laid_off,
    ROUND(AVG(percentage_laid_off) * 100, 2) AS avg_percentage_laid_off
FROM layoffs_final;

-- =========================================
-- STEP 3: Top Companies by Total Layoffs
-- =========================================

SELECT
    company,
    SUM(total_laid_off) AS total_laid_off_sum,
    COUNT(*) AS records_count
FROM layoffs_final
GROUP BY company
ORDER BY total_laid_off_sum DESC
LIMIT 10;

-- =========================================
-- STEP 4: Top Industries by Total Layoffs
-- =========================================

SELECT
    industry,
    SUM(total_laid_off) AS total_laid_off_sum,
    ROUND(AVG(percentage_laid_off) * 100, 2) AS avg_percentage_laid_off
FROM layoffs_final
GROUP BY industry
ORDER BY total_laid_off_sum DESC
LIMIT 10;

-- =========================================
-- STEP 5: Top Countries by Total Layoffs
-- =========================================

SELECT
    country,
    SUM(total_laid_off) AS total_laid_off_sum,
    ROUND(AVG(percentage_laid_off) * 100, 2) AS avg_percentage_laid_off
FROM layoffs_final
GROUP BY country
ORDER BY total_laid_off_sum DESC
LIMIT 10;

-- =========================================
-- STEP 6: Yearly Layoff Trends
-- =========================================

SELECT
    YEAR(date) AS year,
    SUM(total_laid_off) AS total_laid_off_sum,
    COUNT(DISTINCT company) AS companies_involved
FROM layoffs_final
GROUP BY YEAR(date)
ORDER BY year;

-- =========================================
-- STEP 7: Monthly Seasonality Patterns
-- =========================================

SELECT
    DATE_FORMAT(date, '%Y-%m') AS month,
    SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_final
GROUP BY month
ORDER BY month;

-- =========================================
-- STEP 8: Correlation Between Funding and Layoffs
-- =========================================

SELECT
    ROUND(AVG(funds_raised_millions), 2) AS avg_funds,
    ROUND(AVG(total_laid_off), 2) AS avg_laid_off
FROM layoffs_final
WHERE funds_raised_millions IS NOT NULL AND total_laid_off IS NOT NULL;

-- NOTE: MySQL does not have a built-in CORR() function in older versions.
-- Correlation can be calculated in Python or another analytical tool if needed.

-- =========================================
-- STEP 9: Analysis by Company Stage
-- =========================================

SELECT
    stage,
    COUNT(*) AS total_records,
    ROUND(SUM(total_laid_off), 0) AS total_laid_off_sum,
    ROUND(AVG(percentage_laid_off) * 100, 2) AS avg_percentage_laid_off
FROM layoffs_final
GROUP BY stage
ORDER BY total_laid_off_sum DESC;

-- =========================================
-- STEP 10: Top Layoff Events
-- =========================================

SELECT
    company,
    country,
    industry,
    date,
    total_laid_off,
    ROUND(percentage_laid_off * 100, 2) AS percentage_laid_off
FROM layoffs_final
ORDER BY total_laid_off DESC
LIMIT 15;

-- =========================================
-- STEP 11: Years with the Most Companies Involved
-- =========================================

SELECT
    YEAR(date) AS year,
    COUNT(DISTINCT company) AS num_companies_laid_off,
    SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_final
GROUP BY YEAR(date)
ORDER BY total_laid_off_sum DESC;

-- =========================================
-- STEP 12: Regional Analysis (Optional)
-- =========================================

SELECT
    CASE
        WHEN country IN ('United States', 'Canada', 'Mexico') THEN 'North America'
        WHEN country IN ('United Kingdom', 'Germany', 'France', 'Italy', 'Spain') THEN 'Europe'
        WHEN country IN ('India', 'China', 'Japan', 'Singapore') THEN 'Asia'
        ELSE 'Other'
    END AS region,
    SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_final
GROUP BY region
ORDER BY total_laid_off_sum DESC;

-- =========================================
-- STEP 13: Companies with 100% Layoffs
-- =========================================

SELECT
    company,
    industry,
    country,
    date,
    total_laid_off
FROM layoffs_final
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

-- =========================================
-- STEP 14: Companies with Multiple Layoff Events
-- =========================================

SELECT
    company,
    COUNT(*) AS num_events,
    SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_final
GROUP BY company
HAVING num_events > 1
ORDER BY total_laid_off_sum DESC;

-- =========================================
-- STEP 15: Prepare Views for Visualization
-- =========================================

CREATE VIEW layoffs_by_year AS
SELECT YEAR(date) AS year, SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_final
GROUP BY YEAR(date);

CREATE VIEW layoffs_by_industry AS
SELECT industry, SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_final
GROUP BY industry;

CREATE VIEW layoffs_by_country AS
SELECT country, SUM(total_laid_off) AS total_laid_off_sum
FROM layoffs_final
GROUP BY country;
