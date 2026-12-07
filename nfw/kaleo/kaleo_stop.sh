#!/bin/bash
ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhlZ2hyYXhtY2Rkc2JiZ2ZxbGZpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDAxNzcwMTUsImV4cCI6MjA1NTc1MzAxNX0.0zrZVDXaI7NQ8KLa9dnetIAciiLUtYTAMOH9QYjgo7o"
CHURCH_ID="6c2bec60-4ce9-47e2-b49c-055093216179"

ACCESS_TOKEN=$(curl -s -X POST "https://xeghraxmcddsbbgfqlfi.supabase.co/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email":"brad@ccdfw.org","password":"fSkBw2eguRPJY4t!"}' | python3 -c "import sys,json; print(json.load(sys.stdin)['access_token'])")

curl -s -X PATCH "https://babel.withkaleo.com/church/$CHURCH_ID/status" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Origin: https://app.withkaleo.com" \
  -d '{"is_pending":false}'

curl -s -X DELETE "https://babel.withkaleo.com/church/$CHURCH_ID/stream" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Origin: https://app.withkaleo.com"
