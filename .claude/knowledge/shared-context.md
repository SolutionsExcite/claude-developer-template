# Shared Context for Claude Code Templates

**Purpose**: Common patterns and knowledge loaded once per session to reduce token duplication across subagents.

**Token Budget**: ~800 tokens (loaded once, shared by all subagents)

---

## Claude Code Execution Loop

The canonical Claude Code workflow:

```
1. Discover  → Explore codebase, understand context
2. Plan      → Break down task, create execution strategy
3. Execute   → Implement changes using tools
4. Verify    → Test, validate, ensure correctness
5. Commit    → Save changes with clear commit messages
```

**Best Practice**: Follow this loop for all non-trivial tasks. Skip planning for simple 1-step operations.

---

## Core Principles

### 1. Subagent Immutability
- **Never modify** `subagent-library/awesome-claude-code-subagents/`
- All subagents are immutable, sourced from upstream
- Improvements go to upstream repository via PR

### 2. Least-Privilege Security
- Tool permissions via allowlist/denylist in `.claude/settings.json`
- Default deny for sensitive paths: `.env`, `*.key`, `*.pem`, `secrets/`
- Explicit allow for project-specific paths

### 3. Token Efficiency
- Load only necessary documentation
- Use knowledge index for targeted retrieval
- Shared context reduces per-subagent duplication
- Progressive loading: minimal → detailed as needed

### 4. GitOps Configuration
- All configuration version-controlled
- Settings in `.claude/settings.json`
- Environment variables in `.env` (not committed)
- Template configs in `template-config.json`

---

## Common Tool Patterns

### File Operations
```json
{
  "allowlist": [
    {"tool": "file_operations", "patterns": [
      "read:**/*.{md,json,yaml}",
      "write:output/**/*",
      "write:logs/**/*"
    ]}
  ],
  "denylist": [
    {"tool": "*", "patterns": [
      "**/.env",
      "**/*.key",
      "**/*.pem"
    ]}
  ]
}
```

### Bash Operations
- **Allowed**: `git status`, `git log`, `ls`, `cat *.md`
- **Restricted**: `rm -rf`, `chmod 777`, `sudo`
- **Denied**: Operations on sensitive files

---

## Project Structure Standards

### Template Repository Structure
```
claude-code-templates/
├── CLAUDE.md                    # Concise quick-start (< 300 lines)
├── README.md                    # Repository landing page
├── templates/                   # Project archetypes
├── subagent-library/            # Git submodule (immutable)
├── scripts/                     # Shared tools
└── docs/                        # Global documentation
```

### Generated Project Structure
```
my-new-project/
├── .claude/
│   ├── settings.json           # Claude Code configuration
│   ├── agents/                 # Project-specific subagents
│   └── knowledge/              # Documentation index
├── docs/                       # Project documentation
├── scripts/                    # Local utility scripts
└── README.md                   # Project quick-start
```

---

## Subagent Usage Patterns

### Invocation Format
```
"Have the <subagent-name> subagent <task description>"
```

**Examples**:
- "Have the workflow-orchestrator subagent design a CI/CD pipeline"
- "Have the documentation-assistant subagent help me configure production settings"
- "Have the backend-engineer subagent implement user authentication"

### Subagent Discovery
```bash
# List all available subagents
./scripts/list-available-subagents.sh

# Filter by category
./scripts/list-available-subagents.sh --category 09-meta-orchestration

# Search for specific capability
./scripts/list-available-subagents.sh --search backend
```

---

## Documentation Retrieval Strategy

### Progressive Loading
1. **Initial**: Load CLAUDE.md (~2,400 tokens)
2. **On-Demand**: Load specific domain when needed (~800-2,000 tokens)
3. **Drill-Down**: Load detailed sections if initial context insufficient

### Knowledge Index Usage
```
User Intent           → Knowledge Domain       → Files Loaded
-----------------------------------------------------------------
"How do I set up?"    → setup                  → CLAUDE.md, README.md
"Add a subagent"      → subagents              → docs/subagent-catalog.md
"Configure prod"      → configuration          → docs/configuration.md
"Deploy"              → deployment             → docs/operations/deployment.md
"Troubleshoot error"  → troubleshooting        → docs/operations/troubleshooting.md
```

---

## Git Workflow Standards

### Commit Message Format
```
<type>: <subject>

<body>

<footer>
```

**Types**: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`

**Footer** (automated commits):
```
Generated with Claude Code
```

**Never include**: Vendor attributions in automated commits

### Branch Strategy
- `main`: Production-ready code
- `develop`: Integration branch (if used)
- `feature/*`: Feature development
- `fix/*`: Bug fixes

---

## Security Best Practices

### Secret Management
1. **Never commit**: `.env`, `*.key`, `*.pem`, `credentials.json`
2. **Use environment variables**: `export ANTHROPIC_API_KEY='...'`
3. **Git hooks**: Pre-commit checks for sensitive data
4. **Tool permissions**: Deny list for secret paths

### Tool Permission Hierarchy
1. **Default Deny**: No tool access unless explicitly allowed
2. **Path-Based Allow**: `write:output/**/*` (specific paths only)
3. **Pattern-Based Deny**: `**/.env` (override allows)

---

## Common Workflows

### Initialize New Project
```bash
./scripts/init-claude-project.sh \
  --template orchestration-project \
  --name my-new-project
```

### Add Subagent to Project
```bash
./scripts/add-subagent.sh <subagent-name>
```

### Update Subagent Library
```bash
./scripts/update-subagent-library.sh --update
```

### Validate Project Configuration
```bash
./scripts/validate-project.sh
```

---

## Error Handling Patterns

### Common Errors & Solutions

| Error | Cause | Solution |
|-------|-------|----------|
| Subagent not found | Library not initialized | `git submodule update --init --recursive` |
| Permission denied | Tool not in allowlist | Update `.claude/settings.json` |
| Settings invalid JSON | Syntax error | Validate with `jq empty .claude/settings.json` |
| Template not found | Wrong template name | Use `--list-templates` to see available |

---

## Performance Optimization

### Token Usage Optimization
- **Avoid**: Loading full documentation upfront
- **Prefer**: Knowledge index + on-demand retrieval
- **Cache**: High-priority domains (setup, templates)
- **Measure**: Use token tracking to validate efficiency

### Subagent Context Optimization
- **Shared context**: Load common patterns once (~800 tokens)
- **Subagent-specific**: Only unique context (~400 tokens)
- **Total saving**: 58% vs. full context per subagent

---

## References

### External Documentation
- [Claude Code Official Docs](https://docs.anthropic.com/en/docs/claude-code)
- [Subagents Guide](https://docs.anthropic.com/en/docs/claude-code/subagents)
- [awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents)

### Internal Documentation
- CLAUDE.md - Quick-start guide
- README.md - Repository overview
- TOKEN-EFFICIENCY-ANALYSIS.md - Token optimization details
- docs/ - Comprehensive guides

---

**Usage**: This shared context is loaded once at session start and referenced by all subagents. Each subagent then loads only its specific delta (tools, specialized patterns, examples).

**Estimated Token Count**: ~800 tokens
**Frequency**: Once per session
**Shared by**: All subagents in project
**Savings**: 58% vs. full context duplication
