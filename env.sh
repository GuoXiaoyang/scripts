#!/bin/bash

# A simple script to manage environment variables

# Usage:
# source env.sh
# load_env
# set_env KEY VALUE
# unset_env KEY
# list_env

# Function to load environment variables from .env file
load_env() {
  if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
    echo "Loaded environment variables from .env"
  else
    echo ".env file not found"
  fi
}

# Function to set an environment variable
set_env() {
  export "$1"="$2"
  echo "Set $1 to $2"
}

# Function to unset an environment variable
unset_env() {
  unset "$1"
  echo "Unset $1"
}

# Function to list all environment variables
list_env() {
  printenv
}
