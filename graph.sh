#!/bin/bash

# Configuration
DB_USER="root"
DB_NAME="bitcoin_tracker"
OUTPUT_DIR="graphs"

# Create output dir
mkdir -p "$OUTPUT_DIR"

echo "=== Bitcoin Graph Generator ==="
echo "Database: $DB_NAME"
echo "Output: $OUTPUT_DIR"
echo ""

# Export
echo "Exporting price data"
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    timestamp,
    value
FROM bitcoin_prices 
ORDER BY timestamp
INTO OUTFILE '/tmp/bitcoin_prices.csv'
FIELDS TERMINATED BY ','
ENCLOSED BY '\"'
LINES TERMINATED BY '\n';
" 2>/dev/null || echo "Using alternative export method"

# Failsafe
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -B -e "
SELECT 
    timestamp,
    value
FROM bitcoin_prices 
ORDER BY timestamp;
" | tr '\t' ',' > "$OUTPUT_DIR/bitcoin_prices.csv"

# Plot
echo "Creating graph"
cat > "$OUTPUT_DIR/simple_graph.gnu" << 'EOF'
# Simple Bitcoin Price Graph
set terminal png size 800,400
set output 'graphs/bitcoin_price.png'
set title 'Bitcoin Price Over Time'
set xlabel 'Time'
set ylabel 'Price (USD)'
set grid
set datafile separator ","
set xdata time
set timefmt "%Y-%m-%d %H:%M:%S"
set format x "%m/%d\n%H:%M"

# Plot the data
plot 'graphs/bitcoin_prices.csv' using 1:2 with lines title 'Price'
EOF

if command -v gnuplot > /dev/null; then
    gnuplot "$OUTPUT_DIR/simple_graph.gnu"
    echo "Graph created: $OUTPUT_DIR/bitcoin_price.png"
else
    echo "ERROR: gnuplot is not installed"
    echo "Install it with:"
    echo "  Ubuntu/Debian: sudo apt install gnuplot"
    echo "  macOS: brew install gnuplot"
    echo "  Windows: Download from http://www.gnuplot.info"
    exit 1
fi

# 4. Statistics
echo ""
echo "=== Price Statistics ==="
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COUNT(*) as 'Total Records',
    MIN(value) as 'Lowest Price',
    MAX(value) as 'Highest Price',
    AVG(value) as 'Average Price'
FROM bitcoin_prices;
" 2>/dev/null || echo "Could not generate statistics"

echo ""
echo "Done! Open $OUTPUT_DIR/bitcoin_price.png to view the graph."