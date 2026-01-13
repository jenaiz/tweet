#!/bin/bash

# Test script for Repost endpoints
# Run this script from the backend directory

set -e  # Exit on error

API_URL="http://localhost:8000/api/v1"
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Testing Repost Endpoints ===${NC}\n"

# 1. Login as demouser to get token
echo -e "${BLUE}Step 1: Login as demouser${NC}"
LOGIN_RESPONSE=$(curl -s -X POST "$API_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "demo@example.com",
    "password": "Demo123456"
  }')

TOKEN=$(echo $LOGIN_RESPONSE | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])")
echo -e "${GREEN}✓ Logged in successfully${NC}\n"

# 2. Login as alice to get another token
echo -e "${BLUE}Step 2: Login as alice${NC}"
ALICE_RESPONSE=$(curl -s -X POST "$API_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "alice@example.com",
    "password": "Alice123456"
  }')

ALICE_TOKEN=$(echo $ALICE_RESPONSE | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])")
echo -e "${GREEN}✓ Alice logged in successfully${NC}\n"

# 3. Create a post by alice
echo -e "${BLUE}Step 3: Create a post by alice${NC}"
CREATE_POST=$(curl -s -X POST "$API_URL/posts/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $ALICE_TOKEN" \
  -d '{
    "content": "This is a test post for repost functionality 🚀"
  }')

POST_ID=$(echo $CREATE_POST | python3 -c "import sys, json; print(json.load(sys.stdin)['id'])")
echo -e "${GREEN}✓ Post created with ID: $POST_ID${NC}"
echo -e "Initial reposts_count: $(echo $CREATE_POST | python3 -c "import sys, json; print(json.load(sys.stdin)['reposts_count'])")\n"

# 4. Repost the post as demouser
echo -e "${BLUE}Step 4: Repost the post as demouser${NC}"
REPOST_RESPONSE=$(curl -s -X POST "$API_URL/posts/$POST_ID/repost" \
  -H "Authorization: Bearer $TOKEN")

REPOST_ID=$(echo $REPOST_RESPONSE | python3 -c "import sys, json; print(json.load(sys.stdin)['id'])")
echo -e "${GREEN}✓ Repost created with ID: $REPOST_ID${NC}"
echo -e "Repost repost_of_id: $(echo $REPOST_RESPONSE | python3 -c "import sys, json; print(json.load(sys.stdin)['repost_of_id'])")\n"

# 5. Verify reposts_count incremented on original post
echo -e "${BLUE}Step 5: Verify reposts_count incremented${NC}"
GET_POST=$(curl -s -X GET "$API_URL/posts/$POST_ID" \
  -H "Authorization: Bearer $TOKEN")

REPOSTS_COUNT=$(echo $GET_POST | python3 -c "import sys, json; print(json.load(sys.stdin)['reposts_count'])")
echo -e "Updated reposts_count: $REPOSTS_COUNT"

if [ "$REPOSTS_COUNT" -eq "1" ]; then
  echo -e "${GREEN}✓ Reposts count correctly incremented${NC}\n"
else
  echo -e "${RED}✗ Reposts count not incremented correctly${NC}\n"
  exit 1
fi

# 6. Try to repost the same post again (should fail)
echo -e "${BLUE}Step 6: Try to repost again (should fail)${NC}"
DUPLICATE_REPOST=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/posts/$POST_ID/repost" \
  -H "Authorization: Bearer $TOKEN")

HTTP_CODE=$(echo "$DUPLICATE_REPOST" | tail -n1)
if [ "$HTTP_CODE" -eq "400" ]; then
  echo -e "${GREEN}✓ Duplicate repost correctly rejected${NC}\n"
else
  echo -e "${RED}✗ Duplicate repost should have been rejected${NC}\n"
  exit 1
fi

# 7. Try to repost own post (should fail)
echo -e "${BLUE}Step 7: Try to repost own post (should fail)${NC}"
OWN_REPOST=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/posts/$POST_ID/repost" \
  -H "Authorization: Bearer $ALICE_TOKEN")

HTTP_CODE=$(echo "$OWN_REPOST" | tail -n1)
if [ "$HTTP_CODE" -eq "400" ]; then
  echo -e "${GREEN}✓ Reposting own post correctly rejected${NC}\n"
else
  echo -e "${RED}✗ Reposting own post should have been rejected${NC}\n"
  exit 1
fi

# 8. Delete the repost (undo retweet)
echo -e "${BLUE}Step 8: Delete the repost${NC}"
DELETE_RESPONSE=$(curl -s -w "\n%{http_code}" -X DELETE "$API_URL/posts/$POST_ID/repost" \
  -H "Authorization: Bearer $TOKEN")

HTTP_CODE=$(echo "$DELETE_RESPONSE" | tail -n1)
if [ "$HTTP_CODE" -eq "204" ]; then
  echo -e "${GREEN}✓ Repost deleted successfully${NC}\n"
else
  echo -e "${RED}✗ Failed to delete repost. HTTP Code: $HTTP_CODE${NC}\n"
  exit 1
fi

# 9. Verify reposts_count decremented
echo -e "${BLUE}Step 9: Verify reposts_count decremented${NC}"
GET_POST_AFTER=$(curl -s -X GET "$API_URL/posts/$POST_ID" \
  -H "Authorization: Bearer $TOKEN")

FINAL_REPOSTS_COUNT=$(echo $GET_POST_AFTER | python3 -c "import sys, json; print(json.load(sys.stdin)['reposts_count'])")
echo -e "Final reposts_count: $FINAL_REPOSTS_COUNT"

if [ "$FINAL_REPOSTS_COUNT" -eq "0" ]; then
  echo -e "${GREEN}✓ Reposts count correctly decremented${NC}\n"
else
  echo -e "${RED}✗ Reposts count not decremented correctly${NC}\n"
  exit 1
fi

# 10. Try to delete non-existent repost (should fail)
echo -e "${BLUE}Step 10: Try to delete non-existent repost (should fail)${NC}"
DELETE_AGAIN=$(curl -s -w "\n%{http_code}" -X DELETE "$API_URL/posts/$POST_ID/repost" \
  -H "Authorization: Bearer $TOKEN")

HTTP_CODE=$(echo "$DELETE_AGAIN" | tail -n1)
if [ "$HTTP_CODE" -eq "404" ]; then
  echo -e "${GREEN}✓ Non-existent repost deletion correctly rejected${NC}\n"
else
  echo -e "${RED}✗ Non-existent repost deletion should have been rejected${NC}\n"
  exit 1
fi

echo -e "${GREEN}=== All Repost Tests Passed! ===${NC}"
