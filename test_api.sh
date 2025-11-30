#!/bin/bash

echo "=== Recipe API Test ==="
echo ""

echo "1. Health check..."
curl -s http://localhost:8000/health | python3 -m json.tool
echo ""

echo "2. Registering user 'chef'..."
curl -s -X POST http://localhost:8000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"chef@example.com","username":"chef","password":"chef123"}' | python3 -m json.tool
echo ""

echo "3. Logging in..."
TOKEN=$(curl -s -X POST http://localhost:8000/auth/login \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=chef&password=chef123" | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])")
echo "Token: ${TOKEN:0:30}..."
echo ""

echo "4. Creating a recipe..."
curl -s -X POST http://localhost:8000/recipes/ \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Pasta Carbonara","description":"Classic Italian pasta","ingredients":"pasta, eggs, bacon, parmesan","instructions":"Cook pasta, fry bacon, mix with eggs and cheese","prep_time":10,"cook_time":15,"servings":2}' | python3 -m json.tool
echo ""

echo "5. Getting all recipes..."
curl -s http://localhost:8000/recipes/ | python3 -m json.tool
echo ""

echo "=== All tests completed ==="
