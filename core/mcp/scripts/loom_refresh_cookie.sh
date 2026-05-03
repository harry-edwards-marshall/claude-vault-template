#!/bin/bash
# Loom Cookie Refresh Helper
# Guides you through updating your Loom session cookie.

COOKIE_FILE="$HOME/.loom_cookie"
GRAPHQL_URL="https://www.loom.com/graphql"

test_cookie() {
    local cookie
    cookie=$(<"$COOKIE_FILE")
    response=$(curl -s -o /dev/null -w "%{http_code}" \
        -X POST "$GRAPHQL_URL" \
        -H "Content-Type: application/json" \
        -H "Cookie: $cookie" \
        -d '{"operationName":"GetLoomsForLibrary","variables":{"source":"MINE","sortType":"RECENT","sortOrder":"DESC","filters":[[{"type":"CREATED_BY_ME"}]],"limit":1,"cursor":null},"query":"query GetLoomsForLibrary($limit: Int!, $cursor: String, $source: LoomsSource!, $sortType: LoomsSortType!, $sortOrder: LoomsSortOrder!, $filters: [[LoomsCollectionFilter!]!]) { getLooms { __typename ... on GetLoomsPayload { videos(first: $limit, after: $cursor, source: $source, sortType: $sortType, sortOrder: $sortOrder, filters: $filters) { edges { node { id } } } } } }"}')

    if [ "$response" = "200" ]; then
        echo "Cookie is valid."
        return 0
    else
        echo "Cookie test failed (HTTP $response). Cookie may be invalid or expired."
        return 1
    fi
}

if [ "$1" = "--test-only" ]; then
    if [ ! -f "$COOKIE_FILE" ]; then
        echo "No cookie file at $COOKIE_FILE"
        exit 1
    fi
    test_cookie
    exit $?
fi

echo "=== Loom Cookie Refresh ==="
echo ""
echo "1. Opening loom.com in your browser..."
open "https://www.loom.com/looms/videos" 2>/dev/null || xdg-open "https://www.loom.com/looms/videos" 2>/dev/null
echo ""
echo "2. In your browser:"
echo "   - Make sure you're logged in"
echo "   - Open DevTools (Cmd+Opt+I)"
echo "   - Go to the Network tab"
echo "   - Reload the page (Cmd+R)"
echo "   - Click any request to loom.com"
echo "   - Find the 'Cookie' request header"
echo "   - Right-click the value > Copy value"
echo ""
echo "3. Paste the cookie value below (then press Enter):"
echo ""
read -r cookie_value

if [ -z "$cookie_value" ]; then
    echo "No cookie provided. Aborting."
    exit 1
fi

echo "$cookie_value" > "$COOKIE_FILE"
chmod 600 "$COOKIE_FILE"
echo ""
echo "Cookie saved to $COOKIE_FILE"
echo ""
echo "Testing cookie..."
test_cookie
