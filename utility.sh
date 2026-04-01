#!/bin/bash

call_api_with_response() {
  local method=$1
  local endpoint=$2
  local token=$3
  local data=$4
  local url="${BASE_URL}${endpoint}"
  
  RESPONSE=$(curl -s -w "\n%{http_code}" -X "$method" "$url" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $token" \
    -d "$data")
  
  HTTP_STATUS=$(echo "$RESPONSE" | tail -n 1)
  BODY=$(echo "$RESPONSE" | head -n -1)
  STATUS_MSG=$(echo "$BODY" | jq -r '.responseMessage // .statusMsg // .message // "N/A"' 2>/dev/null)
  
  echo "${endpoint} | ${HTTP_STATUS} | ${STATUS_MSG}"
  echo "===JSON_START==="
  echo "$BODY"
  echo "===JSON_END==="
}

call_api() {
  local method=$1
  local endpoint=$2
  local token=$3
  local data=$4
  local url="${BASE_URL}${endpoint}"
  
  if [ -z "$token" ]; then
    # No token needed for this endpoint
    RESPONSE=$(curl -s -w "\n%{http_code}" -X "$method" "$url" \
      -H "Content-Type: application/json" \
      -d "$data")
  else
    # Use bearer token
    RESPONSE=$(curl -s -w "\n%{http_code}" -X "$method" "$url" \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $token" \
      -d "$data")
  fi
  
  HTTP_STATUS=$(echo "$RESPONSE" | tail -n 1)
  BODY=$(echo "$RESPONSE" | head -n -1)
  STATUS_MSG=$(echo "$BODY" | jq -r '.responseMessage // .statusMsg // .message // "N/A"' 2>/dev/null)
  
  echo "${endpoint} | HTTP_STATUS:${HTTP_STATUS} | ${STATUS_MSG}"
}
