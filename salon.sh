#!/bin/bash

# I put comments everywhere because that's how I keep organized and learn better.

# Connect to PostgreSQL database; --tuples-only removes headers and footers
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

# Welcome banner
echo -e "\n~~~~~ Salon Appointment Scheduler ~~~~~\n"

MAIN_MENU() {
  # Display optional message before menu
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  echo -e "Welcome to Haku's Salon! How can we help you today?\n"

  # Query available services
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")

  # Display services as a numbered list
  echo "$SERVICES" | while read SERVICE_ID BAR SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  # Read user service selection
  read SERVICE_ID_SELECTED

  # Validate selected service
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  if [[ -z $SERVICE_NAME ]]
  then
    # Retry menu if service is invalid
    MAIN_MENU "I could not find that service. What would you like today?"
    return
  else
    # Clean service name of spaces
    SERVICE_NAME_CLEAN=$(echo $SERVICE_NAME | sed 's/^ *//;s/ *$//')

    # Confirm selection
    echo -e "\nYou chose: $SERVICE_NAME_CLEAN"
  fi

  # Ask for customer phone number
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE

  # Search for existing customer by phone
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  # If not found, ask for name and insert new customer
  if [[ -z $CUSTOMER_NAME ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME

    # Clean input name
    CUSTOMER_NAME_CLEAN=$(echo $CUSTOMER_NAME | sed 's/^ *//;s/ *$//')

    # Insert new customer
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME_CLEAN')")
  else
    # Clean existing name
    CUSTOMER_NAME_CLEAN=$(echo $CUSTOMER_NAME | sed 's/^ *//;s/ *$//')
  fi

  # Get customer_id and clean it
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  CUSTOMER_ID=$(echo $CUSTOMER_ID | sed 's/^ *//;s/ *$//')

  # Ask for appointment time
  echo -e "\nWhat time would you like your appointment, $CUSTOMER_NAME_CLEAN?"
  read SERVICE_TIME

  # Insert appointment record
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  # Confirm appointment to customer
  echo -e "\nI have put you down for a $SERVICE_NAME_CLEAN at $SERVICE_TIME, $CUSTOMER_NAME_CLEAN."
  return
}

# Start the script
MAIN_MENU

# Exit script successfully
exit 0
