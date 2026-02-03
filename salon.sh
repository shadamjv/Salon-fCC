#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --tuples-only -c"

MAIN_MENU(){
  DISPLAY_SERVICES=$($PSQL "SELECT * FROM  SERVICES")
  echo "$DISPLAY_SERVICES" | while read SERVICE_ID BAR NAME
  do
    if [[ $SERVICE_ID = [0-9] ]]
    then
      echo "$SERVICE_ID) $NAME"
    fi
  done
}

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU
read SERVICE_ID_SELECTED
SERVICE_AVAILABLE=$($PSQL "SELECT service_id FROM services WHERE service_id=$SERVICE_ID_SELECTED")

while [[ -z $SERVICE_AVAILABLE ]]
do
  echo -e '\nI could not find that service. What would you like today?'
  MAIN_MENU
  read SERVICE_ID_SELECTED
  SERVICE_AVAILABLE=$($PSQL "SELECT service_id FROM services WHERE service_id=$SERVICE_ID_SELECTED")
done

echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE

PHONE_AVAILABLE=$($PSQL "SELECT * FROM customers WHERE phone='$CUSTOMER_PHONE'")
if [[ -z $PHONE_AVAILABLE ]]
then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  INSERT_CUSTOMERS=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
else
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
fi

TRIM_CUST_NAME=$(echo $CUSTOMER_NAME | sed 's/ //g')
echo -e "\nWhat time would you like your cut, $TRIM_CUST_NAME?"
read SERVICE_TIME

CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE name='$TRIM_CUST_NAME'")
INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
echo -e "\nI have put you down for a cut at $SERVICE_TIME, $TRIM_CUST_NAME."