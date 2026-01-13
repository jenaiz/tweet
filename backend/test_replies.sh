#!/bin/bash
# Test replies endpoints

TOKEN=$(cat /tmp/token.txt)
POST_ID=$(cat /tmp/post_id.txt)

echo "=== Testing POST /posts/{id}/reply endpoint ==="
curl -s -X POST "http://localhost:8000/api/v1/posts/$POST_ID/reply" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"content":"This is a test reply!"}' | python3 -m json.tool

echo ""
echo "=== Creating more replies ==="
curl -s -X POST "http://localhost:8000/api/v1/posts/$POST_ID/reply" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"content":"Second reply here"}' > /dev/null
  
curl -s -X POST "http://localhost:8000/api/v1/posts/$POST_ID/reply" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"content":"Third reply!"}' > /dev/null

echo "✅ Created 3 total replies"

echo ""
echo "=== Testing GET /posts/{id}/replies endpoint ==="
curl -s -X GET "http://localhost:8000/api/v1/posts/$POST_ID/replies" \
  -H "Authorization: Bearer $TOKEN" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(f\"Total replies: {data['total']}\")
print(f\"Has more: {data['has_more']}\")
print(\"\\nReplies:\")
for p in data['posts']:
    print(f\"  - {p['content']} (by {p['author_username']})\")
"

echo ""
echo "=== Testing validation: reply to reply (should fail) ==="
REPLY_ID=$(curl -s -X GET "http://localhost:8000/api/v1/posts/$POST_ID/replies" \
  -H "Authorization: Bearer $TOKEN" | python3 -c "import sys, json; print(json.load(sys.stdin)['posts'][0]['id'])")

echo "Trying to reply to reply ID: $REPLY_ID"
curl -s -X POST "http://localhost:8000/api/v1/posts/$REPLY_ID/reply" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"content":"Reply to reply (should fail)"}' | python3 -c "
import sys, json
data = json.load(sys.stdin)
if 'detail' in data:
    print(f\"❌ Error (expected): {data['detail']}\")
else:
    print(f\"⚠️  Unexpected success: {data}\")
"

echo ""
echo "=== Checking parent post reply_count ==="
curl -s -X GET "http://localhost:8000/api/v1/posts/$POST_ID" \
  -H "Authorization: Bearer $TOKEN" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(f\"Reply count on parent post: {data['replies_count']}\")
"
