#!/bin/bash

source utility.sh

BASE_URL="http://localhost:9010/api/v1.0.0"

{
echo "=========================================="
echo "Step 1: Authenticate"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"

AUTH_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "${BASE_URL}/pfm/authenticate" \
  -H "Content-Type: application/json" \
  -d '{
    "username": "jeff",
    "password": "jeff123"
  }')

HTTP_STATUS=$(echo "$AUTH_RESPONSE" | tail -n 1)
AUTH_BODY=$(echo "$AUTH_RESPONSE" | head -n -1)
STATUS_MSG=$(echo "$AUTH_BODY" | jq -r '.responseMessage // .statusMsg // .message // "N/A"' 2>/dev/null)

echo "/pfm/authenticate | ${HTTP_STATUS} | ${STATUS_MSG}"

echo ""
echo "Debug - Full Auth Response:"
echo "$AUTH_BODY"
echo ""

TOKEN=$(echo "$AUTH_BODY" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')

echo "Debug - Extracted TOKEN: '$TOKEN'"
echo "Debug - TOKEN length: ${#TOKEN}"
echo ""

if [ -z "$TOKEN" ] || [ "$TOKEN" == "null" ]; then
  echo "ERROR: Failed to extract token from authentication response!"
  echo "Raw response was: $AUTH_BODY"
  exit 1
fi
echo "Token obtained: ${TOKEN:0:50}..."
echo ""

echo "=========================================="
echo "Step 2: AllocationMapping Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/allocation.mapping" "$TOKEN" ""
call_api "GET" "/pfm/get/allocation.mapping?page=0&size=3&sortBy=allocId" "$TOKEN" ""
call_api "GET" "/pfm/get/allocation.mapping/allocId/1" "$TOKEN" ""
call_api "GET" "/pfm/search/allocation.mapping?page=0&size=10&sortBy=allocId&description=description1" "$TOKEN" ""

CREATE_DATA='{
  "allocation": "allocation1",
  "type": "type1",
  "description": "description1",
  "status": "status1",
  "addedBy": "Jeff"
}'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/allocation.mapping/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ALLOC_ID=$(echo "$CREATE_RESPONSE" | grep -o '"allocId":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "status": "updated status"
}'
call_api "PUT" "/pfm/allocation.mapping/update/${ALLOC_ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/allocation.mapping/delete/${ALLOC_ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 3: InvestmentAndSavingsDay Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/investmentsandsavingsday" "$TOKEN" ""
call_api "GET" "/pfm/get/investmentsandsavingsday?page=0&size=3&sortBy=allocId" "$TOKEN" ""
call_api "GET" "/pfm/get/investmentsandsavingsday/Id/1" "$TOKEN" ""
call_api "GET" "/pfm/search/investmentsandsavingsday/allocId/1?page=0&size=10&sortBy=allocId&description=description1" "$TOKEN" ""

CREATE_DATA='{
  "allocId": 1,
  "date": "2026-03-28",
  "valueAdded": 100,
  "marketValue": 5000,
  "addedBy": "jeff"
}'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/investmentsandsavingsday/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "marketValue": 5100,
  "updateBy": "jeff"
}'
call_api "PUT" "/pfm/investmentsandsavingsday/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/investmentsandsavingsday/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 4: MonthlyGrowth Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/monthlygrowth" "$TOKEN" ""
call_api "GET" "/pfm/get/monthlygrowth?page=0&size=3&sortBy=allocId" "$TOKEN" ""
call_api "GET" "/pfm/get/monthlygrowth/id/1" "$TOKEN" ""
call_api "GET" "/pfm/search/monthlygrowth/allocId/1?page=0&size=10&sortBy=allocId" "$TOKEN" ""

CREATE_DATA='{
  "allocId": 1,
  "month": "March",
  "year": 2026,
  "contribution": 500,
  "totalContribution": 1500,
  "currentValue": 12000,
  "growthRate": 5,
  "previousContrib": 400,
  "addedBy": "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/monthlygrowth/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "currentValue": 12500,
  "updateBy": "jeff"
}'
call_api "PUT" "/pfm/monthlygrowth/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/monthlygrowth/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 5: Networth Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/networth" "$TOKEN" ""
call_api "GET" "/pfm/get/networth?page=0&size=3&sortBy=allocId" "$TOKEN" ""
call_api "GET" "/pfm/get/networth/id/1" "$TOKEN" ""
call_api "GET" "/pfm/search/networth/allocId/1?page=0&size=10&sortBy=allocId" "$TOKEN" ""

CREATE_DATA='{
  "allocId": 1,
  "month": "March",
  "year": 2026,
  "value": 50000,
  "addedBy": "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/networth/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "value": 52000,
  "updateBy": "jeff"
}'
call_api "PUT" "/pfm/networth/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/networth/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 6: SalaryTracker Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/salarytracker" "$TOKEN" ""
call_api "GET" "/pfm/get/salarytracker?page=0&size=3&sortBy=salaryId" "$TOKEN" ""
call_api "GET" "/pfm/get/salarytracker/id/1" "$TOKEN" ""

CREATE_DATA='{
  "date": "2026-03-28",
  "salary": 75000,
  "status": "Active",
  "addedBy": "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/salarytracker/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"salaryId":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "salary": 78000,
  "updateBy": "jeff"
}'
call_api "PUT" "/pfm/salarytracker/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/salarytracker/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 7: SalaryExpenseTracker Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/salaryexpensetracker" "$TOKEN" ""
call_api "GET" "/pfm/get/salaryexpensetracker?page=0&size=3&sortBy=id" "$TOKEN" ""
call_api "GET" "/pfm/get/salaryexpensetracker/id/1" "$TOKEN" ""
call_api "GET" "/pfm/search/salaryexpensetracker/salaryId/2?page=0&size=10&sortBy=id" "$TOKEN" ""

CREATE_DATA='{
  "salaryId": 2,
  "date": "2026-03-28",
  "expenseDescription": "Office supplies",
  "expenseValue": 150,
  "expenseType": "Variable",
  "addedBy": "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/salaryexpensetracker/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "expenseValue": 175,
  "updateBy": "jeff"
}'
call_api "PUT" "/pfm/salaryexpensetracker/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/salaryexpensetracker/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 8: WantList Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/wantlist" "$TOKEN" ""
call_api "GET" "/pfm/get/wantlist?page=0&size=3&sortBy=id" "$TOKEN" ""
call_api "GET" "/pfm/get/wantlist/id/1" "$TOKEN" ""

CREATE_DATA='{
  "dateWanted": "2026-06-01",
  "item": "New laptop",
  "estimatedPrice": 2500,
  "afford": "Save monthly",
  "remarks": "Prefer 16GB RAM",
  "status": "Planned",
  "addedBy": "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/wantlist/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "estimatedPrice": 2300,
  "status": "Watching price",
  "updateBy": "jeff"
}'
call_api "PUT" "/pfm/wantlist/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/wantlist/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 9: YearlyGrowth Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/yearlygrowth" "$TOKEN" ""
call_api "GET" "/pfm/get/yearlygrowth?page=0&size=3&sortBy=id" "$TOKEN" ""
call_api "GET" "/pfm/get/yearlygrowth/id/1" "$TOKEN" ""
call_api "GET" "/pfm/search/yearlygrowth/allocId/1?page=0&size=5&sortBy=id" "$TOKEN" ""

CREATE_DATA='{
  "allocId": 1,
  "year": 2026,
  "totalContribution": 50000,
  "averageContribution": 4166,
  "averageCurrentValue": 52000,
  "averageGrowthRate": 4,
  "addedBy" : "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/yearlygrowth/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "year": 2000,
  "updateBy" : "jeff"
}'
call_api "PUT" "/pfm/yearlygrowth/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/yearlygrowth/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 10: CCDetails Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/cc.details" "$TOKEN" ""
call_api "GET" "/pfm/get/cc.details?page=0&size=3&sortBy=ccId" "$TOKEN" ""
call_api "GET" "/pfm/get/cc.details/ccId/1" "$TOKEN" ""

CREATE_DATA='{
    "ccName" : "CC",
    "ccLastDigit" : "1111",
    "ccAcronym" : "AA",
    "addedBy" : "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/cc.details/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"ccId":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
    "ccAcronym" : "AB",
    "updateBy" : "jeff"
}'
call_api "PUT" "/pfm/cc.details/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/cc.details/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 11: CCConnected API Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/cc.connectedApp" "$TOKEN" ""
call_api "GET" "/pfm/get/cc.connectedApp?page=0&size=3&sortBy=id" "$TOKEN" ""
call_api "GET" "/pfm/get/cc.connectedApp/id/1" "$TOKEN" ""
call_api "GET" "/pfm/search/cc.connectedApp/ccId/2?page=0&size=5&sortBy=ccId" "$TOKEN" ""

CREATE_DATA='{
  "ccId": 2,
  "connectedApp": "Maya",
  "subscription": "Premium Plan",
  "autoDebit": "Enabled",
  "amount": "499.99",
  "date": "2026-03-27",
  "remarks": "Monthly subscription auto-debited successfully",
  "addedBy": "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/cc.connectedApp/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"id":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
    "connectedApp": "Updated",
    "subscription": "Premium Plan",
    "autoDebit": "Enabled",
    "amount": "499.99",
    "date": "2026-03-27",
    "remarks": "Monthly subscription auto-debited successfully",
    "updateBy": "jeff"
}'
call_api "PUT" "/pfm/cc.connectedApp/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/cc.connectedApp/delete/${ID}" "$TOKEN" ""

echo ""
echo "=========================================="
echo "Step 12: CCRecordTracker API Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/cc.recordTracker" "$TOKEN" ""
call_api "GET" "/pfm/get/cc.recordTracker?page=0&size=3&sortBy=ccRecId" "$TOKEN" ""
call_api "GET" "/pfm/get/cc.recordTracker/ccRecId/5" "$TOKEN" ""
call_api "GET" "/pfm/search/cc.record.tracker/ccId/2?page=0&size=5&sortBy=ccRecId" "$TOKEN" ""

CREATE_DATA='{
  "ccId": 2,
  "dateFrom": "2026-03-27",
  "dateTo": "2026-03-27",
  "dueDate": "2026-03-27",
  "status": "Active",
  "addedBy": "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/cc.recordTracker/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"ccRecId":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "status": "Not",
  "updatedBy": "jeff"
}'
call_api "PUT" "/pfm/cc.recordTracker/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/cc.recordTracker/delete/${ID}" "$TOKEN" ""


echo ""
echo "=========================================="
echo "Step 13: CCRecordExpenseTracker API Endpoints"
echo "=========================================="
echo "ENDPOINT | STATUS | STATUS MSG"
echo ""

call_api "GET" "/pfm/get/cc.record.expense" "$TOKEN" ""
call_api "GET" "/pfm/get/cc.record.expense?page=0&size=3&sortBy=ccRecId" "$TOKEN" ""
call_api "GET" "/pfm/get/cc.record.expense/ccExpId/1" "$TOKEN" ""
call_api "GET" "/pfm/search/cc.record.expense/ccRecId/2?page=0&size=5&sortBy=ccRecId" "$TOKEN" ""

CREATE_DATA='{
  "ccRecId": 2,
  "date": "2026-03-27",
  "expenseDescription": "QQQ",
  "expenseValue": 2,
  "addedBy": "jeff"
}
'
CREATE_OUTPUT=$(call_api_with_response "POST" "/pfm/cc.record.expense/create/" "$TOKEN" "$CREATE_DATA")
CREATE_RESPONSE=$(echo "$CREATE_OUTPUT" | sed -n '/===JSON_START===/,/===JSON_END===/p' | sed '1d;$d')
ID=$(echo "$CREATE_RESPONSE" | grep -o '"ccExpId":[0-9]*' | cut -d: -f2)

UPDATE_DATA='{
  "expenseValue": 3,
  "updatedBy" : "jeff"
}'
call_api "PUT" "/pfm/cc.record.expense/update/${ID}" "$TOKEN" "$UPDATE_DATA"
call_api "DELETE" "/pfm/cc.record.expense/delete/${ID}" "$TOKEN" ""


} | tee /dev/tty | grep "HTTP_STATUS:" | grep -v "HTTP_STATUS:200" >/dev/null

if [ $? -eq 0 ]; then
  echo ""
  echo "=========================================="
  echo "There were some failed tests! Please check the output above for details."
  echo "=========================================="
fi

echo ""
echo "=========================================="
echo "All tests completed!"
echo "=========================================="