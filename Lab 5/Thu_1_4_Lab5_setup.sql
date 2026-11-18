-- CMPS202 - Lab 5 - Thu_1_4: Football League System
-- Run this script to create the Lab5_Football database, its tables, and the initial data.

-- ===== Create database =====
IF DB_ID('Lab5_Football') IS NULL
    CREATE DATABASE Lab5_Football;
GO

USE Lab5_Football;
GO

-- ===== Create tables =====
DROP TABLE IF EXISTS Players;
DROP TABLE IF EXISTS Teams;
DROP TABLE IF EXISTS Stadiums;

CREATE TABLE Stadiums (
    stadium_id   INT PRIMARY KEY,
    stadium_name VARCHAR(100) NOT NULL,
    city         VARCHAR(50)  NOT NULL
);

CREATE TABLE Teams (
    team_id    INT PRIMARY KEY,
    team_name  VARCHAR(50) NOT NULL,
    stadium_id INT         NOT NULL,
    FOREIGN KEY (stadium_id) REFERENCES Stadiums(stadium_id)
);

CREATE TABLE Players (
    player_id INT PRIMARY KEY,
    name      VARCHAR(50) NOT NULL,
    position  VARCHAR(20) NOT NULL,   -- 'Goalkeeper', 'Defender', 'Midfielder' or 'Forward'
    goals     INT         NOT NULL,
    team_id   INT         NOT NULL,
    FOREIGN KEY (team_id) REFERENCES Teams(team_id)
);

-- ===== Initial data =====
INSERT INTO Stadiums VALUES (1, 'Cairo International Stadium', 'Cairo');
INSERT INTO Stadiums VALUES (2, 'Borg El Arab Stadium',        'Alexandria');
INSERT INTO Stadiums VALUES (3, 'Al Salam Stadium',            'Cairo');
INSERT INTO Stadiums VALUES (4, 'Suez Stadium',                'Suez');
INSERT INTO Stadiums VALUES (5, 'Petro Sport Stadium',         'Cairo');

INSERT INTO Teams VALUES (1, 'Nile Eagles',      1);
INSERT INTO Teams VALUES (2, 'Delta Lions',      2);
INSERT INTO Teams VALUES (3, 'Canal Sharks',     4);
INSERT INTO Teams VALUES (4, 'Pyramids Falcons', 3);
INSERT INTO Teams VALUES (5, 'Sinai Wolves',     5);

INSERT INTO Players VALUES (1, 'Mostafa Ali',  'Forward',    7, 1);
INSERT INTO Players VALUES (2, 'Khaled Emad',  'Midfielder', 2, 1);
INSERT INTO Players VALUES (3, 'Ibrahim Saad', 'Goalkeeper', 0, 2);
INSERT INTO Players VALUES (4, 'Ayman Gamal',  'Defender',   1, 2);
INSERT INTO Players VALUES (5, 'Tamer Fawzy',  'Forward',    4, 3);
