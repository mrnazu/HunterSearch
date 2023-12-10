#!/bin/bash

# File paths
API_KEY_FILE="api_key.txt"
LOG_FILE="recon_log.txt"

# Function to display script usage
usage() {
    echo "Usage: $0 -q <query1> [-q <query2> ...] [-h]"
    echo "Example: $0 -q 'domain:example.com && ip.country==\"US\"' -q 'ip.port==\"443\"'"
    exit 1
}

# Function to log messages
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

# Function to URL encode the query using Python
urlencode() {
    python3 -c "import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=''))" "$1"
}

# Automated Start and End Times
START_TIME=$(date -d "7 days ago" +%Y-%m-%d)
END_TIME=$(date +%Y-%m-%d)

# Check if the API key file exists
if [ ! -f "$API_KEY_FILE" ]; then
    echo "Error: API key file '$API_KEY_FILE' not found. Please create the file and add your API key."
    exit 1
fi

# Read API key from the file
API_KEY=$(cat "$API_KEY_FILE")

# Check if the API key is not empty
if [ -z "$API_KEY" ]; then
    echo "Error: API key is empty. Please add your API key to '$API_KEY_FILE'."
    exit 1
fi

# Extract options from command-line arguments
QUERIES=()
while getopts ":q:h" opt; do
    case $opt in
        q)
            QUERIES+=("$OPTARG")
            ;;
        h)
            usage
            ;;
        \?)
            echo "Invalid option: -$OPTARG"
            usage
            ;;
        :)
            echo "Option -$OPTARG requires an argument."
            usage
            ;;
    esac
done

# Validate at least one query is provided
if [ ${#QUERIES[@]} -eq 0 ]; then
    echo "Error: Please provide at least one query."
    usage
fi

# Validate start and end times
if [ -z "$START_TIME" ] || [ -z "$END_TIME" ]; then
    echo "Error: Failed to determine start and end times. Please check your system date settings."
    exit 1
fi

# Log the start time and queries
log "Start Time: $START_TIME"
log "Queries:"
for query in "${QUERIES[@]}"; do
    log "- $query"
done

# Iterate through queries
for QUERY in "${QUERIES[@]}"; do
    # Encode the query for URL using Python
    ENCODED_QUERY=$(urlencode "$QUERY")

    # API request
    API_URL="https://api.hunter.how/search?api-key=$API_KEY&query=$ENCODED_QUERY&start_time=$START_TIME&end_time=$END_TIME"
    RESPONSE=$(curl -k -s -X GET "$API_URL")

    # Check if the request was successful (HTTP status code 200)
    if [[ "$(echo "$RESPONSE" | jq -r '.code')" == "200" ]]; then
        echo "API request successful for query: $QUERY"

        # Extract and display information
        TOTAL_RESULTS=$(echo "$RESPONSE" | jq -r '.data.total')
        echo "Total Results: $TOTAL_RESULTS"

        # Display individual results
        echo "Results:"
        echo "$RESPONSE" | jq -r '.data.list[] | "Domain: \(.domain), IP: \(.ip), Port: \(.port)"'
    else
        echo "Error: API request failed for query: $QUERY"

        # Print the full API response
        echo "Full API Response:"
        echo "$RESPONSE"

        exit 1
    fi
done

# Log the end time
END_TIME=$(date +%Y-%m-%d)
log "End Time: $END_TIME"
