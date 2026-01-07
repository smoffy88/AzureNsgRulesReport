#!/bin/bash

OUTPUT_FILE="nsg_rules_full_report.tsv"

echo "Generating NSG rule list in TSV format..."
echo "---"

# 1. Header row
echo -e "ResourceGroup\tNSGName\tRuleName\tPriority\tDirection\tAccess\tProtocol\tSourceAddress\tSourcePort\tDestinationAddress\tDestinationPort" > "$OUTPUT_FILE"

# 2. Get a flat list of all NSG IDs
nsg_ids=$(az network nsg list --query "[].id" -o tsv)

# 3. Iterate through each NSG
for nsg_id in $nsg_ids; do

    # Extracts Resource Group and NSG Names
    rg_name=$(echo "$nsg_id" | awk -F'/resourceGroups/' '{print $2}' | awk -F'/providers/' '{print $1}')
    nsg_name=$(echo "$nsg_id" | awk -F'/networkSecurityGroups/' '{print $2}')
    
    # 4. List rules and output as RAW JSON
    rule_json=$(az network nsg rule list \
        --resource-group "$rg_name" \
        --nsg-name "$nsg_name" \
        -o json)

    # 5. Uses 'jq' to flatten the JSON into TSV format
    # The // operator checks the singular field; if null, it takes the plural list and joins with commas
    formatted_output=$(echo "$rule_json" | jq -r --arg RG "$rg_name" --arg NSG "$nsg_name" '
        .[] | {
            RG: $RG,
            NSG: $NSG,
            RuleName: .name,
            Priority: .priority,
            Direction: .direction,
            Access: .access,
            Protocol: .protocol,
            SourceAddress: (.sourceAddressPrefix // (.sourceAddressPrefixes | join(","))),
            SourcePort: (.sourcePortRange // (.sourcePortRanges | join(","))),
            DestinationAddress: (.destinationAddressPrefix // (.destinationAddressPrefixes | join(","))),
            DestinationPort: (.destinationPortRange // (.destinationPortRanges | join(",")))
        }
        | [.RG, .NSG, .RuleName, .Priority, .Direction, .Access, .Protocol, .SourceAddress, .SourcePort, .DestinationAddress, .DestinationPort] | @tsv
    ')

    # 6. Append the formatted TSV data to the file
    if [ -n "$formatted_output" ]; then
        echo "$formatted_output" >> "$OUTPUT_FILE"
    fi
    
    echo "   Processed NSG: $nsg_name"

done

echo "---"
echo "Report saved to $OUTPUT_FILE"