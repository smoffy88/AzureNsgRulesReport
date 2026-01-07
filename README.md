# Azure NSG Rules Report

## Description
This Bash script automates the auditing of **Network Security Groups (NSGs)** across an Azure subscription. It iterates through every NSG, extracts all security rules (including inbound and outbound), and compiles them into a single, structured `.tsv` file.

This is particularly useful for platform administrators and security analysts who need to perform bulk data analysis or security audits on network traffic rules.

## Features
* **Comprehensive Extraction**: Pulls rules from all NSGs accessible in the current Azure CLI context.
* **Complex Attribute Handling**: Automatically handles both singular address prefixes (e.g., `10.0.0.1`) and multiple address/port arrays by joining them with commas.
* **Data Analysis Ready**: Outputs to a Tab-Separated Values (`.tsv`) format, which opens natively in Excel without formatting issues common to CSVs.

## Prerequisites
To run this script on your local workstation, you will need:
1.  **Azure CLI**: Installed and authenticated via `az login`.
2.  **jq**: A lightweight command-line JSON processor.
    * *Installation (Ubuntu/Debian):* `sudo apt-get install jq`
3.  **Permissions**: At least 'Reader' access to the Azure Subscriptions you wish to audit.

## Code Logic Summary

### 1. Initialisation
The script sets a filename and creates a header row. Using `echo -e` with `\t` creates the tab delimiters necessary for a TSV file.

### 2. Azure Resource Discovery
```bash
nsg_ids=$(az network nsg list --query "[].id" -o tsv)
