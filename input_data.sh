#!/bin/bash

# input_data.sh

DB_USER="root"
DB_NAME="bitcoin_tracker"
API_KEY="69a95b8369a7ec012b2670fa422f5adebdf5b3662570fe6a52f446cb029c1161"
API_URL="https://data-api.coindesk.com/index/cc/v1/latest/tick?market=ccix&instruments=BTC-USD&api_key=$API_KEY"
LOG_FILE="data_collection.log"
DATA_FILE="temp_data.json"

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
    echo -e "$2$1${NC}"
}

# Function to fetch data from API
fetch_data() {
    log_message "Fetching data from CoinDesk API" "$YELLOW"
    
    # Get data
    curl -s -o "$DATA_FILE" "$API_URL"
    
    if [ $? -ne 0 ]; then
        log_message "Failed to fetch data from API" "$RED"
        return 1
    fi
    
    # Check response data
    if ! grep -q "VALUE" "$DATA_FILE"; then
        log_message "API response doesn't contain expected data" "$RED"
        return 1
    fi
    
    log_message "Data fetched successfully" "$GREEN"
    return 0
}

parse_data() {
    local json_file="$1"
    
    if command -v jq &> /dev/null; then
        VALUE=$(jq '.Data."BTC-USD".VALUE' "$json_file")
        VALUE_FLAG=$(jq -r '.Data."BTC-USD".VALUE_FLAG' "$json_file")
        LAST_UPDATE_QUANTITY=$(jq '.Data."BTC-USD".LAST_UPDATE_QUANTITY' "$json_file")
        LAST_UPDATE_QUOTE_QUANTITY=$(jq '.Data."BTC-USD".LAST_UPDATE_QUOTE_QUANTITY' "$json_file")
        CURRENT_HOUR_OPEN=$(jq '.Data."BTC-USD".CURRENT_HOUR_OPEN' "$json_file")
        CURRENT_HOUR_HIGH=$(jq '.Data."BTC-USD".CURRENT_HOUR_HIGH' "$json_file")
        CURRENT_HOUR_LOW=$(jq '.Data."BTC-USD".CURRENT_HOUR_LOW' "$json_file")
        CURRENT_HOUR_CHANGE_PERCENTAGE=$(jq '.Data."BTC-USD".CURRENT_HOUR_CHANGE_PERCENTAGE' "$json_file")
        CURRENT_DAY_OPEN=$(jq '.Data."BTC-USD".CURRENT_DAY_OPEN' "$json_file")
        CURRENT_DAY_HIGH=$(jq '.Data."BTC-USD".CURRENT_DAY_HIGH' "$json_file")
        CURRENT_DAY_LOW=$(jq '.Data."BTC-USD".CURRENT_DAY_LOW' "$json_file")
        CURRENT_DAY_CHANGE_PERCENTAGE=$(jq '.Data."BTC-USD".CURRENT_DAY_CHANGE_PERCENTAGE' "$json_file")
        MOVING_24_HOUR_HIGH=$(jq '.Data."BTC-USD".MOVING_24_HOUR_HIGH' "$json_file")
        MOVING_24_HOUR_LOW=$(jq '.Data."BTC-USD".MOVING_24_HOUR_LOW' "$json_file")
        MOVING_24_HOUR_CHANGE_PERCENTAGE=$(jq '.Data."BTC-USD".MOVING_24_HOUR_CHANGE_PERCENTAGE' "$json_file")
        JSON_RESPONSE=$(jq -c '.' "$json_file")
    else
        # Failsafe (Error handling)
        log_message "jq not found, using basic parsing" "$YELLOW"
        VALUE=$(grep -o '"VALUE":[0-9]*\.[0-9]*' "$json_file" | head -1 | cut -d':' -f2)
        VALUE_FLAG=$(grep -o '"VALUE_FLAG":"[A-Z]*"' "$json_file" | cut -d'"' -f4)
        JSON_RESPONSE=$(cat "$json_file" | tr -d '\n')
    fi
    
    log_message "Parsed Bitcoin value: \$$VALUE" "$GREEN"
}

# Input data
insert_into_database() {
    log_message "Inserting data into MySQL database" "$YELLOW"
    
    SQL="INSERT INTO bitcoin_prices (
        value, value_flag, last_update_quantity, last_update_quote_quantity,
        current_hour_open, current_hour_high, current_hour_low, current_hour_change_percentage,
        current_day_open, current_day_high, current_day_low, current_day_change_percentage,
        moving_24_hour_high, moving_24_hour_low, moving_24_hour_change_percentage,
        api_response
    ) VALUES (
        $VALUE, '$VALUE_FLAG', $LAST_UPDATE_QUANTITY, $LAST_UPDATE_QUOTE_QUANTITY,
        $CURRENT_HOUR_OPEN, $CURRENT_HOUR_HIGH, $CURRENT_HOUR_LOW, $CURRENT_HOUR_CHANGE_PERCENTAGE,
        $CURRENT_DAY_OPEN, $CURRENT_DAY_HIGH, $CURRENT_DAY_LOW, $CURRENT_DAY_CHANGE_PERCENTAGE,
        $MOVING_24_HOUR_HIGH, $MOVING_24_HOUR_LOW, $MOVING_24_HOUR_CHANGE_PERCENTAGE,
        '$JSON_RESPONSE'
    );"
    
    mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "$SQL"
    
    if [ $? -eq 0 ]; then
        log_message "Data inserted successfully into database" "$GREEN"
    else
        log_message "Failed to insert data into database" "$RED"
    fi
}

update_metrics() {
    log_message "Updating price metrics" "$YELLOW"
    
    SQL="
    INSERT INTO price_metrics (date, hour, avg_price, min_price, max_price, volume)
    SELECT 
        DATE(timestamp) as date,
        HOUR(timestamp) as hour,
        ROUND(AVG(value), 2) as avg_price,
        ROUND(MIN(value), 2) as min_price,
        ROUND(MAX(value), 2) as max_price,
        ROUND(SUM(last_update_quantity), 8) as volume
    FROM bitcoin_prices 
    WHERE timestamp >= DATE_SUB(NOW(), INTERVAL 1 HOUR)
    GROUP BY DATE(timestamp), HOUR(timestamp)
    ON DUPLICATE KEY UPDATE
        avg_price = VALUES(avg_price),
        min_price = VALUES(min_price),
        max_price = VALUES(max_price),
        volume = VALUES(volume);
    "
    
    mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "$SQL"
}

main() {
    log_message "=== Starting Bitcoin Data Collection ==="
    
    if ! fetch_data; then
        log_message "Data collection failed"
        exit 1
    fi
    
    parse_data "$DATA_FILE"
    
    insert_into_database
    
    update_metrics
    
    rm -f "$DATA_FILE"
    
    log_message "=== Data Collection Completed ==="
}

main