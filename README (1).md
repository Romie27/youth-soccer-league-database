# Youth Soccer League Database

A relational database for a youth soccer league, designed in **MySQL Workbench** and built with **MySQL**. It tracks seasons, divisions, clubs, teams, players, coaches, team registrations and game schedules.

I built it in stages as a course project for IT 214 (Database Fundamentals). Each stage extended the model and added new requirements.

![ERD](erd.png)

## Files

| File | Description |
|---|---|
| `soccer_league.sql` | Creates the database and tables, loads sample data, and runs the reporting queries |
| `soccer_league.mwb` | MySQL Workbench model with the ERD |
| `erd.png` | Picture of the ERD |

## Tables

| Table | What it stores |
|---|---|
| `SEASON_AB` | Seasons (fall, spring, summer, winter) with registration and play dates |
| `DIVISION_AB` | Age and sex divisions within a season |
| `CLUB_AB` | Soccer clubs and their contact information |
| `TEAM_AB` | Teams, each belonging to one club |
| `REGISTRATION_AB` | Which teams are registered in which divisions |
| `PERSON_AB` | Shared personal details for players and coaches |
| `PLAYER_AB` | Players (a subtype of person) |
| `COACH_AB` | Coaches (a subtype of person) |
| `PLAYER_REGISTRATION_AB` | Which team a player is on in a season, with jersey number |
| `COACH_ASSIGNMENT_AB` | Which teams a coach is hired for in a season |
| `GAME_AB` | Scheduled games between two teams in the same division |

The `_AB` suffix on every name is the naming convention the course required.

## Business rules the database enforces

The schema itself stops invalid data from being entered:

- **A player can be on only one team per season.** A UNIQUE key on player + season.
- **A team has only one coach per season.** A UNIQUE key on team + season.
- **A coach can coach at most two teams per season.** Each assignment is numbered 1 or 2 (a CHECK rule), and a UNIQUE key on coach + season + number blocks a third team.
- **Two teams play each other only once in a division.** A UNIQUE key on division + first team + second team. A division belongs to one season, so this means once per season.
- **A team registers in a division only once.** A UNIQUE key on team + division.
- **Every record points to real data.** Foreign keys connect teams to clubs, registrations to teams and divisions, games to divisions and teams, and so on.

## Sample queries

The script ends with four reporting queries:

1. Number of games played in each city, in alphabetical order
2. Number of coaches each club has hired, in alphabetical order (clubs with none show 0)
3. Number of clubs in each division of the current season
4. Number of players each coach has coached, in alphabetical order by coach

They use `LEFT JOIN`, `GROUP BY`, `COUNT(DISTINCT ...)` and `CONCAT_WS`.

## How to run it

1. Install [MySQL](https://dev.mysql.com/downloads/) and [MySQL Workbench](https://dev.mysql.com/downloads/workbench/). The CHECK rule needs MySQL 8.0.16 or later.
2. Open `soccer_league.sql` in MySQL Workbench.
3. Run the whole script (the lightning-bolt button).

The script drops and recreates the `SOCCER_LEAGUE_AB` database, so it can be run as many times as you like.

## Skills used

Relational database design · ER modeling · Normalization · SQL (DDL and DML) · Joins and aggregate queries · MySQL Workbench
