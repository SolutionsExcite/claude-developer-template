#!/usr/bin/env bash
#
# Enterprise Claude Orchestration - Project Initialization Script
# Creates directory structure, initializes git submodules, copies subagents, generates config
#
# Usage: ./scripts/init-project.sh
# Expected execution time: < 5 minutes

set -euo pipefail

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Project root detection
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

log_info "Enterprise Claude Orchestration - Project Initialization"
log_info "Project root: $PROJECT_ROOT"
echo ""

# Step 1: Create directory structure
log_info "Step 1/7: Creating directory structure..."
mkdir -p .claude/agents
mkdir -p orchestrator-core
mkdir -p infrastructure/{docker,systemd,k8s}
mkdir -p scripts
mkdir -p tests/{unit,integration,e2e}
mkdir -p docs/adr
mkdir -p knowledge-base/{patterns,templates,workflows}
mkdir -p global-config/{production,staging,development}/claude
mkdir -p logs
mkdir -p data/state
mkdir -p output
log_success "Directory structure created"

# Step 2: Initialize git submodules
log_info "Step 2/7: Initializing git submodules..."
if [ -d "subagent-library/awesome-claude-code-subagents/.git" ]; then
    log_warn "Submodule already exists, updating..."
    git submodule update --init --recursive
else
    log_info "Submodule not found as git submodule, checking direct clone..."
    if [ ! -d "subagent-library/awesome-claude-code-subagents" ]; then
        log_info "Cloning awesome-claude-code-subagents repository..."
        mkdir -p subagent-library
        git clone https://github.com/VoltAgent/awesome-claude-code-subagents.git \
            subagent-library/awesome-claude-code-subagents
    fi
fi
log_success "Subagent library ready"

# Step 3: Copy orchestration subagents (immutable)
log_info "Step 3/7: Copying orchestration subagents to .claude/agents/..."
SUBAGENT_SOURCE="subagent-library/awesome-claude-code-subagents/categories/09-meta-orchestration"
if [ ! -d "$SUBAGENT_SOURCE" ]; then
    log_error "Orchestration subagents not found at: $SUBAGENT_SOURCE"
    exit 1
fi

cp "$SUBAGENT_SOURCE"/*.md .claude/agents/
SUBAGENT_COUNT=$(ls -1 .claude/agents/*.md 2>/dev/null | wc -l)
log_success "Copied $SUBAGENT_COUNT orchestration subagent files"

# Step 4: Generate .claude/settings.json (development configuration)
log_info "Step 4/7: Generating .claude/settings.json..."
cat > .claude/settings.json <<'EOF'
{
  "version": "1.0",
  "project": {
    "name": "enterprise-orchestrator",
    "root": "."
  },
  "agents": {
    "discovery": {
      "paths": [".claude/agents"],
      "autoLoad": true
    }
  },
  "tools": {
    "allowlist": [
      {
        "tool": "bash",
        "patterns": [
          "read:**/*.md",
          "ls:**/*",
          "cat:**/*.json",
          "git:status",
          "git:log"
        ]
      },
      {
        "tool": "file_operations",
        "patterns": [
          "read:**/*.md",
          "read:**/*.json",
          "read:**/*.yaml",
          "write:output/**/*",
          "write:logs/**/*",
          "write:data/state/**/*"
        ]
      }
    ],
    "denylist": [
      {
        "tool": "*",
        "patterns": [
          "**/.env",
          "**/*.key",
          "**/*.pem",
          "**/secrets/**/*"
        ]
      }
    ]
  },
  "env": {
    "ORCHESTRATOR_ROOT": "${CLAUDE_PROJECT_DIR}",
    "KNOWLEDGE_BASE": "${CLAUDE_PROJECT_DIR}/knowledge-base",
    "PROJECTS_DIR": "${CLAUDE_PROJECT_DIR}/projects",
    "SUBAGENT_LIBRARY": "${CLAUDE_PROJECT_DIR}/subagent-library/awesome-claude-code-subagents"
  },
  "outputStyle": "Concise"
}
EOF
log_success "Generated .claude/settings.json"

# Step 5: Generate production configuration template
log_info "Step 5/7: Generating production configuration template..."
cat > global-config/production/claude/settings.json <<'EOF'
{
  "version": "1.0",
  "project": {
    "name": "enterprise-orchestrator-production",
    "root": "/opt/claude-orchestrator/orchestrator-core"
  },
  "agents": {
    "discovery": {
      "paths": ["/opt/claude-orchestrator/orchestrator-core/.claude/agents"],
      "autoLoad": true
    },
    "execution": {
      "maxConcurrent": 5,
      "timeoutSeconds": 300
    }
  },
  "tools": {
    "allowlist": [
      {
        "tool": "bash",
        "patterns": [
          "read:**/*.md",
          "git:status"
        ]
      },
      {
        "tool": "file_operations",
        "patterns": [
          "read:**/*.md",
          "write:/opt/claude-orchestrator/logs/**/*",
          "write:/opt/claude-orchestrator/data/state/**/*"
        ]
      }
    ],
    "denylist": [
      {
        "tool": "bash",
        "patterns": [
          "rm:**/*",
          "chmod:**/*",
          "sudo:**/*"
        ]
      }
    ]
  },
  "security": {
    "auditLog": true,
    "auditLogPath": "/opt/claude-orchestrator/logs/audit.jsonl"
  },
  "env": {
    "ORCHESTRATOR_ROOT": "/opt/claude-orchestrator",
    "ENVIRONMENT": "production"
  }
}
EOF
log_success "Generated production configuration template"

# Step 6: Validate configuration
log_info "Step 6/7: Validating configuration..."
if command -v jq &> /dev/null; then
    jq empty .claude/settings.json 2>/dev/null && log_success "Configuration JSON is valid" || {
        log_error "Configuration JSON is invalid"
        exit 1
    }
else
    log_warn "jq not installed, skipping JSON validation"
fi

# Step 7: Create placeholder files
log_info "Step 7/7: Creating placeholder files..."
touch logs/.gitkeep
touch data/state/.gitkeep
touch output/.gitkeep
log_success "Placeholder files created"

# Summary
echo ""
log_success "========================================="
log_success "Project initialization complete!"
log_success "========================================="
echo ""
log_info "Next steps:"
echo "  1. Set your Anthropic API key:"
echo "     export ANTHROPIC_API_KEY='your-api-key-here'"
echo ""
echo "  2. Start Claude Code:"
echo "     claude"
echo ""
echo "  3. Verify orchestration subagents are loaded:"
echo "     In Claude chat, type: /agents"
echo "     Expected: 8+ orchestration subagents listed"
echo ""
log_info "Orchestration subagents available:"
ls -1 .claude/agents/*.md | xargs -n1 basename | sed 's/.md$//' | sed 's/^/  - /'
echo ""
log_info "For detailed onboarding, see: docs/developer-onboarding.md"
