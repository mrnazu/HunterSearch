# HunterSearch
A security query tool in Bash that interfaces with the Hunter API. Automating the search for domain and IP details.

## Features

- **Flexible Queries:** Construct custom queries using various conditions, including exact, fuzzy, negative exact, negative fuzzy, and compound queries.
- **Search by Domain or IP:** Search for information based on a specific domain name or IP address.
- **Automated Time Range:** Automatically determines the start and end times, defaulting to the last 7 days.
- **Pagination:** Control the number of displayed pages and the results per page.
- **Additional Fields:** For Professional and Professional Plus accounts, request additional fields for more detailed information.
- **HTTP Header Information:** Retrieve details such as server type, status code, and content length.
- **Location Details:** Get information about the geographical location of the server, including country, state, and city.
- **Product and Protocol Information:** Identify the product name, version, and transport protocol.
- **ASN (Autonomous System Number) Details:** Retrieve ASN-related information, including AS name and organization.
- **TLS JARM and Favicon Information:** Obtain TLS JARM values and the hash of the favicon.
- **Certificate Details:** Access details about SSL/TLS certificates, including expiration status, trust, issuer, and various hash values.

## Usage

```bash
./AutoRecon.sh [-d <domain>] [-ip <ip_address>] [-p <page>] [-ps <page_size>] [-f <fields>] [-q <query>] [-h]
```

### Options

- **-d <domain>:** Specify the domain name to search for.
- **-ip <ip_address>:** Specify the IP address to search for.
- **-p <page>:** The number of displayed pages (default: 1, min: 1).
- **-ps <page_size>:** The number of results displayed on one page (default: 10, enumeration: 10,20,50,100).
- **-f <fields>:** Additional fields available for Professional and Professional Plus accounts.
- **-q <query>:** Base64 URL encoded query. Use '==' for exact queries, '=' for fuzzy queries, '!==' for negative exact queries, '!=' for negative fuzzy queries, '&&' for AND, '||' for OR.
- **-h:** Display the help menu.

## Prerequisites

1. Obtain an API key from the [Hunter API](https://hunter.io/api) and save it in a file named `api_key.txt` in the script's directory.

## Examples

```bash
# Search for a specific domain
./AutoRecon.sh -d example.com

# Search for a specific IP address
./AutoRecon.sh -ip 1.1.1.1

# Custom query example
./AutoRecon.sh -d example.com -q '&& ip.country=="US" && product.name=="WordPress"'
```

## License

This project is licensed under the [MIT License](LICENSE).
