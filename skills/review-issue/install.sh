#!/bin/bash
# Install the /review-issue skill for Claude Code
# Usage: bash install.sh

SKILL_DIR="$HOME/.claude/skills/review-issue"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Create skill directory
mkdir -p "$SKILL_DIR"

# Copy SKILL.md
cp "$SCRIPT_DIR/SKILL.md" "$SKILL_DIR/SKILL.md"

echo "Installed /review-issue skill to $SKILL_DIR"
echo ""
echo "Usage: Type /review-issue #42 in Claude Code to review an issue's AI-readiness"
