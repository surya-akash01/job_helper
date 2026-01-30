#!/bin/bash

# ClawdBot Automation Setup
# This script creates a macOS Launch Agent to run the job scraper daily at 9:00 AM.

# Define variables
PLIST_NAME="com.jobhelper.daily.plist"
Generate_PLIST_PATH="$HOME/Library/LaunchAgents/$PLIST_NAME"
CURRENT_DIR="$(cd "$(dirname "$0")" && pwd)"
PYTHON_PATH="$(which python3)"
SCRAPER_SCRIPT="$CURRENT_DIR/scrapper/run_job_search.py"
LOG_FILE="$CURRENT_DIR/scrapper/automation.log"
ERROR_LOG="$CURRENT_DIR/scrapper/automation_error.log"

echo "------------------------------------------------"
echo "🤖 Job Helper Automation Setup"
echo "------------------------------------------------"
echo "Base Directory: $CURRENT_DIR"
echo "Python Path:    $PYTHON_PATH"
echo "Script Path:    $SCRAPER_SCRIPT"
echo "------------------------------------------------"

# Verify script exists
if [ ! -f "$SCRAPER_SCRIPT" ]; then
    echo "❌ Error: Scraper script not found at $SCRAPER_SCRIPT"
    exit 1
fi

# Cleanup Legacy Agents (ClawdBot)
echo "🧹 Checking for legacy agents..."
LEGACY_PLISTS=("com.clawdbot.daily.plist" "com.clawdbot.jobscraper.plist")
for LEGACY in "${LEGACY_PLISTS[@]}"; do
    LEGACY_PATH="$HOME/Library/LaunchAgents/$LEGACY"
    if [ -f "$LEGACY_PATH" ]; then
        echo "   - Removing old agent: $LEGACY"
        launchctl bootout gui/$(id -u) "$LEGACY_PATH" 2>/dev/null || true
        rm "$LEGACY_PATH"
    fi
done

# Create the Plist content
# We use a heredoc to write the file content
cat <<EOF > "$Generate_PLIST_PATH"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.jobhelper.daily</string>

    <key>ProgramArguments</key>
    <array>
        <string>$PYTHON_PATH</string>
        <string>-u</string>
        <string>$SCRAPER_SCRIPT</string>
    </array>

    <key>WorkingDirectory</key>
    <string>$CURRENT_DIR/scrapper</string>

    <key>StandardOutPath</key>
    <string>$LOG_FILE</string>

    <key>StandardErrorPath</key>
    <string>$ERROR_LOG</string>

    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>9</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>

    <key>RunAtLoad</key>
    <false/>
</dict>
</plist>
EOF

echo "✅ Created Launch Agent at: $Generate_PLIST_PATH"

# Unload existing agent if it exists (to ignore errors if it doesn't)
launchctl bootout gui/$(id -u) "$Generate_PLIST_PATH" 2>/dev/null || true

# Load the new agent
launchctl bootstrap gui/$(id -u) "$Generate_PLIST_PATH"

if [ $? -eq 0 ]; then
    echo "✅ Successfully loaded Launch Agent!"
    echo "📅 The scraper will now run every day at 9:00 AM."
    echo "   Logs will be saved to: scrapper/automation.log"
else
    echo "❌ Failed to load Launch Agent."
fi

echo "------------------------------------------------"
echo "To uninstall, run:"
echo "launchctl bootout gui/\$(id -u) \"$Generate_PLIST_PATH\""
echo "rm \"$Generate_PLIST_PATH\""
echo "------------------------------------------------"
