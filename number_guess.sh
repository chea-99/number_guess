#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -q -c"

echo "Enter your username:"
IFS= read -r USERNAME || exit 0

SQL_USERNAME=${USERNAME//\'/\'\'}

USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$SQL_USERNAME'")

if [[ -z $USER_ID ]]
then
    USER_ID=$($PSQL "INSERT INTO users(username) VALUES('$SQL_USERNAME') RETURNING user_id")

    echo "Welcome, $USERNAME! It looks like this is your first time here."
else
    GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID")

    BEST_GAME=$($PSQL "SELECT COALESCE(MIN(guesses), 0) FROM games WHERE user_id=$USER_ID")

    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"

while true
do
    IFS= read -r GUESS || exit 0

    NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))

    if ! [[ $GUESS =~ ^[+-]?[0-9]+$ ]]
    then
        echo "That is not an integer, guess again:"
        continue
    fi

    DIGITS=${GUESS#[+-]}

    while [[ $DIGITS == 0* && ${#DIGITS} -gt 1 ]]
    do
        DIGITS=${DIGITS#0}
    done

    if [[ $GUESS == -* ]]
    then
        echo "It's higher than that, guess again:"
    elif [[ ${#DIGITS} -gt 4 ]]
    then
        echo "It's lower than that, guess again:"
    elif (( DIGITS > SECRET_NUMBER ))
    then
        echo "It's lower than that, guess again:"
    elif (( DIGITS < SECRET_NUMBER ))
    then
        echo "It's higher than that, guess again:"
    else
        break
    fi
done

$PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $NUMBER_OF_GUESSES)"

echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"