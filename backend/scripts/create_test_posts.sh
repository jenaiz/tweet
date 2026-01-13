#!/bin/bash

API_URL="http://localhost:8000/api/v1"

echo "📝 Creating test posts..."

# User credentials
users=(
  "alice:Alice123456"
  "bob:Bob123456"  
  "carol:Carol123456"
  "david:David123456"
  "emma:Emma123456"
)

# Sample posts
alice_posts=(
  "Just deployed my first Kubernetes cluster! 🚀 #DevOps"
  "Coffee + code = productivity ☕💻"
  "Anyone else debugging on a Friday night? 😅"
)

bob_posts=(
  "New UI design for our mobile app is looking amazing! 🎨"
  "Design systems are a game changer for team productivity"
  "Typography matters more than you think ✨"
)

carol_posts=(
  "Excited to announce our seed funding round! 🎉"
  "Building in public is scary but worth it"
  "Looking for talented engineers to join our team!"
)

david_posts=(
  "Contributing to open source changed my career 🌟"
  "Just released v2.0 of my npm package!"
  "Code review tip: Always be kind and constructive 💡"
)

emma_posts=(
  "Training ML models at 3am hits different 🤖"
  "Data visualization is an art and a science 📊"
  "Just published my research paper on neural networks!"
)

# Function to create posts for a user
create_posts_for_user() {
  local username=$1
  local password=$2
  shift 2
  local posts=("$@")
  
  echo ""
  echo "Creating posts for $username..."
  
  # Login
  token=$(curl -s -X POST "$API_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"${username}@example.com\",\"password\":\"$password\"}" \
    | python3 -c "import sys, json; print(json.load(sys.stdin).get('access_token', ''))" 2>/dev/null)
  
  if [ -z "$token" ]; then
    echo "  ❌ Failed to login as $username"
    return
  fi
  
  echo "  ✅ Logged in"
  
  # Create posts
  for post_content in "${posts[@]}"; do
    curl -s -X POST "$API_URL/posts" \
      -H "Authorization: Bearer $token" \
      -H "Content-Type: application/json" \
      -d "{\"content\":\"$post_content\"}" > /dev/null
    echo "  📝 Posted: ${post_content:0:50}..."
  done
}

# Create posts for each user
create_posts_for_user "alice" "Alice123456" "${alice_posts[@]}"
create_posts_for_user "bob" "Bob123456" "${bob_posts[@]}"
create_posts_for_user "carol" "Carol123456" "${carol_posts[@]}"
create_posts_for_user "david" "David123456" "${david_posts[@]}"
create_posts_for_user "emma" "Emma123456" "${emma_posts[@]}"

echo ""
echo "✨ Test posts created successfully!"
echo ""
echo "Now you can:"
echo "  1. Login as demouser (demo@example.com / Demo123456)"
echo "  2. Click on usernames in posts to visit their profiles"
echo "  3. Follow other users to see their posts in your timeline"
