CREATE DATABASE IF NOT EXISTS football_recruitment_db CHARACTER SET utf8mb4;
-- ============================================================
-- MONTARA FOOTBALL CLUB
-- Database schema creation script
-- DBMS: MySQL 8.4
-- Purpose: Create the relational structure for the recruitment database.
-- ============================================================


USE football_recruitment_db;

CREATE TABLE IF NOT EXISTS LEAGUE (
    LeagueID INT AUTO_INCREMENT,
    LeagueName VARCHAR(100) NOT NULL,
    Country VARCHAR(50) NOT NULL,
    LeagueLevel TINYINT NOT NULL,
    PRIMARY KEY (LeagueID),
    UNIQUE (LeagueName, Country),
    CHECK (LeagueLevel BETWEEN 1 AND 5)
);
CREATE TABLE IF NOT EXISTS CLUB (
    ClubID INT AUTO_INCREMENT,
    ClubName VARCHAR(100) NOT NULL,
    Country VARCHAR(50) NOT NULL,
    LeagueID INT NOT NULL,
    PRIMARY KEY (ClubID),
    UNIQUE (ClubName, Country),
    FOREIGN KEY (LeagueID) REFERENCES LEAGUE(LeagueID)
);

CREATE TABLE IF NOT EXISTS PLAYER (
    PlayerID INT AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Nationality VARCHAR(50) NOT NULL,
    Position VARCHAR(30) NOT NULL,
    PreferredFoot VARCHAR(10) NULL,
    ClubID INT NOT NULL,
    PRIMARY KEY (PlayerID),
    CHECK (Position IN (
        'Goalkeeper', 'Centre Back', 'Left Back', 'Right Back',
        'Defensive Midfielder', 'Central Midfielder',
        'Attacking Midfielder', 'Left Winger', 'Right Winger', 'Striker'
    )),
    CHECK (PreferredFoot IN ('Right', 'Left', 'Both')),
    FOREIGN KEY (ClubID) REFERENCES CLUB(ClubID)
);
CREATE TABLE IF NOT EXISTS PERFORMANCE (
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
    FOREIGN KEY (PlayerID) REFERENCES PLAYER(PlayerID)
);
CREATE TABLE IF NOT EXISTS SCOUT (
    ScoutID INT AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Specialism VARCHAR(50) NOT NULL,
    Region VARCHAR(50) NOT NULL,
    PRIMARY KEY (ScoutID)
);
CREATE TABLE IF NOT EXISTS SCOUTING_REPORT (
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
    CHECK (Recommendation IN ('Monitor', 'Shortlist', 'Reject')),
    FOREIGN KEY (PlayerID) REFERENCES PLAYER(PlayerID),
    FOREIGN KEY (ScoutID) REFERENCES SCOUT(ScoutID)
);
CREATE TABLE IF NOT EXISTS SHORTLIST (
    ShortlistID INT AUTO_INCREMENT,
    PlayerID INT NOT NULL,
    DateAdded DATE NOT NULL,
    RecruitmentWindow VARCHAR(30) NOT NULL,
    Status VARCHAR(20) NOT NULL,
    PRIMARY KEY (ShortlistID),
    UNIQUE (PlayerID, RecruitmentWindow),
    CHECK (Status IN ('Active', 'Under Review', 'Signed', 'Rejected', 'Withdrawn')),
    FOREIGN KEY (PlayerID) REFERENCES PLAYER(PlayerID)
);
