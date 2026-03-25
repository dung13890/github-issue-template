#!/bin/bash
# Install the /issue skill for Claude Code
# Usage: bash install.sh

SKILL_DIR="$HOME/.claude/skills/issue"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Create skill directory
mkdir -p "$SKILL_DIR"

# Copy SKILL.md
cp "$SCRIPT_DIR/SKILL.md" "$SKILL_DIR/SKILL.md"

echo "Installed /issue skill to $SKILL_DIR"
echo ""
echo "Usage: Type /issue in Claude Code to generate AI-optimized GitHub Issues"
echo ""
echo "Optional: Copy issue templates to your repo:"
echo "  cp -r $SCRIPT_DIR/../../.github/ISSUE_TEMPLATE/ your-repo/.github/ISSUE_TEMPLATE/"
