#!/bin/bash

# File paths
API_KEY_FILE="api_key.txt"

# Function to display script usage
usage() {
    echo "Usage: $0 [-d <domain>] [-ip <ip_address>] [-p <page>] [-ps <page_size>] [-f <fields>] [-q <query>] [-h]"
    echo "Options:"
    echo "  -d <domain>         [Optional] Domain name to search for."
    echo "  -ip <ip_address>    [Optional] IP address to search for."
    echo "  -p <page>           [Optional] The number of displayed page. (default: 1, min: 1)"
    echo "  -ps <page_size>     [Optional] The number of results displayed on one page (default: 10, enumeration: 10,20,50,100)"
    echo "  -f <fields>         [Optional] Available for Professional and Professional Plus accounts. Additional Fields: product,transport_protocol,protocol,banner,country,province,city,asn,org,web,updated_at"
    echo "  -q <query>          [Optional] Base64 URL encoded query. Use '==' for exact queries, '=' for fuzzy queries, '!==' for negative exact queries, '!=' for negative fuzzy queries, '&&' for AND, '||' for OR."
    echo "  -h                  Display this help menu."
    exit 1
}

# Automated Start and End Times
START_TIME=$(date -d "7 days ago" +%Y-%m-%d)
END_TIME=$(date +%Y-%m-%d)

# Parse command-line options
while getopts ":d:ip:p:ps:f:q:h" opt; do
    case $opt in
        d)
            DOMAIN="$OPTARG"
            ;;
        ip)
            IP_ADDRESS="$OPTARG"
            ;;
        p)
            PAGE="$OPTARG"
            ;;
        ps)
            PAGE_SIZE="$OPTARG"
            ;;
        f)
            FIELDS="$OPTARG"
            ;;
        q)
            QUERY="$OPTARG"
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

# Determine whether the query is based on a domain or an IP
if [ -n "$DOMAIN" ]; then
    BASE_QUERY="domain:$DOMAIN"
elif [ -n "$IP_ADDRESS" ]; then
    BASE_QUERY="ip:$IP_ADDRESS"
else
    echo "Error: Either -d <domain> or -ip <ip_address> must be provided."
    usage
fi

# Combine the base query with the user-provided query
if [ -n "$QUERY" ]; then
    FINAL_QUERY="$BASE_QUERY$QUERY"
else
    FINAL_QUERY="$BASE_QUERY"
fi

# API request
API_URL="https://api.hunter.how/search?api-key=$API_KEY&query=$FINAL_QUERY&page=$PAGE&page_size=$PAGE_SIZE&start_time=$START_TIME&end_time=$END_TIME&fields=$FIELDS"
RESPONSE=$(curl -k -s -X GET "$API_URL")

# Check if the request was successful (HTTP status code 200)
if [[ "$(echo "$RESPONSE" | jq -r '.code')" == "200" ]]; then
    echo "API request successful."

    # Extract and display information
    TOTAL_RESULTS=$(echo "$RESPONSE" | jq -r '.data.total')
    
    echo "Total Results: $TOTAL_RESULTS"

    # Display individual results
    echo "Results:"
    echo "$RESPONSE" | jq -r '.data.list[] | "Domain: \(.domain), IP: \(.ip), Port: \(.port)"'
else
    echo "Error: API request failed. Details: $(echo "$RESPONSE" | jq -r '.message')"
    exit 1
fi

