-- ============================================================
-- MONTARA FOOTBALL CLUB
-- Recruitment insight queries
-- Purpose: answer the recruitment team's business questions.
-- Read-only. Run after 01_schema.sql and 02_seed.sql.
-- ============================================================

SET NAMES utf8mb4;
USE football_recruitment_db;

-- Q1. Where does each target sit in the recruitment pipeline?
SELECT Status, COUNT(*) AS Players
FROM SHORTLIST
GROUP BY Status
ORDER BY FIELD(Status, 'Active', 'Under Review', 'Signed', 'Rejected', 'Withdrawn');

-- Q2. How much of the scouted pool has been scouted, and how much is still unassessed?
SELECT COUNT(*) AS TotalPlayers,
       SUM(R.PlayerID IS NOT NULL) AS PlayersScouted,
       SUM(R.PlayerID IS NULL) AS PlayersNotYetScouted
FROM PLAYER P
LEFT JOIN (SELECT DISTINCT PlayerID FROM SCOUTING_REPORT) R ON P.PlayerID = R.PlayerID;

-- Q3. Which players are the strongest prospects? (average potential and latest value)
SELECT P.FirstName, P.LastName, P.Position, C.ClubName,
       COUNT(SR.ReportID) AS Reports,
       ROUND(AVG(SR.PotentialRating), 1) AS AvgPotential,
       MAX(SR.EstimatedMarketValue) AS MaxEstimatedValue,
       SUM(SR.Recommendation = 'Shortlist') AS ShortlistVotes
FROM PLAYER P
JOIN CLUB C ON C.ClubID = P.ClubID
JOIN SCOUTING_REPORT SR ON SR.PlayerID = P.PlayerID
GROUP BY P.PlayerID, P.FirstName, P.LastName, P.Position, C.ClubName
ORDER BY AvgPotential DESC, MaxEstimatedValue ASC
LIMIT 10;

-- Q4. Which positions give the most potential per euro? (value for money)
SELECT P.Position,
       COUNT(*) AS Reports,
       ROUND(AVG(SR.PotentialRating), 1) AS AvgPotential,
       ROUND(AVG(SR.EstimatedMarketValue) / 1000000, 1) AS AvgValueEURm,
       ROUND(AVG(SR.PotentialRating) / (AVG(SR.EstimatedMarketValue) / 1000000), 2) AS PotentialPerEURm
FROM SCOUTING_REPORT SR
JOIN PLAYER P ON P.PlayerID = SR.PlayerID
GROUP BY P.Position
ORDER BY PotentialPerEURm DESC;

-- Q5. How does each scout rate players? (workload and calibration)
SELECT CONCAT(S.FirstName, ' ', S.LastName) AS Scout, S.Specialism,
       COUNT(SR.ReportID) AS Reports,
       ROUND(AVG(SR.PotentialRating), 1) AS AvgPotentialGiven,
       ROUND(100 * AVG(SR.Recommendation = 'Shortlist'), 0) AS ShortlistRatePct
FROM SCOUT S
LEFT JOIN SCOUTING_REPORT SR ON SR.ScoutID = S.ScoutID
GROUP BY S.ScoutID, S.FirstName, S.LastName, S.Specialism
ORDER BY Reports DESC;

-- Q6. Where do scouts disagree? (players with more than one report and a rating gap)
SELECT P.FirstName, P.LastName,
       COUNT(*) AS Reports,
       MIN(SR.PotentialRating) AS LowestRating,
       MAX(SR.PotentialRating) AS HighestRating,
       COUNT(DISTINCT SR.Recommendation) AS DistinctRecommendations
FROM SCOUTING_REPORT SR
JOIN PLAYER P ON P.PlayerID = SR.PlayerID
GROUP BY P.PlayerID, P.FirstName, P.LastName
HAVING COUNT(*) > 1
ORDER BY (MAX(SR.PotentialRating) - MIN(SR.PotentialRating)) DESC;

-- Q7. Which attacking targets produce the most per 90 minutes?
SELECT P.FirstName, P.LastName, P.Position, PF.Season,
       PF.Goals + PF.Assists AS GoalContributions,
       PF.MinutesPlayed,
       ROUND((PF.Goals + PF.Assists) * 90 / NULLIF(PF.MinutesPlayed, 0), 2) AS ContributionsPer90
FROM PERFORMANCE PF
JOIN PLAYER P ON P.PlayerID = PF.PlayerID
WHERE P.Position IN ('Striker', 'Left Winger', 'Right Winger', 'Attacking Midfielder')
  AND PF.MinutesPlayed >= 450
ORDER BY ContributionsPer90 DESC;

-- Q8. How young is the target pool? (age on 1 July 2026, the start of the 2026/27 season)
SELECT CASE
         WHEN TIMESTAMPDIFF(YEAR, DateOfBirth, '2026-07-01') < 19 THEN 'Under 19'
         WHEN TIMESTAMPDIFF(YEAR, DateOfBirth, '2026-07-01') < 21 THEN '19 to 20'
         WHEN TIMESTAMPDIFF(YEAR, DateOfBirth, '2026-07-01') < 24 THEN '21 to 23'
         ELSE '24 and over'
       END AS AgeBand,
       COUNT(*) AS Players
FROM PLAYER
GROUP BY AgeBand
ORDER BY MIN(DateOfBirth) DESC;

-- Q9. Which positions have no active or under-review shortlist target? (squad planning gaps)
SELECT Pos.Position
FROM (SELECT DISTINCT Position FROM PLAYER) Pos
WHERE Pos.Position NOT IN (
    SELECT P.Position
    FROM SHORTLIST SL
    JOIN PLAYER P ON P.PlayerID = SL.PlayerID
    WHERE SL.Status IN ('Active', 'Under Review')
);
