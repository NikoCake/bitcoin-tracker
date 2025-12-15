#!/bin/bash

# crontab_setup.sh

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_SCRIPT="$SCRIPT_DIR/input_data.sh"
GRAPH_SCRIPT="$SCRIPT_DIR/graph.sh"
LOG_DIR="$SCRIPT_DIR/logs"
BACKUP_DIR="$SCRIPT_DIR/backups"

mkdir -p "$LOG_DIR"
mkdir -p "$BACKUP_DIR"

# Display
show_crontab() {
    echo -e "${YELLOW}Current crontab:${NC}"
    echo "----------------------------------------"
    crontab -l 2>/dev/null || echo "No crontab for current user"
    echo "----------------------------------------"
}

setup_crontab() {
    echo -e "${GREEN}Setting up crontab${NC}"
    
    # Backup
    BACKUP_FILE="$BACKUP_DIR/crontab_backup_$(date +%Y%m%d_%H%M%S).bak"
    crontab -l > "$BACKUP_FILE" 2>/dev/null
    echo -e "${YELLOW}Backup saved: $BACKUP_FILE${NC}"
    
    crontab -l 2>/dev/null | grep -v "bitcoin_tracker" | crontab -
    
    echo -e "${BLUE}Adding crontab task${NC}"
    
    # Every 30 mins
    (crontab -l 2>/dev/null; echo "# Bitcoin Tracker - Collect data every 30 minutes") | crontab -
    (crontab -l 2>/dev/null; echo "*/30 * * * * $DATA_SCRIPT >> $LOG_DIR/data_collection.log 2>&1") | crontab -
    
    # Every 6 hrs
    (crontab -l 2>/dev/null; echo "# Bitcoin Tracker - Generate graphs every 6 hours") | crontab -
    (crontab -l 2>/dev/null; echo "0 */6 * * * $GRAPH_SCRIPT >> $LOG_DIR/graph_generation.log 2>&1") | crontab -
    
    # Everytime at 2am
    (crontab -l 2>/dev/null; echo "# Bitcoin Tracker - Daily database backup") | crontab -
    (crontab -l 2>/dev/null; echo "0 2 * * * mysqldump -u your_username -pyour_password bitcoin_tracker > $BACKUP_DIR/bitcoin_db_$(date +\%Y\%m\%d).sql") | crontab -
    
    echo -e "${GREEN}✓ Basic crontab setup complete!${NC}"
}

# Test
test_setup() {
    echo -e "${YELLOW}Testing${NC}"
    
    # Test data
    echo -e "${BLUE}1. Testing data collection script${NC}"
    if [ -f "$DATA_SCRIPT" ]; then
        chmod +x "$DATA_SCRIPT"
        echo -e "Running: $DATA_SCRIPT"
        "$DATA_SCRIPT" --test 2>&1 | head -20
    else
        echo -e "${RED}✗ Data script not found: $DATA_SCRIPT${NC}"
    fi
    
    # Test graph
    echo -e "${BLUE}2. Testing graph generation script${NC}"
    if [ -f "$GRAPH_SCRIPT" ]; then
        chmod +x "$GRAPH_SCRIPT"
        echo -e "Running: $GRAPH_SCRIPT"
        "$GRAPH_SCRIPT" --test 2>&1 | head -20
    else
        echo -e "${RED}✗ Graph script not found: $GRAPH_SCRIPT${NC}"
    fi
    
    # Test MySQL
    echo -e "${BLUE}3. Testing MySQL connection${NC}"
    if mysql -u your_username -pyour_password -e "USE bitcoin_tracker; SELECT 'Connection successful' as status;" 2>/dev/null; then
        echo -e "${GREEN}✓ MySQL connection successful${NC}"
    else
        echo -e "${RED}✗ MySQL connection failed${NC}"
    fi
}

# Function to create a simple test script
create_test_script() {
    echo -e "${YELLOW}Creating test script${NC}"
    
    TEST_SCRIPT="$SCRIPT_DIR/test_all.sh"
    cat > "$TEST_SCRIPT" << 'EOF'
#!/bin/bash
echo "=== Bitcoin Tracker Test ==="
echo "1. Testing API connection"
curl -s "https://data-api.coindesk.com/index/cc/v1/latest/tick?market=ccix&instruments=BTC-USD&api_key=69a95b8369a7ec012b2670fa422f5adebdf5b3662570fe6a52f446cb029c1161" | jq '.Data."BTC-USD".VALUE' | head -1
echo "2. Testing database"
mysql -u your_username -pyour_password bitcoin_tracker -e "SELECT COUNT(*) as records FROM bitcoin_prices;" 2>/dev/null
echo "3. Testing GNUplot"
gnuplot --version
echo "=== Test Complete ==="
EOF
    
    chmod +x "$TEST_SCRIPT"
    echo -e "${GREEN}✓ Test script created: $TEST_SCRIPT${NC}"
}

# Main menu
main_menu() {
    while true; do
        echo ""
        echo -e "${BLUE}=== Bitcoin Tracker Crontab Setup ===${NC}"
        echo "1. Show current crontab"
        echo "2. Setup basic crontab (recommended)"
        echo "3. Setup advanced crontab"
        echo "4. Remove all Bitcoin tracker jobs"
        echo "5. Test current setup"
        echo "6. Install dependencies"
        echo "7. Create test script"
        echo "8. View logs directory"
        echo "9. Exit"
        echo ""
        
        read -p "Select an option (1-9): " choice
        
        case $choice in
            1)
                show_crontab
                ;;
            2)
                setup_crontab
                show_crontab
                ;;
            3)
                setup_advanced_crontab
                show_crontab
                ;;
            4)
                echo -e "${YELLOW}Removing Bitcoin tracker jobs${NC}"
                crontab -l 2>/dev/null | grep -v "bitcoin_tracker" | crontab -
                echo -e "${GREEN}✓ All Bitcoin tracker jobs removed${NC}"
                show_crontab
                ;;
            5)
                test_setup
                ;;
            6)
                install_dependencies
                ;;
            7)
                create_test_script
                ;;
            8)
                echo -e "${YELLOW}Logs directory: $LOG_DIR${NC}"
                ls -la "$LOG_DIR"
                ;;
            9)
                echo -e "${GREEN}Exiting. Goodbye!${NC}"
                echo ""
                echo -e "${YELLOW}Summary:${NC}"
                echo "Scripts directory: $SCRIPT_DIR"
                echo "Logs directory: $LOG_DIR"
                echo "Backups directory: $BACKUP_DIR"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid option. Please try again.${NC}"
                ;;
        esac
        
        echo ""
        read -p "Press Enter to continue"
    done
}

# Check
if [ -t 0 ]; then
    echo -e "${BLUE}Bitcoin Tracker Automation Setup${NC}"
    echo "This script will help you setup automated Bitcoin price tracking."
    echo ""
    
    if [ ! -f "$DATA_SCRIPT" ]; then
        echo -e "${YELLOW}Warning: input_data.sh not found in $SCRIPT_DIR${NC}"
        echo "Please make sure all scripts are in the same directory."
    fi
    
    if [ ! -f "$GRAPH_SCRIPT" ]; then
        echo -e "${YELLOW}Warning: graph.sh not found in $SCRIPT_DIR${NC}"
    fi
    
    main_menu
else

    setup_crontab
fi