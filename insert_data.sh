#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

echo $($PSQL "TRUNCATE TABLE games, teams")

${PSQL%-c} <<EOF
BEGIN;

CREATE TEMP TABLE staging_games (
  year INT,
  round VARCHAR,
  winner VARCHAR,
  opponent VARCHAR,
  winner_goals INT,
  opponent_goals INT
 ) ON COMMIT DROP;

\copy staging_games FROM 'games.csv' WITH (FORMAT csv, HEADER true)

INSERT INTO teams(name)
SELECT winner FROM staging_games
UNION
SELECT opponent FROM staging_games;

INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals)
SELECT
  s.year,
  s.round,
  w.team_id,
  o.team_id,
  s.winner_goals,
  s.opponent_goals
FROM staging_games s
JOIN teams w ON s.winner = w.name
JOIN teams o ON s.opponent = o.name;

COMMIT;
EOF

