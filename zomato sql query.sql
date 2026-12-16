CREATE DATABASE IF NOT EXISTS zomato_project;
USE zomato_project;

-- Check available tables
SHOW TABLES;

-- Check table structure
SHOW COLUMNS FROM zomato;

-- Check total records
SELECT COUNT(*) AS total_records
FROM zomato;

-- Preview dataset
SELECT *
FROM zomato
LIMIT 5;


-- Q1. Find the total number of restaurants.
SELECT COUNT(*) AS total_restaurants
FROM zomato;


-- Q2. Find the total number of unique cities.
SELECT COUNT(DISTINCT City) AS total_cities
FROM zomato;


-- Q3. Find the total number of unique countries.
SELECT COUNT(DISTINCT CountryCode) AS total_countries
FROM zomato;


-- Q4. Find the number of restaurants in each city.
SELECT
    City,
    COUNT(*) AS total_restaurants
FROM zomato
GROUP BY City
ORDER BY total_restaurants DESC;


-- Q5. Find the top 5 cities with the highest number of restaurants.
SELECT
    City,
    COUNT(*) AS total_restaurants
FROM zomato
GROUP BY City
ORDER BY total_restaurants DESC
LIMIT 5;


-- Q6. Find restaurants with an average rating greater than 4.
SELECT
    RestaurantName,
    Rating
FROM zomato
WHERE Rating > 4;


-- Q7. Find the number of restaurants offering online delivery.
SELECT
    COUNT(*) AS online_delivery_restaurants
FROM zomato
WHERE Has_Online_delivery = 'Yes';


-- Q8. Find the number of restaurants offering table booking.
SELECT
    COUNT(*) AS table_booking_restaurants
FROM zomato
WHERE Has_Table_booking = 'Yes';


-- Q9. Find the average cost for two people.
SELECT
    AVG(Average_Cost_for_two) AS avg_cost
FROM zomato;


-- Q10. Find the restaurant with the highest number of votes.
SELECT
    RestaurantName,
    Votes
FROM zomato
ORDER BY Votes DESC
LIMIT 1;


-- Q11. Find the top 10 highest-rated restaurants.
SELECT
    RestaurantName,
    Rating,
    Votes
FROM zomato
ORDER BY Rating DESC, Votes DESC
LIMIT 10;


-- Q12. Find restaurants offering both table booking and online delivery.
SELECT
    COUNT(*) AS both_services
FROM zomato
WHERE Has_Table_booking = 'Yes'
AND Has_Online_delivery = 'Yes';


-- Q13. Find the average rating of restaurants in each city.
SELECT
    City,
    AVG(Rating) AS avg_rating
FROM zomato
GROUP BY City
ORDER BY avg_rating DESC;


-- Q14. Find the total votes received by restaurants in each city.
SELECT
    City,
    SUM(Votes) AS total_votes
FROM zomato
GROUP BY City
ORDER BY total_votes DESC
LIMIT 10;


-- Q15. Find the top 10 most common cuisine combinations.
SELECT
    Cuisines,
    COUNT(*) AS total_restaurants
FROM zomato
WHERE Cuisines IS NOT NULL
GROUP BY Cuisines
ORDER BY total_restaurants DESC
LIMIT 10;

-- Q16. Find cities having more than 100 restaurants.
SELECT
    City,
    COUNT(*) AS total_restaurants
FROM zomato
GROUP BY City
HAVING COUNT(*) > 100
ORDER BY total_restaurants DESC;

-- Q17. Find the number of restaurants in each price category
SELECT
    CASE
        WHEN Price_range = 1 THEN 'Budget'
        WHEN Price_range = 2 THEN 'Standard'
        WHEN Price_range = 3 THEN 'Premium'
        WHEN Price_range = 4 THEN 'Luxury'
        ELSE 'Unknown'
    END AS price_category,
    COUNT(*) AS total_restaurants
FROM zomato
GROUP BY price_category
ORDER BY total_restaurants DESC;

-- Q18. Find the percentage of restaurants offering online delivery.
SELECT
    COUNT(CASE
        WHEN Has_Online_delivery = 'Yes' THEN 1
    END) * 100.0 / COUNT(*) AS online_delivery_percentage
FROM zomato;

-- Q19. Find the restaurants whose rating is above the overall average rating.
SELECT
    RestaurantName,
    Rating
FROM zomato
WHERE Rating > (
    SELECT AVG(Rating)
    FROM zomato
)
ORDER BY Rating DESC;

-- Q20. Find the top 3 highest-rated restaurants in each city.
WITH ranked_restaurants AS (
    SELECT
        City,
        RestaurantName,
        Rating,
        DENSE_RANK() OVER (
            PARTITION BY City
            ORDER BY Rating DESC
        ) AS ranking
    FROM zomato
)
SELECT
    City,
    RestaurantName,
    Rating,
    ranking
FROM ranked_restaurants
WHERE ranking <= 3
ORDER BY City, ranking;

-- Q21. Find the total restaurants and average rating for each city using a CTE.
WITH city_summary AS (
    SELECT
        City,
        COUNT(*) AS total_restaurants,
        AVG(Rating) AS avg_rating
    FROM zomato
    GROUP BY City
)
SELECT
    City,
    total_restaurants,
    ROUND(avg_rating, 2) AS avg_rating
FROM city_summary
ORDER BY total_restaurants DESC
LIMIT 10;

-- Q22. Find restaurants with missing ratings.
SELECT
    COUNT(*) AS total_records,
    COUNT(Rating) AS non_null_ratings
FROM zomato;

-- Q23. Find the top 5 cities with the highest average restaurant rating, considering cities with at least 10 restaurants.
SELECT
    City,
    COUNT(*) AS total_restaurants,
    ROUND(AVG(Rating), 2) AS avg_rating
FROM zomato
GROUP BY City
HAVING COUNT(*) >= 10
ORDER BY avg_rating DESC
LIMIT 5;

-- Q24. Find the percentage of restaurants in each price category
SELECT
    Price_range,
    COUNT(*) AS total_restaurants,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM zomato),
        2
    ) AS percentage
FROM zomato
GROUP BY Price_range
ORDER BY Price_range;


-- Q25. Find the top 10 restaurants with the highest votes in each city.
WITH ranked_restaurants AS (
    SELECT
        City,
        RestaurantName,
        Votes,
        ROW_NUMBER() OVER (
            PARTITION BY City
            ORDER BY Votes DESC
        ) AS row_num
    FROM zomato
)
SELECT
    City,
    RestaurantName,
    Votes,
    row_num
FROM ranked_restaurants
WHERE row_num <= 10
ORDER BY City, row_num;
-- joins
SHOW TABLES;
CREATE TABLE country (
    CountryCode INT PRIMARY KEY,
    CountryName VARCHAR(100)
);
SHOW COLUMNS FROM country;
SELECT * FROM country;
SELECT DISTINCT CountryCode
FROM zomato
ORDER BY CountryCode;
INSERT INTO country (CountryCode, CountryName)
VALUES
(1, 'India'),
(14, 'Australia'),
(30, 'Brazil'),
(37, 'Canada'),
(94, 'Indonesia'),
(148, 'New Zealand'),
(162, 'Philippines'),
(166, 'Qatar'),
(184, 'Singapore'),
(189, 'South Africa'),
(191, 'Sri Lanka'),
(208, 'Turkey'),
(214, 'UAE'),
(215, 'United Kingdom'),
(216, 'United States');
SELECT * FROM country
ORDER BY CountryCode;

-- Q26. Find the total number of restaurants in each country.
SELECT
    c.CountryName,
    COUNT(z.RestaurantID) AS total_restaurants
FROM zomato z
INNER JOIN country c
    ON z.CountryCode = c.CountryCode
GROUP BY c.CountryName
ORDER BY total_restaurants DESC;

-- Q27. Find all countries and their restaurant counts, including countries with no restaurants
SELECT
    c.CountryName,
    COUNT(z.RestaurantID) AS total_restaurants
FROM country c
LEFT JOIN zomato z
    ON c.CountryCode = z.CountryCode
GROUP BY c.CountryName
ORDER BY total_restaurants DESC;

-- Q28. Find countries that have no restaurants.
SELECT
    c.CountryName
FROM country c
LEFT JOIN zomato z
    ON c.CountryCode = z.CountryCode
WHERE z.CountryCode IS NULL;