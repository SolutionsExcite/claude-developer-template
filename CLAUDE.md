# Ultimate Claude Code Workspace - Quick Reference

**116+ Expert Subagents Ready to Use**

---

## Instant Start

```bash
# You're already here! Just run:
claude
```

All 116+ subagents are already loaded and ready.

---

## How to Use Subagents

### Ask for Any Expert

```
"Have the backend-engineer design a REST API for user authentication"
"Have the rust-engineer review my async code for performance issues"
"Have the security-auditor check my code for vulnerabilities"
"Have the ml-engineer design a recommendation system"
"Have the devops-engineer set up a Kubernetes cluster"
"Have the python-pro optimize this data processing script"
```

### List Available Subagents

```
"List all available subagents"
"Show me all infrastructure subagents"
"What language specialist subagents do we have?"
"Show me data and AI subagents"
```

### Multi-Agent Workflows

```
"Have the workflow-orchestrator coordinate the backend-engineer,
frontend-engineer, and devops-engineer to build and deploy a web application"

"Have the multi-agent-coordinator manage parallel work between
the api-designer creating endpoints and the security-auditor reviewing them"

"Have the task-distributor split this large codebase refactoring
across multiple language specialist subagents"
```

---

## Available Subagents (116+)

### Core Development (15)
backend-developer, frontend-developer, fullstack-developer, api-designer, mobile-developer, microservices-architect, websocket-engineer, electron-pro, graphql-architect, ui-designer, wordpress-master, and more

### Language Specialists (27)
python-pro, typescript-pro, rust-engineer, golang-pro, java-architect, javascript-pro, csharp-developer, cpp-pro, react-specialist, angular-architect, vue-expert, nextjs-developer, django-developer, flask-developer, spring-boot-engineer, rails-expert, laravel-specialist, php-pro, swift-expert, kotlin-specialist, flutter-expert, dotnet-core-expert, dotnet-framework-4.8-expert, sql-pro, and more

### Infrastructure (13)
devops-engineer, cloud-architect, kubernetes-specialist, terraform-engineer, sre-engineer, platform-engineer, network-engineer, deployment-engineer, docker-specialist, database-administrator, security-engineer, incident-responder, devops-incident-responder

### Quality & Security (13)
code-reviewer, security-auditor, test-automator, qa-expert, penetration-tester, debugger, error-detective, compliance-auditor, chaos-engineer, performance-engineer, architect-reviewer, accessibility-tester, and more

### Data & AI (13)
ml-engineer, data-engineer, ai-engineer, data-scientist, data-analyst, llm-architect, nlp-engineer, mlops-engineer, machine-learning-engineer, postgres-pro, database-optimizer, prompt-engineer, and more

### Developer Experience (11)
documentation-engineer, dx-optimizer, build-engineer, dependency-manager, tooling-engineer, cli-developer, git-workflow-manager, refactoring-specialist, legacy-modernizer, mcp-developer, and more

### Specialized Domains (6)
blockchain-developer, game-developer, iot-engineer, fintech-engineer, embedded-systems, api-documenter

### Business & Product (6)
product-manager, business-analyst, project-manager, tech-writer, ux-designer, content-marketer

### Meta-Orchestration (8)
workflow-orchestrator, multi-agent-coordinator, task-distributor, agent-organizer, context-manager, error-coordinator, knowledge-synthesizer, performance-monitor

### Research & Analysis (4)
research-analyst, trend-analyst, search-specialist, competitive-analyst

**PLUS**: documentation-assistant for smart knowledge retrieval

---

## Common Workflows

### Build a Web App
```
"Have the fullstack-developer design a Next.js application with
authentication, database integration, and API endpoints"

Uses: fullstack-developer, nextjs-developer, postgres-pro, api-designer
```

### Code Review
```
"Have the code-reviewer and security-auditor review my authentication
implementation for security issues and code quality"

Uses: code-reviewer, security-auditor
```

### Infrastructure Setup
```
"Have the devops-engineer set up a Kubernetes cluster with Terraform
and configure CI/CD pipelines"

Uses: devops-engineer, kubernetes-specialist, terraform-engineer
```

### ML/AI Project
```
"Have the ml-engineer design a machine learning pipeline for
recommendation systems with Python and proper data engineering"

Uses: ml-engineer, python-pro, data-engineer, mlops-engineer
```

### Performance Optimization
```
"Have the performance-engineer analyze my application and suggest
optimizations, then have the rust-engineer implement critical paths in Rust"

Uses: performance-engineer, rust-engineer, performance-monitor
```

---

## Project Structure

```
/workspace/
├── .claude/
│   ├── settings.json         # All subagents auto-loaded
│   ├── agents/               # 116+ subagents here
│   └── knowledge/            # Smart docs
│
├── workspace/                # Your working directory
│   └── [your projects here]
│
├── subagent-library/         # Source (git submodule)
└── CLAUDE.md                 # This file
```

---

## Configuration

### Current Settings (.claude/settings.json)

- **Auto-load**: All 116+ subagents automatically discovered
- **Tools**: Full permissions (except secrets)
- **Security**: Denies `.env`, `*.key`, `*.pem`, `secrets/`

### Customize

Edit `.claude/settings.json` to:
- Restrict tool permissions
- Add custom environment variables
- Configure output style

---

## Docker Usage

```bash
# Using Docker
docker build -t ultimate-claude-workspace .
docker run -it -e ANTHROPIC_API_KEY='your-key' ultimate-claude-workspace claude

# Using docker-compose
export ANTHROPIC_API_KEY='your-key'
docker-compose up
```

---

## Knowledge System

### Smart Documentation Retrieval

```
"Have the documentation-assistant help me configure production settings"
"Have the documentation-assistant show me orchestration patterns"
"Have the documentation-assistant explain how to use subagents"
```

### Knowledge Domains

The workspace includes a knowledge index for:
- Setup & configuration
- Subagent usage
- Workflows & patterns
- Best practices
- Security hardening
- Deployment strategies
- Troubleshooting

---

## Tips & Best Practices

### Be Specific
❌ "Help me with backend"
✅ "Have the backend-engineer design a REST API with JWT authentication"

### Use the Right Expert
- **Code problems** → code-reviewer, debugger, error-detective
- **Security** → security-auditor, penetration-tester
- **Performance** → performance-engineer, performance-monitor
- **Infrastructure** → devops-engineer, cloud-architect, kubernetes-specialist
- **Data/AI** → ml-engineer, data-engineer, llm-architect

### Coordinate Multiple Experts
```
"Have the workflow-orchestrator coordinate:
1. api-designer to design the API
2. backend-engineer to implement it
3. security-auditor to review it
4. test-automator to create tests
5. devops-engineer to deploy it"
```

### Ask Questions
```
"Which subagent should I use for optimizing Python data processing?"
"What's the best approach for setting up microservices architecture?"
"How do I coordinate multiple subagents for a complex project?"
```

---

## Troubleshooting

### List loaded subagents
```
"List all available subagents"
```

### Check if specific subagent exists
```
"Do we have a rust-engineer subagent?"
"Show me all Python-related subagents"
```

### Reload subagents
```bash
# Exit Claude, then:
claude
```

---

## Updating Subagents

```bash
# Get latest from awesome-claude-code-subagents
cd subagent-library/awesome-claude-code-subagents
git pull origin main

# Re-copy to .claude/agents/
cd ../..
cp -r subagent-library/awesome-claude-code-subagents/categories/*/*.md .claude/agents/

# Restart Claude
claude
```

---

## Resources

- Full README: [README.md](README.md)
- [Claude Code Docs](https://docs.anthropic.com/en/docs/claude-code)
- [Subagents Guide](https://docs.anthropic.com/en/docs/claude-code/subagents)
- [awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents)

---

**You have 116+ expert subagents ready. Ask for help on anything.**

**Status**: Production Ready ✅
**Subagents**: 116+
**Updated**: 2025-10-24
