
SELECT DB_NAME();

USE UDEMY_project;
GO

SELECT *
FROM IPLPlayers;



--1.  Find the total spending on players of each team
SELECT Team, SUM(Price_in_cr) 'Total Spending'
FROM IPLPlayers
GROUP BY Team
ORDER BY 'Total Spending' DESC



--2. Find the top 3 highest paid 'All-rounder' across all team
SELECT TOP 3 Player, Price_in_cr, Team 
FROM IPLPlayers
WHERE Role = 'All-rounder'
ORDER BY Price_in_cr DESC;



--3. Find the highest price player in each team. 
WITH mp_table AS (
    SELECT Team , MAX(Price_in_cr) Max_Price
    FROM IPLPlayers
    GROUP BY Team
)
SELECT i.Player, i.Team, mp.Max_Price
FROM IPLPlayers i
JOIN mp_table mp ON i.Team = mp.Team
WHERE i.Price_in_cr = mp.Max_Price



--Q4. Rank players by their price within each team and list the top 2 for each team. 
SELECT Player, Price_in_cr, Team,
ROW_NUMBER() OVER (PARTITION BY Team ORDER BY Price_in_cr DESC) AS Rank
FROM IPLPlayers;

SELECT Player, Price_in_cr, Team, Rank 
FROM (
    SELECT Player, Price_in_cr, Team,
    ROW_NUMBER() OVER (PARTITION BY Team ORDER BY Price_in_cr DESC) AS Rank
    FROM IPLPlayers) as Rank_table
WHERE Rank = 1 or Rank = 2



--5. Find the most expensive player from each team, along with the secondmost expensive player's name and price.
WITH Rank_table AS (
    SELECT Player, Price_in_cr, Team,
    ROW_NUMBER() OVER (PARTITION BY Team ORDER BY Price_in_cr DESC) AS Rank
    FROM IPLPlayers
    )

SELECT Team , 
    MAX(CASE WHEN RANK = 1 THEN Player END) as MostExpensivePlayer,
    MAX(CASE WHEN RANK = 1 THEN Price_in_cr END) as MostExpensivePrice,
    MAX(CASE WHEN RANK = 2 THEN Player END) as SecondMostExpensivePlayer,
    MAX(CASE WHEN RANK = 2 THEN Price_in_cr END) as SecondMostExpensivePrice
FROM Rank_table
GROUP BY Team;



-- Q6. Calculate the percentage contribution of each player price to their team total spending. 

SELECT Player, Team, Price_in_cr, CAST((Price_in_cr/(SUM(Price_in_cr) OVER (PARTITION BY Team)) * 100) AS DECIMAL(10,2)) AS Contribution
FROM IPLPlayers;



-- Q7. Classify Player as 'High', 'Medium', or 'Low' priced based on the following rules:  
-- High : Price > 15, Med : bt 5 and 15 , Low: Price < 5, find the number of player in each bracket in each team. 

WITH Classification_Table as (
    SELECT Player, Team, Price_in_cr, 
    CASE 
        WHEN Price_in_cr > 15 THEN 'High'
        WHEN Price_in_cr < 5 THEN 'Low'
        ELSE 'Med' END as Classification
    FROM IPLPlayers
)

SELECT Team, Classification , COUNT(*) as No_Of_Player
FROM Classification_Table
GROUP BY Team, Classification
ORDER BY Team, Classification ;



--Q8. Find the average price of Indian players and compare it with oversea players using a subquery.
SELECT *
FROM IPLPlayers;

SELECT 'Indian' as PlayerType, 
    (SELECT AVG(Price_in_cr) 
    FROM IPLPlayers
    WHERE Type like 'India%') as Average_Price
UNION ALL
SELECT 'Overseas' as PlayerType, 
(    SELECT AVG(Price_in_cr) 
    FROM IPLPlayers
    WHERE Type like 'Oversea%') as Average_Price



--Q9. Identify the players who earn more than the average price in their team.
SELECT i.Player, i.Team, i.Price_in_cr
FROM IPLPlayers i
WHERE Price_in_cr > 
    (SELECT AVG(Price_in_cr)
    FROM IPLPlayers p
    WHERE i.Team = p.Team)



--Q10. For each role, find the most expensive player and their price using a correlated subquery.
SELECT Player, Price_in_cr, Role
FROM IPLPlayers p
WHERE Price_in_cr = (
    SELECT MAX(Price_in_cr)
    FROM IPLPlayers 
    WHERE Role = p.Role
) 