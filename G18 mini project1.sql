/* 
Group 18 Mini Project1
Business Concept: Opening a Boba Tea Shop in Tucson

Overview:
This project focuses on opening a modern boba and bubble tea café in Tucson, Arizona, 
a mid-sized but steadily expanding beverage market that represents 4.66% of all U.S. beverage shops. 
Tucson’s active student population and growing interest in Taiwanese drinks make it a promising location.

Restaurant Type: Modern Taiwanese boba and bubble tea café
Price Point: $7–$12
Target Customer: College students and young professionals
*/

/*
Note:
The data cleaning and preprocessing scripts used for this analysis are included at the end of this file for reference.
*/

-- Query 1
/* This query identifies how beverage shops are distributed across different U.S. cities and what their average customer ratings are, 
helping us determine which city’s market is most receptive to Taiwanese boba tea. */
WITH drink_shops AS (
    SELECT 
        city,
        business_id,
        stars
    FROM Business
    WHERE 
        is_open = 1  
        AND (LOWER(categories) LIKE '%tea%'
            OR LOWER(categories) LIKE '%bubble%'
            OR LOWER(categories) LIKE '%boba%'
            OR LOWER(categories) LIKE '%coffee%'
            OR LOWER(categories) LIKE '%drink%'
            OR LOWER(categories) LIKE '%beverage%'
        )
), 
drink_count_total AS (
    SELECT COUNT(business_id) AS total_drink_shops
    FROM drink_shops
)
SELECT 
    d.city,
    COUNT(d.business_id) AS drink_shop_count,
    ROUND(AVG(d.stars), 2) AS avg_stars,
    ROUND(
        CAST(COUNT(d.business_id) AS FLOAT) /
        (SELECT total_drink_shops FROM drink_count_total) * 100, 
        2
    ) AS drink_ratio_percent
FROM drink_shops d
GROUP BY d.city
ORDER BY drink_ratio_percent DESC;
/* Philadelphia holds nearly 12% of all beverage shops, showing a highly concentrated yet moderately rated market (3.57). 
In contrast, mid-sized cities like Tucson present a more balanced opportunity. 
With a smaller share of shops (4.66%) but strong local demand driven by its large university population, 
Tucson combines manageable competition with a promising customer base. 
This suggests that opening a boba shop in Tucson could benefit from both market potential and a youthful, trend-responsive audience. */

/* 
Starting from Query 2, all data are filtered to include only businesses located in Tucson (Business.city = 'Tucson'). 
*/

-- Query 2
/* This query examines the market share of boba shops compared to all beverage shops in Tucson over multiple years, allowing us to observe competition levels, 
identify long-term trends, and assess whether boba’s presence in the market has been growing over time. */
WITH drink_reviews AS (
   SELECT
       b.business_id,
       YEAR(CAST(r.date AS date)) AS review_year,
       b.categories
   FROM Business AS b
   JOIN Review AS r
       ON b.business_id = r.business_id
   WHERE
       b.is_open = 1
       AND LOWER(b.city) = 'tucson'  
       AND (
           LOWER(b.categories) LIKE '%drink%' OR
           LOWER(b.categories) LIKE '%tea%' OR
           LOWER(b.categories) LIKE '%coffee%' OR
           LOWER(b.categories) LIKE '%beverage%'
       )
),
boba_reviews AS (
   SELECT
       dr.business_id,
       dr.review_year
   FROM drink_reviews AS dr
   WHERE
       LOWER(dr.categories) LIKE '%boba%'
       OR LOWER(dr.categories) LIKE '%bubble%'
)
SELECT
   dr.review_year,
   COUNT(DISTINCT dr.business_id) AS total_drink_shops,
   COUNT(DISTINCT br.business_id) AS boba_shops,
   ROUND(
       CAST(COUNT(DISTINCT br.business_id) AS FLOAT) /
       NULLIF(COUNT(DISTINCT dr.business_id), 0) * 100,
       2
   ) AS boba_ratio_percent
FROM drink_reviews AS dr
LEFT JOIN boba_reviews AS br
   ON dr.business_id = br.business_id
   AND dr.review_year = br.review_year
GROUP BY dr.review_year
ORDER BY dr.review_year ASC;
/* The review_year is defined as the year a business received at least one customer review, 
representing the period when the shop was active and engaging with customers. */
/* The number of boba shops in Tucson has steadily increased since 2007, 
with their market share rising from about 1–2% in the early 2010s to over 6% by 2021 and 8.6% in 2022. 
This trend indicates growing local demand and expanding opportunities for boba-related businesses. */

-- Query 3
/* This query compares all beverage shops with Taiwanese-style ones in Tucson to estimate market share, 
aiming to understand the relative presence and customer reception of Taiwanese-style drinks within the broader beverage market. */
WITH Beverage_All AS (
    SELECT business_id, name, stars, review_count, postal_code, categories
    FROM Business
    WHERE city = 'Tucson'
      AND is_open = 1
      AND (
            categories LIKE '%Tea%' OR
            categories LIKE '%Coffee%' OR
            categories LIKE '%Café%' OR
            categories LIKE '%Juice%' OR
            categories LIKE '%Smoothie%' OR
            categories LIKE '%Bubble%' OR
   categories LIKE '%Boba%' OR
   categories LIKE '%Drink%' OR
   categories LIKE '%Beverage%'
      )
),
Taiwan_Segment AS (
    SELECT business_id, name, stars, review_count, postal_code
    FROM Beverage_All
    WHERE 
        name LIKE '%Boba%' OR
        name LIKE '%Taiwan%' OR
        categories LIKE '%Bubble Tea%' OR
        categories LIKE '%Taiwan%'
)

SELECT 
    'All Beverage Shops' AS segment,
    COUNT(*) AS shop_count,
    ROUND(AVG(stars), 2) AS avg_rating,
    SUM(review_count) AS total_reviews,
    NULL AS taiwan_market_share
FROM Beverage_All

UNION ALL

SELECT
    'Taiwan Beverage Segment' AS segment,
    COUNT(*) AS shop_count,
    ROUND(AVG(stars), 2) AS avg_rating,
    SUM(review_count) AS total_reviews,
    CAST(COUNT(*) AS FLOAT) / (SELECT COUNT(*) FROM Beverage_All) AS taiwan_market_share
FROM Taiwan_Segment;
/* Taiwanese beverage shops account for about 4.7% of all beverage shops in Tucson, 
but their average rating is significantly higher (3.97 vs. 3.53). 
This suggests strong customer appreciation and growth potential for Taiwanese-style drinks. */

-- Query 4
/* This query compares the average star ratings of all beverage shops in Tucson with those identified as Taiwanese/boba specialty shops 
to evaluate whether Taiwanese beverage shops are perceived more favorably by customers, 
aiming to assess their competitive positioning and brand perception within the local market. */
WITH Beverage_All AS (
    SELECT business_id, name, stars, review_count, postal_code, categories
    FROM Business
    WHERE city = 'Tucson'
      AND is_open = 1
      AND (
            categories LIKE '%Tea%' OR
            categories LIKE '%Coffee%' OR
            categories LIKE '%Café%' OR
            categories LIKE '%Juice%' OR
            categories LIKE '%Smoothie%' OR
            categories LIKE '%Bubble%' OR
   categories LIKE '%Boba%' OR
   categories LIKE '%Drink%' OR
   categories LIKE '%Beverage%'
      )
)

SELECT TOP 20
    postal_code,
    COUNT(*) AS beverage_shop_count,
    ROUND(AVG(stars), 2) AS avg_rating
FROM Beverage_All
GROUP BY postal_code
ORDER BY beverage_shop_count DESC;
/* The highest concentration of beverage shops is in postal codes 85719 and 85705, 
which are near the University of Arizona. This indicates that student-heavy areas are the core beverage consumption zones, 
making them ideal for new store openings. */

-- Query 5
/* This query analyzes what time of day customers most frequently visit, 
aiming to identify peak business hours and provide insights for optimizing store operating schedules and staffing plans. */
WITH ExpandedCheckin AS (
    SELECT 
        c.business_id,
        TRY_CAST(LTRIM(value) AS DATETIME) AS checkin_time
    FROM Checkin c
    CROSS APPLY STRING_SPLIT(c.date, ',')
    WHERE c.business_id IN (
        SELECT business_id
        FROM Business
        WHERE city = 'Tucson'
          AND is_open = 1
          AND (
                categories LIKE '%Tea%' OR
            categories LIKE '%Coffee%' OR
            categories LIKE '%Café%' OR
            categories LIKE '%Juice%' OR
            categories LIKE '%Smoothie%' OR
            categories LIKE '%Bubble%' OR
   categories LIKE '%Boba%' OR
   categories LIKE '%Drink%' OR
   categories LIKE '%Beverage%'
          )
    )
),
TimeBuckets AS (
    SELECT 
        business_id,
        checkin_time,
        CASE 
            WHEN DATEPART(HOUR, checkin_time) BETWEEN 0 AND 5 THEN 'Overnight (0-5)'
            WHEN DATEPART(HOUR, checkin_time) BETWEEN 6 AND 10 THEN 'Morning (6-10)'
            WHEN DATEPART(HOUR, checkin_time) BETWEEN 11 AND 13 THEN 'Midday (11-13)'
            WHEN DATEPART(HOUR, checkin_time) BETWEEN 14 AND 17 THEN 'Afternoon (14-17)'
            WHEN DATEPART(HOUR, checkin_time) BETWEEN 18 AND 23 THEN 'Evening (18-23)'
        END AS time_period
    FROM ExpandedCheckin
    WHERE checkin_time IS NOT NULL
)

SELECT 
    time_period,
    COUNT(*) AS checkin_count
FROM TimeBuckets
GROUP BY time_period
ORDER BY checkin_count DESC;
/* Most check-ins occur in the evening (18–23), followed by late night (0–5). 
This means beverage demand peaks at night, suggesting extended hours and strong nighttime marketing. */

-- Query 6
/* This query analyzes check-in timestamps to determine which day of the week beverage shops experience the highest customer traffic.*/
WITH ExpandedCheckin AS (
    SELECT 
        c.business_id,
        TRY_CAST(LTRIM(value) AS DATETIME) AS checkin_time
    FROM Checkin c
    CROSS APPLY STRING_SPLIT(c.date, ',')
    WHERE c.business_id IN (
        SELECT business_id
        FROM Business
        WHERE city = 'Tucson'
          AND is_open = 1
          AND (
                categories LIKE '%Tea%' OR
                categories LIKE '%Coffee%' OR
                categories LIKE '%Café%' OR
                categories LIKE '%Juice%' OR
                categories LIKE '%Smoothie%' OR
                categories LIKE '%Bubble%' OR
                categories LIKE '%Boba%' OR
                categories LIKE '%Drink%' OR
                categories LIKE '%Beverage%'
          )
    )
)

SELECT 
    DATENAME(WEEKDAY, checkin_time) AS day_of_week,
    COUNT(*) AS checkin_count
FROM ExpandedCheckin
WHERE checkin_time IS NOT NULL
GROUP BY DATENAME(WEEKDAY, checkin_time)
ORDER BY checkin_count DESC;
/* Customer visits peak on weekends, particularly on Saturday and Sunday, 
suggesting that these days are the most critical for staffing and promotional efforts, 
and additional employees should be scheduled during this period to meet higher demand. */

-- Query 7
/* This query analyzes beverage shops in Tucson with above-average ratings (including Bubble Tea, Coffee, Boba, etc.) 
to identify commonalities in their key operational attributes, such as price, WiFi availability, and suitability for groups. */
SELECT
   attributes_RestaurantsPriceRange2 AS price_range,
   attributes_WiFi AS wifi,
   attributes_RestaurantsGoodForGroups AS good_for_groups,
   attributes_RestaurantsTakeOut AS takeout,
   COUNT(business_id) AS num_shops,
   AVG(stars) AS avg_rating
FROM
   business
WHERE
   city = 'Tucson'
   AND (categories LIKE '%Bubble Tea%' OR categories LIKE '%Coffee&Tea%'OR categories LIKE '%boba%'OR categories LIKE '%drink%')
  
  
   AND stars >= (SELECT AVG(stars)
                 FROM business
                 WHERE city = 'Tucson' AND categories LIKE '%Restaurants%')
GROUP BY
   attributes_RestaurantsPriceRange2,
   attributes_WiFi,
   attributes_RestaurantsGoodForGroups,
   attributes_RestaurantsTakeOut
ORDER BY
   num_shops DESC;
/* Here is the definition of the key attribute fields used in this analysis:
1. attributes_RestaurantsPriceRange2: Indicates the restaurant’s price level from 1 (lowest) to 4 (highest), matching Yelp’s dollar-sign scale. 
    “Null” means price data are unavailable.
2. attributes_WiFi: Specifies WiFi availability. 
    Values include ‘free’ (Free WiFi), ‘no’ (No WiFi), and ‘paid’ (WiFi available with charge). 
    “Null” means the information was not provided. (The prefix u' is just a data format artifact and can be ignored.) */
/* Based on the results, the most successful attribute combination (with the highest num_shops) is a mid-level price (Price Range = 2), 
free WiFi (u'free'), and Good for Groups (Null). This strongly suggests that for our target audience (university students), key amenities are as important as the drink itself. 
The data overwhelmingly shows that free WiFi and takeout availability are critical, non-negotiable factors for success. */

--Query 8
/* This query analyzes dbo.Tip keywords to identify what advice the community finds most valuable. 
To do this, we measure a tip's value using its compliment_count, as tips are not rated with stars.*/
WITH TargetShops AS (
   SELECT business_id
   FROM business
   WHERE
       city = 'Tucson'
       AND (
           categories LIKE '%Taiwanese%'
           OR categories LIKE '%Bubble Tea%'
           OR categories LIKE '%Coffee & Tea%'
           OR categories LIKE '%boba%'
       )
)
, TargetTips AS (
   SELECT
       compliment_count,
       text 
   FROM
       dbo.Tip t
   JOIN
       TargetShops s ON t.business_id = s.business_id
)
SELECT
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count > 0) AS total_high_quality_tips,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count = 0) AS total_low_quality_tips,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count > 0 AND text LIKE '%good%') AS word_hq_good,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count > 0 AND text LIKE '%worth%') AS word_hq_worth,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count > 0 AND text LIKE '%boba%') AS word_hq_boba,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count > 0 AND text LIKE '%friendly%') AS word_hq_friendly,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count > 0 AND text LIKE '%fast%') AS word_hq_fast,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count = 0 AND text LIKE '%bad%') AS word_lq_bad,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count = 0 AND text LIKE '%rude%') AS word_lq_rude,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count = 0 AND text LIKE '%slow%') AS word_lq_slow,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count = 0 AND text LIKE '%dirty%') AS word_lq_dirty,
   (SELECT COUNT(*) FROM TargetTips WHERE compliment_count = 0 AND text LIKE '%too sweet%') AS word_lq_too_sweet;
/* We define our metrics as:
1. High-Quality Tips: Those with one or more compliments (compliment_count > 0), indicating other users found them genuinely helpful.
2. Low-Quality Tips: Those with zero compliments (compliment_count = 0), representing comments the community did not endorse. */
/* Most unendorsed tips are complaints about slow service or inconsistency, while the few endorsed tips highlight good flavor and fast, friendly service. 
This suggests that the opportunity in Tucson is not just to open another boba shop, but to open one that provides consistent quality and efficient, positive customer service. */

-- Query 9
/* This query analyzes the yearly trend of reviews for Taiwanese beverage shops in Tucson, 
helping assess whether public interest and engagement have grown over time. */
CREATE OR ALTER VIEW dbo.v_Beverage_All AS
SELECT business_id, name, stars, review_count, postal_code
FROM dbo.Business
WHERE city = 'Tucson'
  AND (
    categories COLLATE Latin1_General_CI_AI LIKE '%Tea%' OR
    categories COLLATE Latin1_General_CI_AI LIKE '%Coffee%' OR
    categories COLLATE Latin1_General_CI_AI LIKE '%Cafe%' OR
    categories COLLATE Latin1_General_CI_AI LIKE '%Juice%' OR
    categories COLLATE Latin1_General_CI_AI LIKE '%Smoothies%' OR
    categories COLLATE Latin1_General_CI_AI LIKE '%Bubble%'
  );
GO
CREATE OR ALTER VIEW dbo.v_Taiwan_Segment AS
SELECT business_id, name, stars, review_count, postal_code
FROM dbo.Business
WHERE city = 'Tucson'
  AND (
    categories COLLATE Latin1_General_CI_AI LIKE '%Taiwan%' OR
    categories COLLATE Latin1_General_CI_AI LIKE '%Bubble%' OR
    categories COLLATE Latin1_General_CI_AI LIKE '%Boba%' OR
    categories COLLATE Latin1_General_CI_AI LIKE '%Milk Tea%'
  );
GO
SELECT 
    YEAR(TRY_CONVERT(date, r.[date])) AS review_year,
    COUNT(*) AS review_count
FROM dbo.Review AS r
JOIN dbo.v_Taiwan_Segment AS t
  ON r.business_id = t.business_id
WHERE TRY_CONVERT(date, r.[date]) IS NOT NULL
GROUP BY YEAR(TRY_CONVERT(date, r.[date]))
ORDER BY review_year;
/*From the results, the number of reviews shows a steady increase from 2007 to 2021, peaking in 2021 with 580 reviews, 
which is a clear sign of rising popularity and awareness of Taiwanese drinks. 
However, the sudden drop in 2022 occurs because the latest data only extends to January 19, 2022. 
Overall, the trend suggests a strong upward trajectory in market attention toward Taiwanese-style beverages.*/

-- Query 10
/* This query calculates the total, open, and closed beverage shops across Tucson postal codes to compare their survival and closure rates, 
aiming to identify which areas maintain stronger business sustainability and which face higher closure risks. */
SELECT
  b.postal_code,
  COUNT(*)                                           AS total_shops,
  SUM(CASE WHEN b.is_open = 1 THEN 1 ELSE 0 END)     AS open_shops,
  SUM(CASE WHEN b.is_open = 0 THEN 1 ELSE 0 END)     AS closed_shops,
  CAST(100.0 * SUM(CASE WHEN b.is_open = 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0)
       AS DECIMAL(5,2))                              AS open_rate_pct,
  CAST(100.0 * SUM(CASE WHEN b.is_open = 0 THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0)
       AS DECIMAL(5,2))                              AS closed_rate_pct
FROM dbo.Business b
JOIN dbo.v_Beverage_All v
  ON v.business_id = b.business_id
WHERE b.postal_code IS NOT NULL AND b.postal_code <> ''
GROUP BY b.postal_code
ORDER BY open_rate_pct DESC, open_shops DESC;
/* While all these postal codes show a 100% survival rate, areas with a small number of beverage shops (e.g., 85757, 85724) may represent 
blue-ocean markets with limited competition but also uncertain demand. In contrast, zones like 85745, with both high shop counts and full survival, 
indicate mature yet stable markets, suggesting more established but competitive environments. */

/* 
Our group believes that Tucson is a suitable city for opening a store. 
Based on our analysis of location factors, we recommend opening near the University of Arizona, 
where there is an established market and steady foot traffic. In terms of timing, weekends and evening hours show higher customer activity, 
making them ideal for marketing promotions and scheduling additional staff. 
Moreover, customers in this area value high-quality drinks and good service, 
so we should strengthen employee training and ensure consistent preparation through clear SOPs. 
Finally, the growing popularity of boba in Tucson indicates a positive market trend, 
suggesting that opening a boba shop here presents a promising business opportunity.
*/

--------------------------------------
-- Data Cleaning and Preprocessing Scripts
-- Cleaning the Business table.
ALTER TABLE dbo.Business
ADD CONSTRAINT PK_Business PRIMARY KEY (business_id);
GO

-- Cleaning the Checkin table.
ALTER TABLE dbo.Checkin
ALTER COLUMN business_id NVARCHAR(50) NOT NULL;
GO

SELECT COUNT(*) AS null_business_id
FROM dbo.Checkin
WHERE business_id IS NULL;
GO

ALTER TABLE dbo.Checkin
ADD CONSTRAINT FK_Checkin_Business
FOREIGN KEY (business_id)
REFERENCES dbo.Business(business_id);
GO

SELECT TOP (10) user_id, COUNT(*) AS cnt
FROM dbo.Users
GROUP BY user_id
HAVING COUNT(*) > 1
ORDER BY cnt DESC;
GO

SELECT COUNT(*) AS null_user_id
FROM dbo.Users
WHERE user_id IS NULL;
GO

SELECT 
    c.name AS column_name,
    t.name AS data_type,
    c.max_length
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.Users')
  AND c.name = 'user_id';
GO

-- Cleaning the Users table.
ALTER TABLE dbo.Users
ADD CONSTRAINT PK_Users PRIMARY KEY (user_id);
GO

SELECT 'Business' AS tbl, c.name AS column_name, t.name AS data_type, c.max_length
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.Business') AND c.name = 'business_id'
UNION ALL
SELECT 'Tip', c.name, t.name, c.max_length
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.Tip') AND c.name = 'business_id'
UNION ALL
SELECT 'Users', c.name, t.name, c.max_length
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.Users') AND c.name = 'user_id';
GO


-- Cleaning the Tip table.
ALTER TABLE dbo.Tip
ALTER COLUMN business_id NVARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.Tip
ALTER COLUMN user_id NVARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.Tip
ADD tip_id INT IDENTITY(1,1);
GO

ALTER TABLE dbo.Tip
ADD CONSTRAINT PK_Tip PRIMARY KEY (tip_id);
GO

SELECT t.business_id
FROM dbo.Tip t
LEFT JOIN dbo.Business b ON t.business_id = b.business_id
WHERE b.business_id IS NULL;
GO

SELECT t.user_id
FROM dbo.Tip t
LEFT JOIN dbo.Users u ON t.user_id = u.user_id
WHERE u.user_id IS NULL;
GO

ALTER TABLE dbo.Tip
ADD CONSTRAINT FK_Tip_Business
FOREIGN KEY (business_id)
REFERENCES dbo.Business(business_id);
GO

ALTER TABLE dbo.Tip
ADD CONSTRAINT FK_Tip_Users
FOREIGN KEY (user_id)
REFERENCES dbo.Users(user_id);
GO

-- Cleaning the Review table.
ALTER TABLE dbo.Review
ALTER COLUMN business_id NVARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.Review
ALTER COLUMN user_id NVARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.Review
ALTER COLUMN review_id NVARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.Review
ADD review_id_new NVARCHAR(50) NULL;
GO

DECLARE @BatchSize INT = 5000;

DECLARE @RowsUpdated INT = 1; 


WHILE (@RowsUpdated > 0)
BEGIN
    UPDATE TOP (@BatchSize) r
    SET 
        r.business_id_new = LEFT(r.business_id, 50), 
        r.user_id_new = LEFT(r.user_id, 50)
    FROM 
        dbo.Review r
    WHERE 
        r.business_id_new IS NULL
        AND r.user_id_new IS NULL;

    SET @RowsUpdated = @@ROWCOUNT;

    -- PRINT CAST(@RowsUpdated AS VARCHAR(10)) + ' rows updated in this batch.';
    WAITFOR DELAY '00:00:01'; 
END

SELECT COUNT(*) 
FROM dbo.Review
WHERE business_id_new IS NULL OR user_id_new IS NULL;

DECLARE @BatchSize INT = 5000;
DECLARE @RowsUpdated INT = 1;
-- DECLARE @StartTime DATETIME = GETDATE();

WHILE (@RowsUpdated > 0)
BEGIN
    UPDATE TOP (@BatchSize) r
    SET 
        r.business_id_new = LEFT(r.business_id, 50),
        r.user_id_new = LEFT(r.user_id, 50)
    FROM 
        dbo.Review r
    WHERE 
        r.business_id_new IS NULL
        AND r.user_id_new IS NULL;

    
    SET @RowsUpdated = @@ROWCOUNT;

    -- PRINT CAST(@RowsUpdated AS VARCHAR(10)) + ' rows updated in this batch.';

    WAITFOR DELAY '00:00:01'; 
END

SELECT COUNT(*) 
FROM dbo.Review
WHERE business_id_new IS NULL OR user_id_new IS NULL;

ALTER TABLE dbo.Review DROP COLUMN business_id;
ALTER TABLE dbo.Review DROP COLUMN user_id;

EXEC sp_rename 'dbo.Review.business_id_new', 'business_id', 'COLUMN';
EXEC sp_rename 'dbo.Review.user_id_new', 'user_id', 'COLUMN';

ALTER TABLE dbo.Review ALTER COLUMN business_id NVARCHAR(50) NOT NULL;
ALTER TABLE dbo.Review ALTER COLUMN user_id NVARCHAR(50) NOT NULL;

ALTER TABLE dbo.Review ADD CONSTRAINT PK_Review PRIMARY KEY CLUSTERED (review_id); 

ALTER TABLE dbo.Review
ADD CONSTRAINT FK_Review_Business FOREIGN KEY (business_id)
REFERENCES dbo.Business (business_id);

ALTER TABLE dbo.Review
ADD CONSTRAINT FK_Review_Users FOREIGN KEY (user_id)
REFERENCES dbo.Users (user_id);