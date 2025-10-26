# Ultimate Claude Code Workspace

**ALL 116+ Expert Subagents Pre-Installed and Ready to Use**

Clone this project, run `claude`, and instantly access every expert subagent from [awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents).

---

## Quick Start (30 Seconds)

```bash
# 1. Clone this repository
git clone <your-repo-url> ultimate-claude-workspace
cd ultimate-claude-workspace

# 2. Initialize subagent library
git submodule update --init --recursive

# 3. Set your API key
export ANTHROPIC_API_KEY='your-api-key-here'

# 4. Start Claude Code
claude

# 5. You now have access to ALL 116+ expert subagents!
```

**That's it.** All subagents are loaded and ready to use.

---

## What You Get

### 🎯 116+ Expert Subagents (10 Categories)

**Every subagent from awesome-claude-code-subagents is pre-installed:**

1. **Core Development** (15 subagents)
   - backend-developer, frontend-developer, fullstack-developer, api-designer, mobile-developer, etc.

2. **Language Specialists** (27 subagents)
   - python-pro, typescript-pro, rust-engineer, golang-pro, java-architect, react-specialist, etc.

3. **Infrastructure** (13 subagents)
   - devops-engineer, cloud-architect, kubernetes-specialist, terraform-engineer, sre-engineer, etc.

4. **Quality & Security** (13 subagents)
   - code-reviewer, security-auditor, test-automator, qa-expert, penetration-tester, etc.

5. **Data & AI** (13 subagents)
   - data-engineer, ml-engineer, ai-engineer, data-scientist, llm-architect, nlp-engineer, etc.

6. **Developer Experience** (11 subagents)
   - documentation-engineer, dx-optimizer, build-engineer, dependency-manager, tooling-engineer, etc.

7. **Specialized Domains** (6 subagents)
   - blockchain-developer, game-developer, iot-engineer, fintech-engineer, embedded-systems, etc.

8. **Business & Product** (6 subagents)
   - product-manager, business-analyst, project-manager, tech-writer, ux-designer, etc.

9. **Meta-Orchestration** (8 subagents)
   - workflow-orchestrator, multi-agent-coordinator, task-distributor, agent-organizer, context-manager, error-coordinator, knowledge-synthesizer, performance-monitor

10. **Research & Analysis** (4 subagents)
    - research-analyst, trend-analyst, search-specialist, competitive-analyst

**PLUS:** Custom documentation-assistant for smart knowledge retrieval

---

## Docker Usage

### Using Dockerfile

```bash
# Build image
docker build -t ultimate-claude-workspace .

# Run with your API key
docker run -it \
  -e ANTHROPIC_API_KEY='your-key' \
  -v $(pwd)/workspace:/workspace/projects \
  ultimate-claude-workspace claude
```

### Using docker-compose

```bash
# Set API key
export ANTHROPIC_API_KEY='your-key'

# Run
docker-compose up

# All 116+ subagents ready to use
```

---

## How to Use Subagents

### Ask for Expert Help

Simply say what you need:

```
"Have the backend-engineer help me design a REST API"
"Have the rust-engineer review my async code"
"Have the security-auditor check for vulnerabilities"
"Have the ml-engineer design a recommendation system"
"Have the devops-engineer set up a CI/CD pipeline"
```

### List Available Subagents

```
"List all available subagents"
"Show me infrastructure subagents"
"What language specialists do we have?"
```

### Multi-Agent Coordination

```
"Have the workflow-orchestrator coordinate the backend-engineer,
frontend-engineer, and devops-engineer to build and deploy a web app"

"Have the multi-agent-coordinator manage parallel work between
the api-designer and the security-auditor"
```

---

## Project Structure

```
ultimate-claude-workspace/
│
├── .claude/
│   ├── settings.json              # Configured for all subagents
│   ├── agents/                    # 116+ subagents ready to use
│   │   ├── backend-developer.md
│   │   ├── frontend-developer.md
│   │   ├── rust-engineer.md
│   │   ├── security-auditor.md
│   │   ├── ml-engineer.md
│   │   ├── workflow-orchestrator.md
│   │   └── ... (112 more)
│   └── knowledge/
│       ├── index.json             # Knowledge domain mapping
│       └── shared-context.md      # Common patterns
│
├── subagent-library/
│   └── awesome-claude-code-subagents/  # Git submodule (source)
│
├── workspace/                     # Your working directory
│
├── Dockerfile                     # Docker container
├── docker-compose.yml             # Docker Compose config
├── CLAUDE.md                      # Quick reference
└── README.md                      # This file
```

---

## Configuration

### .claude/settings.json

Pre-configured with:
- ✅ Auto-discovery of all 116+ subagents
- ✅ Full tool permissions (allowlist: all, denylist: secrets)
- ✅ Optimized for expert advice across all domains

### Security

Default security:
- ❌ Denied: `.env`, `*.key`, `*.pem`, `secrets/`
- ✅ Allowed: Everything else (you're the expert)

**Customize** `.claude/settings.json` to restrict further if needed.

---

## Example Use Cases

### Full-Stack Development
```
"Have the fullstack-developer design a Next.js app with PostgreSQL"
→ Uses: fullstack-developer, postgres-pro, nextjs-developer
```

### Infrastructure Setup
```
"Have the devops-engineer set up Kubernetes with Terraform"
→ Uses: devops-engineer, kubernetes-specialist, terraform-engineer
```

### Code Review & Security
```
"Have the code-reviewer and security-auditor review my authentication code"
→ Uses: code-reviewer, security-auditor
```

### ML/AI Project
```
"Have the ml-engineer design a recommendation engine with Python"
→ Uses: ml-engineer, python-pro, data-engineer
```

### Complex Orchestration
```
"Have the workflow-orchestrator coordinate a multi-stage deployment
involving backend, frontend, and infrastructure teams"
→ Uses: workflow-orchestrator + multiple specialist subagents
```

---

## Subagent Categories Quick Reference

| Category | Count | Key Subagents |
|----------|-------|---------------|
| Core Development | 15 | backend-developer, frontend-developer, api-designer |
| Language Specialists | 27 | python-pro, rust-engineer, typescript-pro, golang-pro |
| Infrastructure | 13 | devops-engineer, cloud-architect, kubernetes-specialist |
| Quality & Security | 13 | code-reviewer, security-auditor, test-automator |
| Data & AI | 13 | ml-engineer, data-engineer, llm-architect |
| Developer Experience | 11 | documentation-engineer, build-engineer, tooling-engineer |
| Specialized Domains | 6 | blockchain-developer, game-developer, iot-engineer |
| Business & Product | 6 | product-manager, business-analyst, ux-designer |
| Meta-Orchestration | 8 | workflow-orchestrator, multi-agent-coordinator |
| Research & Analysis | 4 | research-analyst, trend-analyst |

**Total**: 116+ expert subagents

---

## Advanced Features

### Knowledge Index
- Smart documentation retrieval
- On-demand knowledge loading
- Domain-specific context

### Shared Context
- Common patterns loaded once
- Reused across all subagents
- Token-efficient

### Documentation Assistant
- Ask for help configuring anything
- Smart retrieval of relevant docs
- Minimal token usage

---

## Why This Project?

### Problem
Setting up Claude Code with expert subagents is manual and time-consuming.

### Solution
**Clone this repo and you're done.**

- ✅ All 116+ subagents pre-installed
- ✅ Configured for best practices
- ✅ Ready to use immediately
- ✅ Docker-ready for instant deployment
- ✅ No setup, no configuration, just `claude`

---

## Updating Subagents

To get the latest subagents from awesome-claude-code-subagents:

```bash
# Update submodule
cd subagent-library/awesome-claude-code-subagents
git pull origin main

# Re-copy to .claude/agents/
cd ../..
cp -r subagent-library/awesome-claude-code-subagents/categories/*/*.md .claude/agents/

# Restart Claude
claude
```

---

## Contributing

This project is a **ready-to-use workspace**. Contributions welcome:

1. Fork this repository
2. Make improvements to configuration or documentation
3. Submit pull request

**For new subagents**: Contribute to [awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) directly.

---

## Requirements

- Node.js 18+ (for Claude Code CLI)
- Git (for submodule)
- Anthropic API key
- **OR** Docker (if using containers)

---

## Troubleshooting

### Subagents not loading
```bash
# Re-initialize submodule
git submodule update --init --recursive

# Verify subagents exist
ls -1 .claude/agents/*.md | wc -l
# Should show 116+
```

### Claude Code not finding subagents
```bash
# Check settings
cat .claude/settings.json

# Verify agents.discovery.paths includes ".claude/agents"
# Verify agents.discovery.autoLoad is true
```

### Docker issues
```bash
# Rebuild image
docker build --no-cache -t ultimate-claude-workspace .

# Check API key is set
echo $ANTHROPIC_API_KEY
```

---

## Resources

- [Claude Code Documentation](https://docs.anthropic.com/en/docs/claude-code)
- [Subagents Guide](https://docs.anthropic.com/en/docs/claude-code/subagents)
- [awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents)

---

## License

MIT License

---

## Acknowledgments

- **[awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents)** - All 116+ expert subagents
- **Anthropic** - Claude Code platform
- **Community** - For battle-testing these subagents

---

**Clone. Run `claude`. Get expert help on anything.**

**Last Updated**: 2025-10-24
**Subagents**: 116+
**Status**: Production Ready ✅
