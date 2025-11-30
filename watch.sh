#!/bin/bash

echo "🔍 Watching for changes in ./app directory..."
echo "Press Ctrl+C to stop"
echo ""

# Check if fswatch is installed
if ! command -v fswatch &> /dev/null; then
    echo "❌ fswatch is not installed."
    echo ""
    echo "Install it with: brew install fswatch"
    echo ""
    echo "Falling back to simple polling method..."
    echo ""

    # Fallback: Simple polling method
    LAST_CHANGE=$(find ./app -type f -name "*.py" -exec stat -f %m {} \; | sort -n | tail -1)

    while true; do
        sleep 2
        CURRENT_CHANGE=$(find ./app -type f -name "*.py" -exec stat -f %m {} \; | sort -n | tail -1)

        if [ "$CURRENT_CHANGE" != "$LAST_CHANGE" ]; then
            echo "🔄 Change detected! Reloading..."
            docker-compose restart web > /dev/null 2>&1
            echo "✅ Reloaded at $(date '+%H:%M:%S')"
            LAST_CHANGE=$CURRENT_CHANGE
        fi
    done
else
    # Use fswatch for better performance
    fswatch -o ./app -e ".*" -i "\\.py$" | while read f; do
        echo "🔄 Change detected! Reloading..."
        docker-compose restart web > /dev/null 2>&1
        echo "✅ Reloaded at $(date '+%H:%M:%S')"
    done
fi
