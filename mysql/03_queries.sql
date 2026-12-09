SET NAMES utf8mb4;
USE football_recruitment_db;

SELECT * FROM PLAYER;

SELECT FirstName, LastName, Nationality, Position
FROM PLAYER;

SELECT *
FROM PLAYER
WHERE Nationality = 'Nigeria';

SELECT FirstName, LastName, Nationality, Position
FROM PLAYER
WHERE Position = 'Striker';

SELECT FirstName, LastName, DateOfBirth, Position
FROM PLAYER
ORDER BY DateOfBirth ASC;

SELECT FirstName, LastName, Nationality, Position
FROM PLAYER
WHERE Nationality = 'England'
ORDER BY LastName ASC;

SELECT COUNT(*) AS TotalPlayers
FROM PLAYER;

SELECT Position, COUNT(*) AS TotalPlayers
FROM PLAYER
GROUP BY Position
ORDER BY TotalPlayers DESC;

SELECT Position, COUNT(*) AS TotalPlayers
FROM PLAYER
GROUP BY Position
HAVING COUNT(*) >= 3
ORDER BY TotalPlayers DESC;

SELECT P.FirstName, P.LastName, P.Position, C.ClubName
FROM PLAYER P
INNER JOIN CLUB C ON P.ClubID = C.ClubID;

SELECT P.FirstName, P.LastName, C.ClubName, L.LeagueName, L.Country
FROM PLAYER P
INNER JOIN CLUB C ON P.ClubID = C.ClubID
INNER JOIN LEAGUE L ON C.LeagueID = L.LeagueID;

SELECT P.FirstName, P.LastName, P.Position,
       PF.Season, PF.Appearances, PF.Goals, PF.Assists
FROM PLAYER P
INNER JOIN PERFORMANCE PF ON P.PlayerID = PF.PlayerID;

SELECT SR.ReportID, P.FirstName, P.LastName,
       S.FirstName AS ScoutFirstName, S.LastName AS ScoutLastName,
       SR.PotentialRating, SR.EstimatedMarketValue, SR.Recommendation
FROM SCOUTING_REPORT SR
INNER JOIN PLAYER P ON SR.PlayerID = P.PlayerID
INNER JOIN SCOUT S ON SR.ScoutID = S.ScoutID
ORDER BY SR.ReportID;

SELECT P.FirstName, P.LastName, COUNT(SR.ReportID) AS NumberOfReports
FROM PLAYER P
INNER JOIN SCOUTING_REPORT SR ON P.PlayerID = SR.PlayerID
GROUP BY P.PlayerID, P.FirstName, P.LastName
HAVING COUNT(SR.ReportID) > 1
ORDER BY NumberOfReports DESC;

CREATE OR REPLACE VIEW Montara_Player_Overview AS
SELECT P.PlayerID, P.FirstName, P.LastName, P.Position, C.ClubName
FROM PLAYER P
INNER JOIN CLUB C ON P.ClubID = C.ClubID;

SELECT * FROM Montara_Player_Overview;

INSERT INTO SCOUT (FirstName, LastName, Specialism, Region)
VALUES ('Test', 'Scout', 'Youth Development', 'England');

SELECT *
FROM SCOUT
WHERE FirstName = 'Test' AND LastName = 'Scout';

UPDATE SCOUT
SET Specialism = 'Attacking Players'
WHERE FirstName = 'Test' AND LastName = 'Scout';

SELECT *
FROM SCOUT
WHERE FirstName = 'Test' AND LastName = 'Scout';

DELETE FROM SCOUT
WHERE FirstName = 'Test' AND LastName = 'Scout';

SELECT *
FROM SCOUT
WHERE FirstName = 'Test' AND LastName = 'Scout';

-- Rule 1: Information Rule.
SELECT * FROM PLAYER;

-- Rule 2: Guaranteed Access Rule.
SELECT FirstName, LastName, Nationality
FROM PLAYER
WHERE PlayerID = 1;

-- Rule 3: Systematic Treatment of NULL Values.
SELECT FirstName, LastName,
       COALESCE(PreferredFoot, 'Not recorded') AS PreferredFoot
FROM PLAYER;

-- Rule 4: Dynamic Online Catalogue.
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'football_recruitment_db';

CREATE OR REPLACE VIEW Montara_Player_Details AS
SELECT PlayerID, FirstName, LastName, Position
FROM PLAYER;

UPDATE Montara_Player_Details
SET Position = 'Right Winger'
WHERE PlayerID = 1;

START TRANSACTION;
UPDATE PLAYER
SET PreferredFoot = 'Right'
WHERE Position = 'Striker';

SELECT PlayerID, FirstName, LastName, Position, PreferredFoot
FROM PLAYER
WHERE Position = 'Striker';
ROLLBACK;

SELECT FirstName, LastName
FROM PLAYER
WHERE PlayerID = 1;

SELECT * FROM Montara_Player_Details;

SELECT CONSTRAINT_NAME, TABLE_NAME, CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'football_recruitment_db'
ORDER BY TABLE_NAME, CONSTRAINT_NAME;