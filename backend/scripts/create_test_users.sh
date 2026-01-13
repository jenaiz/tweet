#!/bin/bash

# Script to create test users via API

API_URL="http://localhost:8000/api/v1"

echo "🔧 Creating test users..."

# Array of test users
declare -a users=(
  "alice:alice@example.com:Alice123456:Alice Johnson:Software engineer 👩‍💻 | Coffee lover ☕"
  "bob:bob@example.com:Bob123456:Bob Smith:Product designer 🎨 | UI/UX enthusiast"
  "carol:carol@example.com:Carol123456:Carol Martinez:Tech entrepreneur 🚀 | Building the future"
  "david:david@example.com:David123456:David Chen:Full-stack developer 💻 | Open source contributor"
  "emma:emma@example.com:Emma123456:Emma Wilson:Data scientist 📊 | ML researcher"
)

for user_data in "${users[@]}"; do
  IFS=':' read -r username email password display_name bio <<< "$user_data"
  
  echo ""
  echo "Creating user: $username"
  
  # Register user
  response=$(curl -s -X POST "$API_URL/auth/register" \
    -H "Content-Type: application/json" \
    -d "{
      \"email\": \"$email\",
      \"username\": \"$username\",
      \"password\": \"$password\"
    }")
  
  if echo "$response" | grep -q "access_token"; then
    echo "  ✅ Registered: $username"
    
    # Extract access token
    token=$(echo "$response" | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])")
    
    # Update profile
    curl -s -X PUT "$API_URL/users/me" \
      -H "Authorization: Bearer $token" \
      -H "Content-Type: application/json" \
      -d "{
        \"display_name\": \"$display_name\",
        \"bio\": \"$bio\"
      }" > /dev/null
    
    echo "  ✅ Profile updated"
  else
    echo "  ⏭️  User $username may already exist or error occurred"
  fi
done

echo ""
echo "✨ Test users setup complete!"
echo ""
echo "You can now login with any of these accounts:"
echo "  - alice / Alice123456"
echo "  - bob / Bob123456"
echo "  - carol / Carol123456"
echo "  - david / David123456"
echo "  - emma / Emma123456"
