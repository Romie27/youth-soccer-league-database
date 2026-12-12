-- =====================================================================
-- Youth Soccer League Database
-- Author: Adriana Becerra
-- Tools:  MySQL 8.0.16+ / MySQL Workbench
--
-- Tracks seasons, divisions, clubs, teams, players, coaches,
-- team registrations, coach assignments and game schedules.
-- Every table and column name ends in _AB (a course naming convention).
--
-- Sections:
--   1. Create the database
--   2. Create the tables
--   3. Load sample data
--   4. Reporting queries
-- =====================================================================


-- =====================================================================
-- 1. Create the database
-- =====================================================================
DROP DATABASE IF EXISTS SOCCER_LEAGUE_AB;
CREATE DATABASE SOCCER_LEAGUE_AB;
USE SOCCER_LEAGUE_AB;


-- =====================================================================
-- 2. Create the tables
-- =====================================================================

-- A league season (fall, spring, summer or winter of a given year)
CREATE TABLE SEASON_AB (
    SEASON_ID_AB        INT           PRIMARY KEY,
    SEASON_NAME_AB      VARCHAR(6)    NOT NULL,
    SEASON_YEAR_AB      DECIMAL(4,0)  NOT NULL,
    REG_START_DATE_AB   DATE          NOT NULL,
    REG_END_DATE_AB     DATE          NOT NULL,
    START_DATE_AB       DATE          NOT NULL,
    END_DATE_AB         DATE          NOT NULL
);

-- An age and sex division within one season
CREATE TABLE DIVISION_AB (
    DIVISION_ID_AB      INT           PRIMARY KEY,
    DIVISION_AGE_AB     INT           NOT NULL,
    DIVISION_SEX_AB     VARCHAR(5)    NOT NULL,
    DIVISION_RANK_AB    INT           NOT NULL,
    DIVISION_EMAIL_AB   VARCHAR(30)   NOT NULL UNIQUE,
    DIVISION_PHONE_AB   CHAR(11)      NOT NULL UNIQUE,
    SEASON_ID_AB        INT           NOT NULL,
    FOREIGN KEY (SEASON_ID_AB) REFERENCES SEASON_AB (SEASON_ID_AB)
);

-- A soccer club that fields one or more teams
CREATE TABLE CLUB_AB (
    CLUB_ID_AB            INT          PRIMARY KEY,
    CLUB_NAME_AB          VARCHAR(23)  NOT NULL,
    CLUB_EMAIL_AB         VARCHAR(20)  NOT NULL,
    CLUB_PHONE_AB         CHAR(11)     NOT NULL,
    CLUB_ABBREVIATION_AB  VARCHAR(5)   UNIQUE
);

-- A team, which belongs to exactly one club
CREATE TABLE TEAM_AB (
    TEAM_ID_AB          INT           PRIMARY KEY,
    TEAM_BIRTH_YEAR_AB  DECIMAL(4,0)  NOT NULL,
    TEAM_SEX_AB         VARCHAR(5)    NOT NULL,
    TEAM_NAME_AB        VARCHAR(20)   NOT NULL,
    TEAM_EMAIL_AB       VARCHAR(20)   NOT NULL,
    TEAM_PHONE_AB       CHAR(11)      NOT NULL,
    CLUB_ID_AB          INT           NOT NULL,
    FOREIGN KEY (CLUB_ID_AB) REFERENCES CLUB_AB (CLUB_ID_AB)
);

-- A team's registration in a division
CREATE TABLE REGISTRATION_AB (
    REGISTRATION_ID_AB    INT   PRIMARY KEY,
    TEAM_ID_AB            INT   NOT NULL,
    DIVISION_ID_AB        INT   NOT NULL,
    REGISTRATION_DATE_AB  DATE  NOT NULL,
    UNIQUE (TEAM_ID_AB, DIVISION_ID_AB),              -- a team registers in a division only once
    FOREIGN KEY (TEAM_ID_AB)     REFERENCES TEAM_AB (TEAM_ID_AB),
    FOREIGN KEY (DIVISION_ID_AB) REFERENCES DIVISION_AB (DIVISION_ID_AB)
);

-- Details shared by players and coaches (TYPE_AB: 'P' = player, 'C' = coach)
CREATE TABLE PERSON_AB (
    PERSON_ID_AB      INT          PRIMARY KEY,
    FIRST_NAME_AB     VARCHAR(15)  NOT NULL,
    MIDDLE_NAME_AB    VARCHAR(15),
    LAST_NAME_AB      VARCHAR(15)  NOT NULL,
    DATE_OF_BIRTH_AB  DATE         NOT NULL,
    TYPE_AB           CHAR(1)      NOT NULL
);

-- A player (subtype of PERSON_AB)
CREATE TABLE PLAYER_AB (
    PLAYER_ID_AB     INT          PRIMARY KEY,
    PARENT_EMAIL_AB  VARCHAR(20)  NOT NULL,
    FOREIGN KEY (PLAYER_ID_AB) REFERENCES PERSON_AB (PERSON_ID_AB)
);

-- A coach (subtype of PERSON_AB)
CREATE TABLE COACH_AB (
    COACH_ID_AB      INT           PRIMARY KEY,
    START_YEAR_AB    DECIMAL(4,0)  NOT NULL,
    MOBILE_PHONE_AB  CHAR(12)      NOT NULL,
    FOREIGN KEY (COACH_ID_AB) REFERENCES PERSON_AB (PERSON_ID_AB)
);

-- The team a player is on in a season
CREATE TABLE PLAYER_REGISTRATION_AB (
    PLAYER_REG_ID_AB  INT  PRIMARY KEY,
    PLAYER_ID_AB      INT  NOT NULL,
    TEAM_ID_AB        INT  NOT NULL,
    SEASON_ID_AB      INT  NOT NULL,
    JERSEY_NUMBER_AB  INT  NOT NULL,
    UNIQUE (PLAYER_ID_AB, SEASON_ID_AB),              -- one team per player per season
    FOREIGN KEY (PLAYER_ID_AB) REFERENCES PLAYER_AB (PLAYER_ID_AB),
    FOREIGN KEY (TEAM_ID_AB)   REFERENCES TEAM_AB (TEAM_ID_AB),
    FOREIGN KEY (SEASON_ID_AB) REFERENCES SEASON_AB (SEASON_ID_AB)
);

-- A coach hired for a team in a season
CREATE TABLE COACH_ASSIGNMENT_AB (
    ASSIGNMENT_ID_AB  INT   PRIMARY KEY,
    COACH_ID_AB       INT   NOT NULL,
    TEAM_ID_AB        INT   NOT NULL,
    SEASON_ID_AB      INT   NOT NULL,
    COACHING_NUM_AB   INT   NOT NULL CHECK (COACHING_NUM_AB IN (1, 2)),
    HIRE_DATE_AB      DATE  NOT NULL,
    UNIQUE (TEAM_ID_AB, SEASON_ID_AB),                    -- one coach per team per season
    UNIQUE (COACH_ID_AB, SEASON_ID_AB, COACHING_NUM_AB),  -- at most two teams per coach per season
    FOREIGN KEY (COACH_ID_AB)  REFERENCES COACH_AB (COACH_ID_AB),
    FOREIGN KEY (TEAM_ID_AB)   REFERENCES TEAM_AB (TEAM_ID_AB),
    FOREIGN KEY (SEASON_ID_AB) REFERENCES SEASON_AB (SEASON_ID_AB)
);

-- A scheduled game between two teams in the same division
CREATE TABLE GAME_AB (
    GAME_CODE_AB        VARCHAR(8)   PRIMARY KEY,
    GAME_DATE_AB        DATE         NOT NULL,
    GAME_TIME_AB        TIME         NOT NULL,
    GAME_CITY_AB        VARCHAR(20)  NOT NULL,
    DIVISION_ID_AB      INT          NOT NULL,
    FIRST_TEAM_ID_AB    INT          NOT NULL,
    SECOND_TEAM_ID_AB   INT          NOT NULL,
    UNIQUE (DIVISION_ID_AB, FIRST_TEAM_ID_AB, SECOND_TEAM_ID_AB),  -- each matchup once per division
    FOREIGN KEY (DIVISION_ID_AB)    REFERENCES DIVISION_AB (DIVISION_ID_AB),
    FOREIGN KEY (FIRST_TEAM_ID_AB)  REFERENCES TEAM_AB (TEAM_ID_AB),
    FOREIGN KEY (SECOND_TEAM_ID_AB) REFERENCES TEAM_AB (TEAM_ID_AB)
);

SHOW TABLES;


-- =====================================================================
-- 3. Load sample data
-- =====================================================================

-- Season 8 (Fall 2026) is the current season
INSERT INTO SEASON_AB VALUES
    (1, 'FALL',   2018, '2018-06-13', '2018-09-13', '2018-10-01', '2018-11-25'),
    (2, 'SPRING', 2018, '2018-02-13', '2018-03-13', '2018-04-21', '2018-05-02'),
    (3, 'SUMMER', 2019, '2019-03-13', '2019-04-15', '2019-05-21', '2019-06-30'),
    (4, 'WINTER', 2019, '2019-05-13', '2019-06-16', '2019-07-03', '2019-09-06'),
    (5, 'FALL',   2020, '2020-06-11', '2020-07-31', '2020-08-13', '2020-09-22'),
    (6, 'SPRING', 2020, '2020-10-13', '2020-11-13', '2021-01-21', '2021-03-02'),
    (7, 'WINTER', 2020, '2020-02-13', '2020-04-13', '2020-05-21', '2020-06-18'),
    (8, 'FALL',   2026, '2026-08-03', '2026-09-15', '2026-10-27', '2026-12-16');

-- Divisions 8 (girls) and 9 (boys) belong to the current season
INSERT INTO DIVISION_AB VALUES
    (1,  7, 'GIRLS', 1, '1_7_girls.team@email.com',  '555 1010001', 2),
    (2,  8, 'GIRLS', 1, '2_8_girls.team@email.com',  '555 1010002', 4),
    (3, 10, 'BOYS',  2, '3_10_boys.team@email.com',  '555 1010003', 1),
    (4, 10, 'GIRLS', 2, '4_10_girls.team@email.com', '555 1010004', 4),
    (5, 11, 'BOYS',  1, '5_11_boys.team@email.com',  '555 1010005', 3),
    (6, 11, 'GIRLS', 1, '6_11_girls.team@email.com', '555 1010006', 1),
    (7, 12, 'BOYS',  1, '7_12_boys.team@email.com',  '555 1010007', 3),
    (8, 17, 'GIRLS', 1, '8_17_girls.team@email.com', '555 1010008', 8),
    (9, 17, 'BOYS',  1, '9_17_boys.team@email.com',  '555 1010009', 8);

INSERT INTO CLUB_AB VALUES
    (1, 'Jaguars', 'jaguarclub@email.com', '222 2222222', 'JGR'),
    (2, 'Sharks',  'sharkclub@email.com',  '515 5555555', NULL),
    (3, 'Tigers',  'tigerclub@email.com',  '767 7777777', 'TGR'),
    (4, 'Panther', 'pantherclb@email.com', '121 2212211', 'PTR'),
    (5, 'Falcons', 'falconclub@email.com', '884 8888888', NULL);

INSERT INTO TEAM_AB VALUES
    (1, 2007, 'GIRLS', 'RED',   'redjaguar@email.com',  '444 5555101', 1),
    (2, 2007, 'BOYS',  'BLUE',  'blueshrk@email.com',   '444 5555102', 2),
    (3, 2008, 'GIRLS', 'GREEN', 'greentiger@email.com', '444 5555103', 3),
    (4, 2008, 'BOYS',  'WHITE', 'whtshark@email.com',   '444 5555104', 2),
    (5, 2009, 'GIRLS', 'GREEN', 'grntigers@email.com',  '444 5555105', 3),
    (6, 2009, 'BOYS',  'GOLD',  'gldpanthr@email.com',  '444 5555106', 4),
    (7, 2010, 'GIRLS', 'BLACK', 'blckfalcon@email.com', '444 5555107', 5);

-- Current season: girls teams 1, 3, 5 in division 8; boys teams 2, 4, 6 in division 9
INSERT INTO REGISTRATION_AB VALUES
    ( 1, 3, 1, '2020-01-02'),
    ( 2, 3, 4, '2020-02-12'),
    ( 3, 4, 2, '2020-04-03'),
    ( 4, 4, 6, '2020-03-04'),
    ( 5, 5, 3, '2020-06-14'),
    ( 6, 6, 5, '2020-08-20'),
    ( 7, 6, 4, '2020-09-25'),
    ( 8, 7, 6, '2020-10-30'),
    ( 9, 5, 2, '2020-11-19'),
    (10, 1, 8, '2026-08-11'),
    (11, 3, 8, '2026-08-01'),
    (12, 5, 8, '2026-08-15'),
    (13, 2, 9, '2026-08-13'),
    (14, 4, 9, '2026-08-26'),
    (15, 6, 9, '2026-08-22');

INSERT INTO PERSON_AB VALUES
    ( 1, 'Grace',      'Jane',    'Mcgray',   '2008-02-02', 'P'),
    ( 2, 'Ally',       'Jordina', 'Lopez',    '2007-11-04', 'P'),
    ( 3, 'Sam',        'Burney',  'Stevens',  '2007-07-05', 'P'),
    ( 4, 'Asher',      'Sean',    'Diaz',     '2009-06-06', 'P'),
    ( 5, 'Nora',       'Rose',    'Cruz',     '2009-12-07', 'P'),
    ( 6, 'Luca',       'Noel',    'Iglesias', '2010-10-08', 'P'),
    ( 7, 'Lionel',     NULL,      'Messi',    '1987-06-24', 'C'),
    ( 8, 'Christiano', 'Jr',      'Ronaldo',  '1985-05-02', 'C'),
    ( 9, 'Neymar',     'Leni',    'Junior',   '1992-02-05', 'C'),
    (10, 'Eerling',    NULL,      'Haaland',  '2000-07-21', 'C'),
    (11, 'Kylian',     NULL,      'Mbappe',   '1998-12-20', 'C');

INSERT INTO PLAYER_AB VALUES
    (1, 'fammcray@email.com'),
    (2, 'famlopez@email.com'),
    (3, 'famstevens@email.com'),
    (4, 'famdiaz@email.com'),
    (5, 'famcruz@email.com'),
    (6, 'famigls@email.com');

INSERT INTO COACH_AB VALUES
    ( 7, 2020, '555-111-1107'),
    ( 8, 2020, '555-111-1108'),
    ( 9, 2013, '555-111-1109'),
    (10, 2014, '555-111-1110'),
    (11, 2015, '555-111-1111');

INSERT INTO PLAYER_REGISTRATION_AB VALUES
    ( 1, 1, 3, 6,  7),
    ( 2, 2, 5, 6, 35),
    ( 3, 3, 6, 6, 12),
    ( 4, 4, 5, 5, 35),
    ( 5, 5, 1, 5, 20),
    ( 6, 6, 4, 5, 25),
    ( 7, 1, 2, 5, 21),
    ( 8, 1, 3, 8,  7),
    ( 9, 2, 5, 8, 11),
    (10, 3, 6, 8, 14),
    (11, 4, 2, 8,  9),
    (12, 5, 1, 8, 18),
    (13, 6, 4, 8, 19);

-- Coach 8 coaches two teams in Fall 2026 (team 3 = #1, team 4 = #2)
INSERT INTO COACH_ASSIGNMENT_AB VALUES
    ( 1,  7, 2, 6, 1, '2020-01-03'),
    ( 2,  8, 3, 5, 1, '2020-02-02'),
    ( 3,  8, 4, 4, 1, '2020-07-03'),
    ( 4,  9, 1, 6, 1, '2020-08-21'),
    ( 5, 10, 6, 7, 1, '2020-10-03'),
    ( 6, 11, 5, 7, 1, '2020-11-11'),
    ( 7,  9, 4, 7, 1, '2020-12-24'),
    ( 8,  7, 2, 8, 1, '2026-08-03'),
    ( 9,  8, 3, 8, 1, '2026-08-02'),
    (10,  8, 4, 8, 2, '2026-08-03'),
    (11,  9, 1, 8, 1, '2026-08-24'),
    (12, 10, 6, 8, 1, '2026-08-13'),
    (13, 11, 5, 8, 1, '2026-08-28');

-- Current season round robin: every team plays each team in its division once
INSERT INTO GAME_AB VALUES
    ('G0000001', '2026-10-31', '14:00', 'Springfield', 8, 1, 3),
    ('G0000002', '2026-11-07', '15:00', 'Alexandria',  8, 3, 5),
    ('G0000003', '2026-11-14', '13:00', 'Springfield', 8, 5, 1),
    ('G0000004', '2026-10-31', '16:00', 'Fairfax',     9, 2, 4),
    ('G0000005', '2026-11-07', '16:00', 'Chantilly',   9, 4, 6),
    ('G0000006', '2026-11-14', '17:00', 'Fairfax',     9, 6, 2);


-- =====================================================================
-- 4. Reporting queries
-- =====================================================================

-- Q1: Number of games in each city (alphabetical)
SELECT G.GAME_CITY_AB AS "City",
       COUNT(*)       AS "Total Games"
FROM GAME_AB G
GROUP BY G.GAME_CITY_AB
ORDER BY G.GAME_CITY_AB;

-- Q2: Number of coaches each club has hired (alphabetical, clubs with none show 0)
SELECT C.CLUB_NAME_AB                  AS "Club Name",
       COUNT(DISTINCT CA.COACH_ID_AB)  AS "Coaches Hired"
FROM CLUB_AB C
LEFT JOIN TEAM_AB T              ON T.CLUB_ID_AB  = C.CLUB_ID_AB
LEFT JOIN COACH_ASSIGNMENT_AB CA ON CA.TEAM_ID_AB = T.TEAM_ID_AB
GROUP BY C.CLUB_ID_AB
ORDER BY C.CLUB_NAME_AB;

-- Q3: Number of clubs in each division of the current season (Fall 2026)
SELECT D.DIVISION_ID_AB               AS "Division ID",
       D.DIVISION_SEX_AB              AS "Division",
       COUNT(DISTINCT T.CLUB_ID_AB)   AS "Number of Clubs"
FROM DIVISION_AB D
JOIN SEASON_AB S          ON S.SEASON_ID_AB   = D.SEASON_ID_AB
LEFT JOIN REGISTRATION_AB R ON R.DIVISION_ID_AB = D.DIVISION_ID_AB
LEFT JOIN TEAM_AB T         ON T.TEAM_ID_AB     = R.TEAM_ID_AB
WHERE S.SEASON_NAME_AB = 'FALL' AND S.SEASON_YEAR_AB = 2026
GROUP BY D.DIVISION_ID_AB
ORDER BY D.DIVISION_ID_AB;

-- Q4: Number of players each coach has coached (alphabetical by last name)
--     A player counts only if they were on the coach's team in the same season.
SELECT CONCAT(P.FIRST_NAME_AB, ' ', P.LAST_NAME_AB)  AS "Coach",
       COUNT(DISTINCT PR.PLAYER_ID_AB)               AS "Number of Players"
FROM COACH_AB CO
JOIN PERSON_AB P                    ON P.PERSON_ID_AB = CO.COACH_ID_AB
LEFT JOIN COACH_ASSIGNMENT_AB CA    ON CA.COACH_ID_AB = CO.COACH_ID_AB
LEFT JOIN PLAYER_REGISTRATION_AB PR ON PR.TEAM_ID_AB  = CA.TEAM_ID_AB
                                   AND PR.SEASON_ID_AB = CA.SEASON_ID_AB
GROUP BY CO.COACH_ID_AB
ORDER BY P.LAST_NAME_AB, P.FIRST_NAME_AB;
