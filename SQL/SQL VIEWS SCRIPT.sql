CREATE DATABASE FOOTBALL_MATCH_ANALYTICS;
USE FOOTBALL_MATCH_ANALYTICS;

SELECT * FROM results;
SELECT DISTINCT(YEAR(date)) FROM results;

ALTER TABLE RESULTS
DROP COLUMN new_date;
ALTER TABLE results
ADD COLUMN new_date DATE;

UPDATE results
SET new_date = STR_TO_DATE(date, '%d-%m-%Y');

UPDATE results
SET new_date = 
    CASE
        WHEN date REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$' 
            THEN STR_TO_DATE(date, '%d-%m-%Y')      -- dd-mm-yyyy
        WHEN date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN date                               -- yyyy-mm-dd (already valid)
        ELSE NULL                                   -- store unknown formats for review
    END;
SELECT date 
FROM results
WHERE new_date IS NULL;

ALTER TABLE results DROP COLUMN date;
ALTER TABLE results CHANGE new_date date DATE;


desc results1;





ALTER TABLE GOALSCORERS1
ADD COLUMN new_date DATE;

UPDATE GOALSCORERS1
SET new_date = STR_TO_DATE(date, '%d-%m-%Y');

UPDATE GOALSCORERS1
SET new_date = 
    CASE
        WHEN date REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$' 
            THEN STR_TO_DATE(date, '%d-%m-%Y')      -- dd-mm-yyyy
        WHEN date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN date                               -- yyyy-mm-dd (already valid)
        ELSE NULL                                   -- store unknown formats for review
    END;
SELECT date 
FROM GOALSCORERS1
WHERE new_date IS NULL;

ALTER TABLE GOALSCORERS1 DROP COLUMN date;
ALTER TABLE GOALSCORERS1 CHANGE new_date date DATE;


desc GOALSCORERS1;

CREATE VIEW vw_goals_by_player_year AS
SELECT
    YEAR(r.date) AS year,
    g.scorer,
    COUNT(*) AS total_goals
FROM RESULTS r
JOIN Goalscorers1 g
    ON r.MatchKey = g.MatchKey
GROUP BY YEAR(r.date), g.scorer
ORDER BY year, total_goals DESC;



select * from vw_goals_by_player_year;

CREATE VIEW vw_player_active_years AS
SELECT 
    g.scorer,
    MIN(YEAR(r.date)) AS first_year,
    MAX(YEAR(r.date)) AS last_year,
    CONCAT(MIN(YEAR(r.date)), ' - ', MAX(YEAR(r.date))) AS active_years
FROM Goalscorers1 g
JOIN RESULTS r ON g.MatchKey = r.MatchKey
GROUP BY g.scorer
ORDER BY first_year;

select * from vw_player_active_years;


CREATE VIEW vw_minute_wise_goals AS
SELECT 
    CASE 
        WHEN minute <= 15 THEN '0 - 15'
        WHEN minute <= 30 THEN '15 - 30'
        WHEN minute <= 45 THEN '30 - 45'
        WHEN minute <= 60 THEN '45 - 60'
        WHEN minute <= 75 THEN '60 - 75'
        WHEN minute <= 90 THEN '75 - 90'
        ELSE '90+ Extra Time'
    END AS time_slot,
    COUNT(*) AS total_goals
FROM goalscorers1   -- use your table name here
GROUP BY 
    CASE 
        WHEN minute <= 15 THEN '0 - 15'
        WHEN minute <= 30 THEN '15 - 30'
        WHEN minute <= 45 THEN '30 - 45'
        WHEN minute <= 60 THEN '45 - 60'
        WHEN minute <= 75 THEN '60 - 75'
        WHEN minute <= 90 THEN '75 - 90'
        ELSE '90+ Extra Time'
    END
ORDER BY 
    CASE 
        WHEN minute <= 15 THEN 1
        WHEN minute <= 30 THEN 2
        WHEN minute <= 45 THEN 3
        WHEN minute <= 60 THEN 4
        WHEN minute <= 75 THEN 5
        WHEN minute <= 90 THEN 6
        ELSE 7
    END;
    
    CREATE VIEW vw_minute_wise_goals1 AS
SELECT 
    time_slot,
    COUNT(*) AS total_goals
FROM (
    SELECT
        CASE 
            WHEN minute <= 15 THEN '0 - 15'
            WHEN minute <= 30 THEN '15 - 30'
            WHEN minute <= 45 THEN '30 - 45'
            WHEN minute <= 60 THEN '45 - 60'
            WHEN minute <= 75 THEN '60 - 75'
            WHEN minute <= 90 THEN '75 - 90'
            ELSE '90+ Extra Time'
        END AS time_slot
    FROM goalscorers1   -- your goalscorers table name
) AS sub
GROUP BY time_slot
ORDER BY 
    CASE time_slot
        WHEN '0 - 15' THEN 1
        WHEN '15 - 30' THEN 2
        WHEN '30 - 45' THEN 3
        WHEN '45 - 60' THEN 4
        WHEN '60 - 75' THEN 5
        WHEN '75 - 90' THEN 6
        ELSE 7
    END;


select * from vw_minute_wise_goals_dynamic;

CREATE VIEW vw_minute_wise_goals_dynamic AS
SELECT
    `results__2.Match Id`,
    team,
    scorer,
    minute,
    CASE 
        WHEN minute <= 15 THEN '0 - 15'
        WHEN minute <= 30 THEN '15 - 30'
        WHEN minute <= 45 THEN '30 - 45'
        WHEN minute <= 60 THEN '45 - 60'
        WHEN minute <= 75 THEN '60 - 75'
        WHEN minute <= 90 THEN '75 - 90'
        ELSE '90+ Extra Time'
    END AS time_slot
FROM goalscorers1;



CREATE VIEW vw_minute_wise_goals_dynamic1 AS
SELECT
    g.`results__2.Match Id`,
    r.tournament,
    g.team,
    g.scorer,
    g.minute,
    CASE 
        WHEN g.minute <= 15 THEN '0 - 15'
        WHEN g.minute <= 30 THEN '15 - 30'
        WHEN g.minute <= 45 THEN '30 - 45'
        WHEN g.minute <= 60 THEN '45 - 60'
        WHEN g.minute <= 75 THEN '60 - 75'
        WHEN g.minute <= 90 THEN '75 - 90'
        ELSE '90+ Extra Time'
    END AS time_slot
FROM goalscorers1 g
LEFT JOIN results r
    ON g.`results__2.Match Id` = r.`Match Id`;

select * from vw_minute_wise_goals_dynamic1;

-- View: Team Performance Summary (Win %, Avg Goals, Goal Difference)
CREATE VIEW vw_team_performance AS
SELECT 
    team,
    COUNT(*) AS total_matches,
    SUM(CASE WHEN result = 'Win' THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN result = 'Loss' THEN 1 ELSE 0 END) AS losses,
    SUM(CASE WHEN result = 'Draw' THEN 1 ELSE 0 END) AS draws,
    ROUND(SUM(CASE WHEN result = 'Win' THEN 1 ELSE 0 END)100.0 / COUNT(), 2) AS win_rate,
    AVG(goals_for) AS avg_goals_for,
    AVG(goals_against) AS avg_goals_against,
    AVG(goal_diff) AS avg_goal_diff
FROM (
    SELECT 
        match_id,
        home_team AS team,
        home_score AS goals_for,
        away_score AS goals_against,
        (home_score - away_score) AS goal_diff,
        CASE 
            WHEN home_score > away_score THEN 'Win'
            WHEN home_score < away_score THEN 'Loss'
            ELSE 'Draw'
        END AS result
    FROM results
    UNION ALL
    SELECT 
        match_id,
        away_team AS team,
        away_score AS goals_for,
        home_score AS goals_against,
        (away_score - home_score) AS goal_diff,
        CASE 
            WHEN away_score > home_score THEN 'Win'
            WHEN away_score < home_score THEN 'Loss'
            ELSE 'Draw'
        END AS result
    FROM results
) t
GROUP BY team;





CREATE VIEW vw_team_performance AS
SELECT 
    team,
    COUNT(*) AS total_matches,
    SUM(CASE WHEN result = 'Win' THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN result = 'Loss' THEN 1 ELSE 0 END) AS losses,
    SUM(CASE WHEN result = 'Draw' THEN 1 ELSE 0 END) AS draws,
    ROUND(SUM(CASE WHEN result = 'Win' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS win_rate,
    ROUND(AVG(goals_for), 2) AS avg_goals_for,
    ROUND(AVG(goals_against), 2) AS avg_goals_against,
    ROUND(AVG(goal_diff), 2) AS avg_goal_diff
FROM (
    -- home team record
    SELECT 
        r.MatchKey,
        r.home_team AS team,
        r.home_score AS goals_for,
        r.away_score AS goals_against,
        (r.home_score - r.away_score) AS goal_diff,
        CASE 
            WHEN r.home_score > r.away_score THEN 'Win'
            WHEN r.home_score < r.away_score THEN 'Loss'
            ELSE 'Draw'
        END AS result
    FROM RESULTS r
    
    UNION ALL
    
    -- away team record
    SELECT 
        r.MatchKey,
        r.away_team AS team,
        r.away_score AS goals_for,
        r.home_score AS goals_against,
        (r.away_score - r.home_score) AS goal_diff,
        CASE 
            WHEN r.away_score > r.home_score THEN 'Win'
            WHEN r.away_score < r.home_score THEN 'Loss'
            ELSE 'Draw'
        END AS result
    FROM RESULTS r
) t
GROUP BY team
ORDER BY win_rate DESC;

select * from vw_team_performance1;

CREATE VIEW vw_team_performance1 AS
SELECT 
    team,
    tournament,   -- add this line
    COUNT(*) AS total_matches,
    SUM(CASE WHEN result = 'Win' THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN result = 'Loss' THEN 1 ELSE 0 END) AS losses,
    SUM(CASE WHEN result = 'Draw' THEN 1 ELSE 0 END) AS draws,
    ROUND(SUM(CASE WHEN result = 'Win' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS win_rate,
    ROUND(AVG(goals_for), 2) AS avg_goals_for,
    ROUND(AVG(goals_against), 2) AS avg_goals_against,
    ROUND(AVG(goal_diff), 2) AS avg_goal_diff
FROM (
    -- home
    SELECT 
        r.MatchKey,
        r.tournament,
        r.home_team AS team,
        r.home_score AS goals_for,
        r.away_score AS goals_against,
        (r.home_score - r.away_score) AS goal_diff,
        CASE 
            WHEN r.home_score > r.away_score THEN 'Win'
            WHEN r.home_score < r.away_score THEN 'Loss'
            ELSE 'Draw'
        END AS result
    FROM RESULTS r
    
    UNION ALL
    
    -- away
    SELECT 
        r.MatchKey,
        r.tournament,
        r.away_team AS team,
        r.away_score AS goals_for,
        r.home_score AS goals_against,
        (r.away_score - r.home_score) AS goal_diff,
        CASE 
            WHEN r.away_score > r.home_score THEN 'Win'
            WHEN r.away_score < r.home_score THEN 'Loss'
            ELSE 'Draw'
        END AS result
    FROM RESULTS r
) t
GROUP BY team, tournament
ORDER BY win_rate DESC;

CREATE VIEW vw_distict_scorers AS
SELECT DISTINCT(SCORER) FROM GOALSCORERS1;

SELECT * FROM vw_distict_tournaments;

CREATE VIEW vw_distict_tournaments AS
SELECT DISTINCT(tournament) FROM RESULTS;