#!/bin/bash
# Install all AI ticket skills for Claude Code
# Usage: bash install.sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Installing AI ticket skills..."
echo ""

# Install /issue skill
bash "$SCRIPT_DIR/skills/issue/install.sh"

# Install /review-issue skill
bash "$SCRIPT_DIR/skills/review-issue/install.sh"

echo ""
echo "All skills installed!"
echo ""
echo "Commands:"
echo "  /issue          — Generate an AI-optimized GitHub Issue from a description"
echo "  /review-issue   — Review an existing issue for AI-readiness and fix gaps"
echo ""
echo "Templates: cp -r $SCRIPT_DIR/templates/.github/ your-repo/.github/"
