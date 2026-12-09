USE football_recruitment_db;
SELECT DATABASE();

CREATE TABLE LEAGUE (
    LeagueID INT AUTO_INCREMENT,
    LeagueName VARCHAR(100) NOT NULL,
    Country VARCHAR(50) NOT NULL,
    LeagueLevel TINYINT NOT NULL,

    PRIMARY KEY (LeagueID),
    UNIQUE (LeagueName, Country),
    CHECK (LeagueLevel BETWEEN 1 AND 5)
);
DESCRIBE LEAGUE;
CREATE TABLE CLUB (
    ClubID INT AUTO_INCREMENT,
    ClubName VARCHAR(100) NOT NULL,
    Country VARCHAR(50) NOT NULL,
    LeagueID INT NOT NULL,

    PRIMARY KEY (ClubID),
    UNIQUE (ClubName, Country),

    FOREIGN KEY (LeagueID)
        REFERENCES LEAGUE(LeagueID)
);
DESCRIBE CLUB;
CREATE TABLE PLAYER (
    PlayerID INT AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Nationality VARCHAR(50) NOT NULL,
    Position VARCHAR(30) NOT NULL,
    PreferredFoot VARCHAR(10) NOT NULL,
    ClubID INT NOT NULL,

    PRIMARY KEY (PlayerID),

    CHECK (Position IN (
        'Goalkeeper',
        'Centre Back',
        'Left Back',
        'Right Back',
        'Defensive Midfielder',
        'Central Midfielder',
        'Attacking Midfielder',
        'Left Winger',
        'Right Winger',
        'Striker'
    )),

    CHECK (PreferredFoot IN ('Right', 'Left', 'Both')),

    FOREIGN KEY (ClubID)
        REFERENCES CLUB(ClubID)
);
DESCRIBE PLAYER;
CREATE TABLE PERFORMANCE (
    PerformanceID INT AUTO_INCREMENT,
    PlayerID INT NOT NULL,
    Season VARCHAR(9) NOT NULL,
    Competition VARCHAR(100) NOT NULL,
    Appearances INT NOT NULL,
    Starts INT NOT NULL,
    MinutesPlayed INT NOT NULL,
    Goals INT NOT NULL,
    Assists INT NOT NULL,

    PRIMARY KEY (PerformanceID),

    UNIQUE (PlayerID, Season, Competition),

    CHECK (Appearances >= 0),
    CHECK (Starts >= 0 AND Starts <= Appearances),
    CHECK (MinutesPlayed >= 0),
    CHECK (Goals >= 0),
    CHECK (Assists >= 0),

    FOREIGN KEY (PlayerID)
        REFERENCES PLAYER(PlayerID)
);
DESCRIBE PERFORMANCE;
CREATE TABLE SCOUT (
    ScoutID INT AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Specialism VARCHAR(50) NOT NULL,
    Region VARCHAR(50) NOT NULL,

    PRIMARY KEY (ScoutID)
);
DESCRIBE SCOUT;
CREATE TABLE SCOUTING_REPORT (
    ReportID INT AUTO_INCREMENT,
    PlayerID INT NOT NULL,
    ScoutID INT NOT NULL,
    ReportDate DATE NOT NULL,
    Strengths TEXT NOT NULL,
    Weaknesses TEXT NOT NULL,
    PotentialRating TINYINT NOT NULL,
    EstimatedMarketValue DECIMAL(12,2) NOT NULL,
    Recommendation VARCHAR(20) NOT NULL,

    PRIMARY KEY (ReportID),

    CHECK (PotentialRating BETWEEN 1 AND 10),
    CHECK (EstimatedMarketValue >= 0),

    CHECK (Recommendation IN (
        'Monitor',
        'Shortlist',
        'Reject'
    )),

    FOREIGN KEY (PlayerID)
        REFERENCES PLAYER(PlayerID),

    FOREIGN KEY (ScoutID)
        REFERENCES SCOUT(ScoutID)
);
DESCRIBE SCOUTING_REPORT;
CREATE TABLE SHORTLIST (
    ShortlistID INT AUTO_INCREMENT,
    PlayerID INT NOT NULL,
    DateAdded DATE NOT NULL,
    RecruitmentWindow VARCHAR(30) NOT NULL,
    Status VARCHAR(20) NOT NULL,

    PRIMARY KEY (ShortlistID),

    UNIQUE (PlayerID, RecruitmentWindow),

    CHECK (Status IN (
        'Active',
        'Under Review',
        'Signed',
        'Rejected',
        'Withdrawn'
    )),

    FOREIGN KEY (PlayerID)
        REFERENCES PLAYER(PlayerID)
);
DESCRIBE SHORTLIST;
SHOW TABLES;
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'football_recruitment_db'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;
INSERT INTO LEAGUE (LeagueName, Country, LeagueLevel)
VALUES
('Premier League', 'England', 1),
('Championship', 'England', 2),
('La Liga', 'Spain', 1),
('Segunda Division', 'Spain', 2),
('Primeira Liga', 'Portugal', 1),
('Liga Portugal 2', 'Portugal', 2),
('Eredivisie', 'Netherlands', 1),
('Bundesliga', 'Germany', 1),
('Serie A', 'Italy', 1),
('Ligue 1', 'France', 1);
SELECT * FROM LEAGUE;
INSERT INTO CLUB (ClubName, Country, LeagueID)
VALUES
-- England, Premier League
('Arsenal', 'England', 1),
('Liverpool', 'England', 1),
('Manchester United', 'England', 1),

-- England, Championship
('Burnley', 'England', 2),
('Southampton', 'England', 2),

-- Spain, La Liga
('Real Madrid', 'Spain', 3),
('Barcelona', 'Spain', 3),

-- Spain, Segunda Division
('UD Almeria', 'Spain', 4),
('SD Eibar', 'Spain', 4),

-- Portugal, Primeira Liga
('Benfica', 'Portugal', 5),
('Sporting CP', 'Portugal', 5),

-- Portugal, Liga Portugal 2
('Maritimo', 'Portugal', 6),
('Academico Viseu', 'Portugal', 6),

-- Netherlands, Eredivisie
('Ajax', 'Netherlands', 7),
('PSV Eindhoven', 'Netherlands', 7),

-- Germany, Bundesliga
('Bayern Munich', 'Germany', 8),
('Borussia Dortmund', 'Germany', 8),

-- Italy, Serie A
('Inter Milan', 'Italy', 9),
('Juventus', 'Italy', 9),

-- France, Ligue 1
('Paris Saint-Germain', 'France', 10),
('Marseille', 'France', 10);
SELECT
    C.ClubID,
    C.ClubName,
    C.Country,
    L.LeagueName
FROM CLUB C
JOIN LEAGUE L
ON C.LeagueID = L.LeagueID
ORDER BY L.LeagueID, C.ClubName;
SELECT
    ClubID,
    ClubName,
    Country
FROM CLUB
ORDER BY ClubID;
SELECT ClubID, ClubName
FROM CLUB
ORDER BY ClubID;
INSERT INTO PLAYER
(FirstName, LastName, DateOfBirth, Nationality, Position, PreferredFoot, ClubID)
VALUES
('Max', 'Dowman', '2009-12-31', 'England', 'Right Winger', 'Left', 1),
('Rio', 'Ngumoha', '2008-08-29', 'England', 'Left Winger', 'Right', 2),
('Giovanni', 'Leoni', '2006-12-21', 'Italy', 'Centre Back', 'Right', 2),
('Conor', 'Bradley', '2003-07-09', 'Northern Ireland', 'Right Back', 'Right', 2),
('Kobbie', 'Mainoo', '2005-04-19', 'England', 'Central Midfielder', 'Right', 3),
('Max', 'Weiss', '2004-06-15', 'Germany', 'Goalkeeper', 'Right', 4),
('Kuryu', 'Matsuki', '2003-04-30', 'Japan', 'Attacking Midfielder', 'Left', 5),
('Romeo', 'Akachukwu', '2006-07-28', 'Ireland', 'Attacking Midfielder', 'Right', 5);
SELECT * FROM PLAYER;
ALTER TABLE PLAYER
MODIFY PreferredFoot VARCHAR(10) NULL;
DESCRIBE PLAYER;
INSERT INTO PLAYER
(FirstName, LastName, DateOfBirth, Nationality, Position, PreferredFoot, ClubID)
VALUES
('Arda', 'Güler', '2005-02-25', 'Turkey', 'Attacking Midfielder', NULL, 6),
('Endrick', 'Felipe Moreira de Sousa', '2006-07-21', 'Brazil', 'Striker', NULL, 6),
('Pau', 'Cubarsí', '2007-01-22', 'Spain', 'Centre Back', NULL, 7),
('Lamine', 'Yamal', '2007-07-13', 'Spain', 'Right Winger', NULL, 7),
('Quim', 'Junyent', '2007-03-25', 'Spain', 'Central Midfielder', NULL, 8),
('Stefan', 'Dzodic', '2005-03-15', 'Serbia', 'Central Midfielder', NULL, 8),
('Lucas', 'Núñez', '2006-03-18', 'Spain', 'Central Midfielder', NULL, 9);
SELECT
    PlayerID,
    FirstName,
    LastName,
    Nationality,
    Position,
    ClubID
FROM PLAYER
ORDER BY PlayerID;
UPDATE CLUB
SET ClubName = 'Penafiel'
WHERE ClubID = 12;

UPDATE CLUB
SET ClubName = 'Sporting CP B'
WHERE ClubID = 13;
SELECT
    C.ClubID,
    C.ClubName,
    L.LeagueName
FROM CLUB C
JOIN LEAGUE L
    ON C.LeagueID = L.LeagueID
WHERE C.ClubID BETWEEN 10 AND 13
ORDER BY C.ClubID;
INSERT INTO PLAYER
(FirstName, LastName, DateOfBirth, Nationality, Position, PreferredFoot, ClubID)
VALUES
('Alessandro', 'Circati', '2003-10-10', 'Australia', 'Centre Back', NULL, 10),
('Andreas', 'Schjelderup', '2004-06-01', 'Norway', 'Left Winger', NULL, 10),
('João', 'Simões', '2007-01-06', 'Portugal', 'Central Midfielder', NULL, 11),
('Rafael', 'Nel', '2005-04-03', 'Portugal', 'Striker', NULL, 11),
('Alexéi', 'Rojas', '2005-09-28', 'Colombia', 'Goalkeeper', NULL, 12),
('João', 'Muniz', '2005-06-26', 'Portugal', 'Centre Back', NULL, 13),
('Bruno', 'Ramos', '2005-01-18', 'Brazil', 'Centre Back', NULL, 13);
SELECT
    P.PlayerID,
    P.FirstName,
    P.LastName,
    C.ClubName,
    L.LeagueName
FROM PLAYER P
JOIN CLUB C
    ON P.ClubID = C.ClubID
JOIN LEAGUE L
    ON C.LeagueID = L.LeagueID
ORDER BY P.PlayerID;
INSERT INTO PLAYER
(FirstName, LastName, DateOfBirth, Nationality, Position, PreferredFoot, ClubID)
VALUES
('Jorthy', 'Mokio', '2008-02-29', 'DR Congo', 'Defensive Midfielder', NULL, 14),
('Aaron', 'Bouwman', '2007-08-28', 'Netherlands', 'Centre Back', NULL, 14),
('Yarek', 'Gasiorowski', '2005-01-12', 'Spain', 'Centre Back', NULL, 15),

('Tom', 'Bischof', '2005-06-28', 'Germany', 'Central Midfielder', NULL, 16),
('Jobe', 'Bellingham', '2005-09-23', 'England', 'Central Midfielder', NULL, 17),
('Joane', 'Gadou', '2007-01-17', 'France', 'Centre Back', NULL, 17),

('Pio', 'Esposito', '2005-06-28', 'Italy', 'Striker', NULL, 18),
('Aleksandar', 'Stankovic', '2005-08-03', 'Serbia', 'Defensive Midfielder', NULL, 18),
('Kenan', 'Yildiz', '2005-05-04', 'Turkey', 'Attacking Midfielder', NULL, 19),

('Desire', 'Doue', '2005-06-03', 'France', 'Striker', NULL, 20),
('Senny', 'Mayulu', '2006-05-17', 'France', 'Central Midfielder', NULL, 20),
('Dro', 'Fernandez', '2008-01-12', 'Spain', 'Central Midfielder', NULL, 20),
('Tochukwu', 'Nnadi', '2003-06-30', 'Nigeria', 'Defensive Midfielder', NULL, 21);
SELECT
    P.PlayerID,
    P.FirstName,
    P.LastName,
    C.ClubName,
    L.LeagueName
FROM PLAYER P
JOIN CLUB C
    ON P.ClubID = C.ClubID
JOIN LEAGUE L
    ON C.LeagueID = L.LeagueID
ORDER BY P.PlayerID;
SELECT COUNT(*) AS TotalPlayers
FROM PLAYER;
SELECT
    L.LeagueName,
    COUNT(P.PlayerID) AS TotalPlayers
FROM LEAGUE L
JOIN CLUB C
    ON L.LeagueID = C.LeagueID
LEFT JOIN PLAYER P
    ON C.ClubID = P.ClubID
GROUP BY L.LeagueID, L.LeagueName
ORDER BY L.LeagueID;
SELECT COUNT(*) AS TotalPlayers
FROM PLAYER;
INSERT INTO SCOUT
(FirstName, LastName, Specialism, Region)
VALUES
('Daniel', 'Murphy', 'Attacking Players', 'England'),
('Marco', 'Rossi', 'Defensive Players', 'Italy'),
('James', 'Carter', 'Midfielders', 'Europe'),
('Samuel', 'Okafor', 'Youth Development', 'Africa'),
('Luis', 'Fernandez', 'Goalkeepers', 'Spain');
SELECT *
FROM SCOUT;
SELECT
    P.PlayerID,
    P.FirstName,
    P.LastName,
    C.ClubName,
    L.LeagueName
FROM PLAYER P
JOIN CLUB C
    ON P.ClubID = C.ClubID
JOIN LEAGUE L
    ON C.LeagueID = L.LeagueID
ORDER BY P.PlayerID;
INSERT INTO PERFORMANCE
(PlayerID, Season, Competition, Appearances, Starts, MinutesPlayed, Goals, Assists)
VALUES
(1, '2025/26', 'Premier League', 18, 10, 980, 4, 3),
(2, '2025/26', 'Premier League', 15, 8, 760, 5, 2),
(3, '2025/26', 'Premier League', 12, 9, 810, 1, 0),
(4, '2025/26', 'Premier League', 24, 21, 1890, 1, 3),
(5, '2025/26', 'Premier League', 20, 15, 1350, 2, 2),
(6, '2025/26', 'Championship', 25, 24, 2160, 0, 0),
(7, '2025/26', 'Championship', 22, 14, 1260, 5, 4),
(8, '2025/26', 'Championship', 19, 12, 1080, 3, 2),
(9, '2025/26', 'La Liga', 20, 16, 1440, 4, 5),
(10, '2025/26', 'La Liga', 22, 15, 1350, 7, 3),
(11, '2025/26', 'La Liga', 18, 17, 1530, 0, 0),
(12, '2025/26', 'La Liga', 25, 22, 1980, 8, 6),
(13, '2025/26', 'Segunda Division', 20, 14, 1260, 2, 3),
(14, '2025/26', 'Segunda Division', 23, 20, 1800, 1, 1),
(15, '2025/26', 'Segunda Division', 16, 12, 1080, 4, 2),
(16, '2025/26', 'Primeira Liga', 21, 18, 1620, 1, 0),
(17, '2025/26', 'Primeira Liga', 19, 13, 1170, 6, 4),
(18, '2025/26', 'Primeira Liga', 17, 10, 900, 3, 5),
(19, '2025/26', 'Primeira Liga', 15, 8, 720, 7, 1),
(20, '2025/26', 'Liga Portugal 2', 22, 20, 1800, 0, 0),
(21, '2025/26', 'Liga Portugal 2', 18, 16, 1440, 1, 0),
(22, '2025/26', 'Liga Portugal 2', 24, 19, 1710, 2, 2),
(23, '2025/26', 'Eredivisie', 20, 15, 1350, 1, 4),
(24, '2025/26', 'Eredivisie', 17, 12, 1080, 0, 1),
(25, '2025/26', 'Eredivisie', 23, 21, 1890, 2, 1),
(26, '2025/26', 'Bundesliga', 19, 14, 1260, 3, 4),
(27, '2025/26', 'Bundesliga', 21, 18, 1620, 4, 3),
(28, '2025/26', 'Bundesliga', 15, 11, 990, 0, 0),
(29, '2025/26', 'Serie A', 22, 16, 1440, 8, 2),
(30, '2025/26', 'Serie A', 18, 13, 1170, 1, 2),
(31, '2025/26', 'Serie A', 20, 17, 1530, 6, 3),
(32, '2025/26', 'Ligue 1', 21, 17, 1530, 5, 4),
(33, '2025/26', 'Ligue 1', 19, 12, 1080, 3, 5),
(34, '2025/26', 'Ligue 1', 16, 10, 900, 2, 3),
(35, '2025/26', 'Ligue 1', 20, 18, 1620, 1, 1);
SELECT COUNT(*) AS TotalPerformanceRecords
FROM PERFORMANCE;
SELECT
    P.FirstName,
    P.LastName,
    PF.Season,
    PF.Appearances,
    PF.Starts,
    PF.MinutesPlayed,
    PF.Goals,
    PF.Assists
FROM PERFORMANCE PF
JOIN PLAYER P
    ON PF.PlayerID = P.PlayerID
ORDER BY P.PlayerID;
INSERT INTO SCOUTING_REPORT
(PlayerID, ScoutID, ReportDate, Strengths, Weaknesses,
 PotentialRating, EstimatedMarketValue, Recommendation)
VALUES
(1, 1, '2026-10-10', 'Excellent pace, dribbling and attacking movement', 'Needs to improve physical strength', 9, 12000000, 'Shortlist'),
(2, 1, '2026-10-11', 'Strong acceleration and finishing ability', 'Needs more consistency in decision making', 9, 18000000, 'Shortlist'),
(5, 3, '2026-10-12', 'Good ball control and passing range', 'Needs to contribute more in attacking areas', 8, 35000000, 'Monitor'),

(9, 3, '2026-10-13', 'Creative passing and excellent technical ability', 'Needs to improve defensive contribution', 9, 45000000, 'Shortlist'),
(10, 1, '2026-10-14', 'Strong finishing and attacking awareness', 'Needs to improve consistency', 8, 25000000, 'Shortlist'),
(11, 2, '2026-10-15', 'Good positioning and defensive awareness', 'Needs to improve aerial strength', 9, 30000000, 'Monitor'),

(13, 3, '2026-10-16', 'Good vision and passing ability', 'Needs to improve physical development', 8, 5000000, 'Monitor'),
(15, 4, '2026-10-17', 'Good technical ability and attacking movement', 'Needs to improve decision making', 8, 4000000, 'Shortlist'),

(16, 2, '2026-10-18', 'Strong defensive positioning and anticipation', 'Needs to improve distribution', 8, 15000000, 'Monitor'),
(17, 1, '2026-10-19', 'Good movement and finishing ability', 'Needs to improve physical strength', 9, 22000000, 'Shortlist'),
(18, 3, '2026-10-20', 'Good passing range and tactical awareness', 'Needs to improve consistency', 8, 12000000, 'Monitor'),

(23, 4, '2026-10-21', 'Excellent technical ability and close control', 'Needs to improve physical strength', 9, 10000000, 'Shortlist'),
(26, 2, '2026-10-22', 'Good passing and positional awareness', 'Needs to improve defensive consistency', 8, 25000000, 'Monitor'),

(29, 1, '2026-10-23', 'Strong finishing and movement in the box', 'Needs to improve link up play', 9, 30000000, 'Shortlist'),
(35, 5, '2026-10-24', 'Good reflexes and command of the penalty area', 'Needs to improve distribution under pressure', 8, 8000000, 'Monitor');
SELECT COUNT(*) AS TotalScoutingReports
FROM SCOUTING_REPORT;
SELECT
    SR.ReportID,
    P.FirstName,
    P.LastName,
    S.FirstName AS ScoutFirstName,
    S.LastName AS ScoutLastName,
    SR.PotentialRating,
    SR.EstimatedMarketValue,
    SR.Recommendation
FROM SCOUTING_REPORT SR
JOIN PLAYER P
    ON SR.PlayerID = P.PlayerID
JOIN SCOUT S
    ON SR.ScoutID = S.ScoutID
ORDER BY SR.ReportID;
INSERT INTO SCOUTING_REPORT
(PlayerID, ScoutID, ReportDate, Strengths, Weaknesses,
 PotentialRating, EstimatedMarketValue, Recommendation)
VALUES
(1, 3, '2026-10-25', 'Excellent attacking movement and technical ability', 'Needs more experience at senior level', 9, 12000000, 'Shortlist'),

(9, 1, '2026-10-26', 'Excellent creativity and attacking vision', 'Needs to improve physical strength', 8, 45000000, 'Monitor'),

(17, 3, '2026-10-27', 'Good passing range and attacking awareness', 'Needs to improve defensive positioning', 8, 22000000, 'Monitor'),

(23, 1, '2026-10-28', 'Strong dribbling and attacking intelligence', 'Needs to improve decision making', 9, 10000000, 'Shortlist'),

(29, 2, '2026-10-29', 'Good movement and pressing ability', 'Needs to improve defensive contribution', 8, 30000000, 'Monitor');
SELECT COUNT(*) AS TotalScoutingReports
FROM SCOUTING_REPORT;
SELECT
    P.FirstName,
    P.LastName,
    COUNT(SR.ReportID) AS NumberOfReports
FROM PLAYER P
JOIN SCOUTING_REPORT SR
    ON P.PlayerID = SR.PlayerID
GROUP BY P.PlayerID, P.FirstName, P.LastName
HAVING COUNT(SR.ReportID) > 1
ORDER BY NumberOfReports DESC;
INSERT INTO SHORTLIST
(PlayerID, DateAdded, RecruitmentWindow, Status)
VALUES
(1, '2026-10-10', 'Summer 2027', 'Active'),
(2, '2026-10-11', 'Summer 2027', 'Under Review'),
(5, '2026-10-12', 'Summer 2027', 'Active'),
(9, '2026-10-13', 'Summer 2027', 'Active'),
(10, '2026-10-14', 'Summer 2027', 'Under Review'),
(13, '2026-10-15', 'January 2027', 'Active'),
(15, '2026-10-16', 'January 2027', 'Rejected'),
(17, '2026-10-17', 'Summer 2027', 'Active'),
(23, '2026-10-18', 'Summer 2027', 'Under Review'),
(26, '2026-10-19', 'January 2027', 'Withdrawn'),
(29, '2026-10-20', 'Summer 2027', 'Signed'),
(35, '2026-10-21', 'January 2027', 'Active');
SELECT
    SH.ShortlistID,
    P.FirstName,
    P.LastName,
    SH.DateAdded,
    SH.RecruitmentWindow,
    SH.Status
FROM SHORTLIST SH
JOIN PLAYER P
    ON SH.PlayerID = P.PlayerID
ORDER BY SH.ShortlistID;
SELECT
    Status,
    COUNT(*) AS TotalPlayers
FROM SHORTLIST
GROUP BY Status
ORDER BY Status;
SELECT *
FROM PLAYER;
SELECT
    FirstName,
    LastName,
    Nationality,
    Position
FROM PLAYER;
SELECT *
FROM PLAYER
WHERE Nationality = 'Nigeria';
SELECT
    FirstName,
    LastName,
    Nationality,
    Position
FROM PLAYER
WHERE Position = 'Striker';
SELECT
    FirstName,
    LastName,
    DateOfBirth,
    Position
FROM PLAYER
ORDER BY DateOfBirth ASC;
SELECT
    FirstName,
    LastName,
    Nationality,
    Position
FROM PLAYER
WHERE Nationality = 'England'
ORDER BY LastName ASC;
SELECT COUNT(*) AS TotalPlayers
FROM PLAYER;
SELECT
    Position,
    COUNT(*) AS TotalPlayers
FROM PLAYER
GROUP BY Position
ORDER BY TotalPlayers DESC;
SELECT
    Position,
    COUNT(*) AS TotalPlayers
FROM PLAYER
GROUP BY Position
HAVING COUNT(*) >= 3
ORDER BY TotalPlayers DESC;
SELECT
    PLAYER.FirstName,
    PLAYER.LastName,
    PLAYER.Position,
    CLUB.ClubName
FROM PLAYER
INNER JOIN CLUB
    ON PLAYER.ClubID = CLUB.ClubID;
    SELECT
    PLAYER.FirstName,
    PLAYER.LastName,
    CLUB.ClubName,
    LEAGUE.LeagueName,
    LEAGUE.Country
FROM PLAYER
INNER JOIN CLUB
    ON PLAYER.ClubID = CLUB.ClubID
INNER JOIN LEAGUE
    ON CLUB.LeagueID = LEAGUE.LeagueID;
    SELECT
    PLAYER.FirstName,
    PLAYER.LastName,
    PLAYER.Position,
    PERFORMANCE.Season,
    PERFORMANCE.Appearances,
    PERFORMANCE.Goals,
    PERFORMANCE.Assists
FROM PLAYER
INNER JOIN PERFORMANCE
    ON PLAYER.PlayerID = PERFORMANCE.PlayerID;
    INSERT INTO SCOUT
    (FirstName, LastName, Specialism, Region)
VALUES
    ('Test', 'Scout', 'Youth Development', 'England');
    SELECT *
FROM SCOUT
WHERE FirstName = 'Test'
AND LastName = 'Scout';
UPDATE SCOUT
SET Specialism = 'Attacking Players'
WHERE FirstName = 'Test'
AND LastName = 'Scout';
SELECT *
FROM SCOUT
WHERE FirstName = 'Test'
AND LastName = 'Scout';
DELETE FROM SCOUT
WHERE FirstName = 'Test'
AND LastName = 'Scout';
SELECT *
FROM SCOUT
WHERE FirstName = 'Test'
AND LastName = 'Scout';
CREATE VIEW Montara_Player_Overview AS
SELECT
    PLAYER.PlayerID,
    PLAYER.FirstName,
    PLAYER.LastName,
    PLAYER.Position,
    CLUB.ClubName
FROM PLAYER
INNER JOIN CLUB
    ON PLAYER.ClubID = CLUB.ClubID;
    SELECT *
FROM Montara_Player_Overview;
SELECT *
FROM PLAYER;
SELECT FirstName, LastName, Nationality
FROM PLAYER
WHERE PlayerID = 1;
SELECT
    FirstName,
    LastName,
    COALESCE(PreferredFoot, 'Not recorded') AS PreferredFoot
FROM PLAYER;
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'football_recruitment_db';
UPDATE Montara_Player_Overview
SET Position = 'Central Midfielder'
WHERE PlayerID = 1;
CREATE VIEW Montara_Player_Details AS
SELECT PlayerID, FirstName, LastName, Position
FROM PLAYER;
UPDATE Montara_Player_Details
SET Position = 'Right Winger'
WHERE PlayerID = 1;
UPDATE PLAYER
SET PreferredFoot = 'Right'
WHERE Position = 'Striker';
SELECT FirstName, LastName
FROM PLAYER
WHERE PlayerID = 1;
SELECT *
FROM Montara_Player_Details;
SELECT
    CONSTRAINT_NAME,
    TABLE_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'football_recruitment_db';
SELECT
    PlayerID,
    FirstName,
    LastName,
    Position,
    PreferredFoot
FROM PLAYER
WHERE PlayerID = 1
   OR Position = 'Striker';