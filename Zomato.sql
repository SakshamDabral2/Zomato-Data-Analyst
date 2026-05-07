-- City Performance Analysis
SELECT City, COUNT(*) AS total_restaurants,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM zomato), 2) AS percentage
FROM zomato
GROUP BY City
ORDER BY total_restaurants DESC
LIMIT 5;

-- Cuisine Demand Analysis
-- Top cuisines overall
SELECT Cuisines, COUNT(*) AS total
FROM zomato
GROUP BY Cuisines
ORDER BY total DESC
LIMIT 10;

-- Top cuisine per city
SELECT *
FROM (
    SELECT City, Cuisines, COUNT(*) AS total,
           RANK() OVER (PARTITION BY City ORDER BY COUNT(*) DESC) AS rnk
    FROM zomato
    GROUP BY City, Cuisines
) t
WHERE rnk = 1;

-- Pricing vs Rating
SELECT 
    CASE 
        WHEN Average_Cost_for_two < 500 THEN 'Low'
        WHEN Average_Cost_for_two BETWEEN 500 AND 1000 THEN 'Mid'
        ELSE 'High'
    END AS cost_category,
    AVG(Rating) AS avg_rating
FROM zomato
GROUP BY cost_category;

-- High-Quality Restaurants
SELECT 
    ROUND(SUM(CASE WHEN Rating > 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS high_rating_percent
FROM zomato;

-- City-wise high ratings
SELECT City, COUNT(*) AS high_rated
FROM zomato
WHERE Rating > 4
GROUP BY City
ORDER BY high_rated DESC;

-- Online Delivery Analysis % delivery
SELECT 
    ROUND(SUM(CASE WHEN Has_Online_delivery = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS delivery_percent
FROM zomato;

-- Delivery vs Rating
SELECT Has_Online_delivery, AVG(Rating) AS avg_rating
FROM zomato
GROUP BY Has_Online_delivery;

-- Location Hotspot
SELECT Locality, COUNT(*) AS total
FROM zomato
GROUP BY Locality
ORDER BY total DESC
LIMIT 10;

-- Table Booking Impact
SELECT Has_Table_booking, AVG(Rating) AS avg_rating
FROM zomato
GROUP BY Has_Table_booking;

-- Low Perfoming Restaurant
SELECT *
FROM zomato
WHERE Rating < 2.5;

-- Expensive But low rating
SELECT *
FROM zomato
WHERE Rating < 3 AND Average_Cost_for_two > 1000;

-- Country-Level Analysis
SELECT CountryCode, COUNT(*) AS total
FROM zomato
GROUP BY CountryCode
ORDER BY total DESC;

-- Delivery by country
SELECT CountryCode,
       ROUND(SUM(CASE WHEN Has_Online_delivery = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS delivery_percent
FROM zomato
GROUP BY CountryCode;

-- Market Opportunity
SELECT City, COUNT(*) AS total_restaurants, AVG(Rating) AS avg_rating
FROM zomato
GROUP BY City
HAVING COUNT(*) < 50 AND AVG(Rating) > 4
ORDER BY avg_rating DESC;

-- Customer Preference Pattern
SELECT 
    CASE 
        WHEN Average_Cost_for_two < 500 THEN 'Budget'
        WHEN Average_Cost_for_two BETWEEN 500 AND 1000 THEN 'Mid'
        ELSE 'Premium'
    END AS segment,
    AVG(Rating) AS avg_rating,
    COUNT(*) AS total
FROM zomato
GROUP BY segment;

-- Votes vs Rating
SELECT Votes, Rating
FROM zomato
ORDER BY Votes DESC;

-- Restaurant Segmentation
SELECT 
    CASE 
        WHEN Average_Cost_for_two < 500 THEN 'Budget'
        WHEN Average_Cost_for_two BETWEEN 500 AND 1000 THEN 'Mid'
        ELSE 'Premium'
    END AS segment,
    AVG(Rating) AS avg_rating,
    COUNT(*) AS total
FROM zomato
GROUP BY segment;

-- Top Restaurant per City
SELECT *
FROM (
    SELECT RestaurantName, City, Rating,
           RANK() OVER (PARTITION BY City ORDER BY Rating DESC) AS rnk
    FROM zomato
) t
WHERE rnk = 1;

-- Duplicate Restaurants
SELECT RestaurantName, COUNT(*) AS total
FROM zomato
GROUP BY RestaurantName
HAVING COUNT(*) > 1;

-- Rolling Average (Window Function)
SELECT RestaurantName, Rating,
       AVG(Rating) OVER (ORDER BY RestaurantID ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg
FROM zomato;
