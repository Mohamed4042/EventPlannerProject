#!/bin/bash

# FastAPI EventPlanner API Test Script
BASE_URL="http://localhost:8000"

echo "=== Testing FastAPI EventPlanner API ==="
echo ""

# 1. Test root endpoint
echo "1. Testing root endpoint..."
curl -X GET "$BASE_URL/" -H "Accept: application/json"
echo -e "\n"

# 2. Sign up a new user
echo "2. Signing up a new user..."
curl -X POST "$BASE_URL/auth/signup" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "testpassword123"
  }'
echo -e "\n"

# 3. Login to get token
echo "3. Logging in to get access token..."
TOKEN_RESPONSE=$(curl -s -X POST "$BASE_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "testpassword123"
  }')
echo "$TOKEN_RESPONSE"

# Extract token (requires jq or manual extraction)
TOKEN=$(echo $TOKEN_RESPONSE | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)
echo "Token: $TOKEN"
echo -e "\n"

# 4. Create an event (requires authentication)
echo "4. Creating an event..."
curl -X POST "$BASE_URL/events/create" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "title": "Team Meeting",
    "date": "2025-12-15",
    "time": "14:00:00",
    "location": "Conference Room A",
    "description": "Monthly team sync meeting"
  }'
echo -e "\n"

# 5. Get organized events
echo "5. Getting organized events..."
curl -X GET "$BASE_URL/events/organized" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer $TOKEN"
echo -e "\n"

# 6. Search events
echo "6. Searching events..."
curl -X GET "$BASE_URL/events/search?keyword=meeting" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer $TOKEN"
echo -e "\n"

echo "=== Testing Complete ==="


