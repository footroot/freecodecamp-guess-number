#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read -r username

escaped_username=$(printf '%s' "$username" | sed "s/'/''/g")
user_exists=$($PSQL "SELECT COUNT(*) FROM users WHERE username = '$escaped_username'")

if [[ "$user_exists" -eq 0 ]]; then
  echo "Welcome, $username! It looks like this is your first time here."
else
  games_played=$($PSQL "SELECT COUNT(*) FROM games WHERE username = '$escaped_username'")
  best_game=$($PSQL "SELECT MIN(number_of_guesses) FROM games WHERE username = '$escaped_username'")
  echo "Welcome back, $username! You have played $games_played games, and your best game took $best_game guesses."
fi

secret_number=$(( RANDOM % 1000 + 1 ))
guesses=0

echo "Guess the secret number between 1 and 1000:"
read -r guess

while [[ "$guess" != "$secret_number" ]]; do
  if [[ ! "$guess" =~ ^-?[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
  else
    ((guesses++))
    if (( guess > secret_number )); then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
  read -r guess
done

((guesses++))
echo "You guessed it in $guesses tries. The secret number was $secret_number. Nice job!"

if [[ "$user_exists" -eq 0 ]]; then
  $PSQL "INSERT INTO users (username) VALUES ('$escaped_username')" > /dev/null
fi

$PSQL "INSERT INTO games (username, number_of_guesses) VALUES ('$escaped_username', $guesses)" > /dev/null
EOF

chmod +x number_guess.sh
