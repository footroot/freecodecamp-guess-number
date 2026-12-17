#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read -r username

escaped_username=$(printf '%s' "$username" | sed "s/'/''/g")
user_exists=$($PSQL "SELECT COUNT(*) FROM users WHERE username = '$escaped_username'")

