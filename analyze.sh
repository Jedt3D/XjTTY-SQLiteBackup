#!/bin/bash
# analyze.sh — Project-local wrapper for XjTTY-SQLiteBackup

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_FILE="$PROJECT_DIR/XjTTY-SQLiteBackup.xojo_project"
ERRORS_FILE="$PROJECT_DIR/errors.txt"
XOJO_SH="$PROJECT_DIR/xojo.sh"

# Fallback: look one level up for xojo_run/xojo.sh
if [ ! -f "$XOJO_SH" ]; then
    XOJO_SH="$(dirname "$PROJECT_DIR")/xojo_run/xojo.sh"
fi

COMMAND="${1:-analyze}"

case "$COMMAND" in
    analyze)
        if [ -f "$XOJO_SH" ]; then
            echo "Triggering analysis in Xojo IDE..."
            bash "$XOJO_SH" analyze "$PROJECT_FILE"
            echo "Done. Now in Xojo: right-click Issues panel → Copy All, then run: ./analyze.sh save"
        else
            echo "xojo.sh not found. Please open the project in Xojo and press Cmd+Shift+K to analyze."
            echo "Then right-click Issues panel → Copy All, and run: ./analyze.sh save"
        fi
        ;;
    save)
        CLIP="$(pbpaste 2>/dev/null)"
        if [ -z "$CLIP" ]; then
            echo "Clipboard is empty — no errors captured."
            echo "Hint: In Xojo, right-click the Issues panel and choose 'Copy All' first."
        else
            echo "$CLIP" > "$ERRORS_FILE"
            LINE_COUNT=$(echo "$CLIP" | wc -l | tr -d ' ')
            echo "Saved $LINE_COUNT lines to errors.txt"
        fi
        ;;
    clear)
        > "$ERRORS_FILE"
        echo "errors.txt cleared (clean build)."
        ;;
    show)
        if [ -f "$ERRORS_FILE" ] && [ -s "$ERRORS_FILE" ]; then
            cat "$ERRORS_FILE"
        else
            echo "No errors on file."
        fi
        ;;
    *)
        echo "Usage: ./analyze.sh [analyze|save|clear|show]"
        exit 1
        ;;
esac
