#!/bin/bash

# Verification: Agent Spawn Tools
# Ensures every agent that delegates to other agents is granted the Agent tool

TEST_NAME="Agent Spawn Tools Verification"
PASS_COUNT=0
FAIL_COUNT=0

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

pass_test() {
    echo -e "${GREEN}✓${NC} $1"
    PASS_COUNT=$((PASS_COUNT + 1))
}

fail_test() {
    echo -e "${RED}✗${NC} $1: $2"
    FAIL_COUNT=$((FAIL_COUNT + 1))
}

echo "=== Verification: $TEST_NAME ==="
echo ""

# Navigate to repository root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

# Agents whose instructions require them to spawn other agents
DELEGATING_AGENTS=(interviewer pm pm-reviewer)

for agent_name in "${DELEGATING_AGENTS[@]}"; do
    agent_file=".claude/plugins/karimo/agents/${agent_name}.md"

    if [ ! -f "$agent_file" ]; then
        fail_test "${agent_name}.md" "Agent file not found at $agent_file"
        continue
    fi

    # Read the tools line from the frontmatter block only, not from the body
    tools_line=$(awk '/^---$/ { delimiter_count++; next } delimiter_count == 1 && /^tools:/' "$agent_file")

    if echo "$tools_line" | grep -qw "Agent"; then
        pass_test "${agent_name}.md grants the Agent tool"
    else
        fail_test "${agent_name}.md" "Delegates to other agents, but 'tools:' does not include Agent"
    fi
done

# Summary
echo ""
echo "=== Verification Summary ==="
echo -e "Passed: ${GREEN}$PASS_COUNT${NC}"
echo -e "Failed: ${RED}$FAIL_COUNT${NC}"

if [ $FAIL_COUNT -eq 0 ]; then
    echo -e "${GREEN}All delegating agents can spawn agents!${NC}"
    exit 0
else
    echo -e "${RED}Some delegating agents cannot spawn agents.${NC}"
    exit 1
fi
