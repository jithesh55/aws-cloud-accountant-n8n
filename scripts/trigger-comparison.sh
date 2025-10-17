#!/bin/bash

# AWS Billing Comparison Trigger Script
# Usage: ./trigger-comparison.sh --from YYYY-MM --to YYYY-MM
# Example: ./trigger-comparison.sh --from 2025-08 --to 2025-09

set -e

# Default values
WEBHOOK_URL="http://localhost:5678/webhook/billing-comparison"
FROM_MONTH=""
TO_MONTH=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --from)
      FROM_MONTH="$2"
      shift 2
      ;;
    --to)
      TO_MONTH="$2"
      shift 2
      ;;
    --webhook-url)
      WEBHOOK_URL="$2"
      shift 2
      ;;
    --help|-h)
      echo "AWS Billing Comparison Trigger"
      echo ""
      echo "Usage: $0 --from YYYY-MM --to YYYY-MM [--webhook-url URL]"
      echo ""
      echo "Options:"
      echo "  --from YYYY-MM        Starting month (required)"
      echo "  --to YYYY-MM          Ending month (required)"
      echo "  --webhook-url URL     n8n webhook URL (default: http://localhost:5678/webhook/billing-comparison)"
      echo "  --help, -h            Show this help message"
      echo ""
      echo "Examples:"
      echo "  $0 --from 2025-08 --to 2025-09"
      echo "  $0 --from 2025-01 --to 2025-02 --webhook-url https://your-n8n.com/webhook/billing-comparison"
      exit 0
      ;;
    *)
      echo "Error: Unknown option $1"
      echo "Use --help for usage information"
      exit 1
      ;;
  esac
done

# Validate required parameters
if [ -z "$FROM_MONTH" ] || [ -z "$TO_MONTH" ]; then
  echo "Error: Both --from and --to parameters are required"
  echo "Use --help for usage information"
  exit 1
fi

# Validate date format (YYYY-MM)
if ! [[ $FROM_MONTH =~ ^[0-9]{4}-[0-9]{2}$ ]]; then
  echo "Error: Invalid format for --from. Expected YYYY-MM, got: $FROM_MONTH"
  exit 1
fi

if ! [[ $TO_MONTH =~ ^[0-9]{4}-[0-9]{2}$ ]]; then
  echo "Error: Invalid format for --to. Expected YYYY-MM, got: $TO_MONTH"
  exit 1
fi

# Extract year and month
FROM_YEAR=$(echo $FROM_MONTH | cut -d'-' -f1)
FROM_MON=$(echo $FROM_MONTH | cut -d'-' -f2)
TO_YEAR=$(echo $TO_MONTH | cut -d'-' -f1)
TO_MON=$(echo $TO_MONTH | cut -d'-' -f2)

# Validate month range
if [ $FROM_MON -lt 1 ] || [ $FROM_MON -gt 12 ]; then
  echo "Error: Invalid month in --from. Month must be between 01 and 12"
  exit 1
fi

if [ $TO_MON -lt 1 ] || [ $TO_MON -gt 12 ]; then
  echo "Error: Invalid month in --to. Month must be between 01 and 12"
  exit 1
fi

# Check if dates are in the future
CURRENT_DATE=$(date +%Y-%m)
if [[ "$FROM_MONTH" > "$CURRENT_DATE" ]]; then
  echo "Error: --from month ($FROM_MONTH) is in the future"
  exit 1
fi

if [[ "$TO_MONTH" > "$CURRENT_DATE" ]]; then
  echo "Error: --to month ($TO_MONTH) is in the future"
  exit 1
fi

# Prepare JSON payload
JSON_PAYLOAD=$(cat <<EOF
{
  "from_month": "$FROM_MONTH",
  "to_month": "$TO_MONTH"
}
EOF
)

echo "======================================"
echo "AWS Billing Comparison"
echo "======================================"
echo "From: $FROM_MONTH"
echo "To:   $TO_MONTH"
echo "Webhook: $WEBHOOK_URL"
echo "======================================"
echo ""
echo "Triggering comparison workflow..."
echo ""

# Make the webhook call
RESPONSE=$(curl -s -X POST \
  -H "Content-Type: application/json" \
  -d "$JSON_PAYLOAD" \
  "$WEBHOOK_URL" \
  -w "\nHTTP_STATUS:%{http_code}")

# Extract HTTP status
HTTP_STATUS=$(echo "$RESPONSE" | grep "HTTP_STATUS" | cut -d':' -f2)
RESPONSE_BODY=$(echo "$RESPONSE" | sed '/HTTP_STATUS/d')

# Check response status
if [ "$HTTP_STATUS" = "200" ] || [ "$HTTP_STATUS" = "201" ]; then
  echo "✅ Success! Comparison triggered."
  echo ""
  
  # Extract and format summary for display
  if command -v jq &> /dev/null; then
    SUMMARY=$(echo "$RESPONSE_BODY" | jq -r '.summary // empty')
    JSON_FILE=$(echo "$RESPONSE_BODY" | jq -r '.reports.json // empty')
    MD_FILE=$(echo "$RESPONSE_BODY" | jq -r '.reports.markdown // empty')
    
    echo "======================================"
    echo "📊 AI-Powered Summary"
    echo "======================================"
    echo ""
    
    # Format and display summary with proper line breaks
    if [ -n "$SUMMARY" ]; then
      echo "$SUMMARY" | sed 's/\\n/\n/g'
    else
      echo "No summary available"
    fi
    
    echo ""
    echo "======================================"
    echo "📁 Generated Reports"
    echo "======================================"
    [ -n "$JSON_FILE" ] && echo "JSON:     $JSON_FILE"
    [ -n "$MD_FILE" ] && echo "Markdown: $MD_FILE"
    echo "======================================"
  else
    echo "Response:"
    echo "$RESPONSE_BODY"
    echo ""
    echo "Tip: Install 'jq' for better formatting"
  fi
  
  exit 0
else
  echo "❌ Error: Request failed with HTTP status $HTTP_STATUS"
  echo ""
  echo "Response:"
  echo "$RESPONSE_BODY"
  exit 1
fi

