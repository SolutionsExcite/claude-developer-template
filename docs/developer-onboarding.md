# Developer Onboarding Guide
## Enterprise Claude Code Orchestration System

**Target**: Working development environment in < 30 minutes
**Last Updated**: 2025-10-21
**Prerequisites**: Git, Docker (optional), Anthropic API key

---

## Table of Contents

1. [Quick Start (Local)](#quick-start-local)
2. [Quick Start (Docker)](#quick-start-docker)
3. [Project Architecture Overview](#project-architecture-overview)
4. [Available Orchestration Subagents](#available-orchestration-subagents)
5. [Development Workflow](#development-workflow)
6. [Troubleshooting](#troubleshooting)
7. [Next Steps](#next-steps)

---

## Quick Start (Local)

### Prerequisites

- **Claude Code CLI**: Install from https://docs.anthropic.com/en/docs/claude-code/installation
- **Anthropic API Key**: Get from https://console.anthropic.com/
- **Git**: Version 2.0+
- **Python**: 3.11+ (for orchestrator wrapper, optional)
- **jq**: For JSON validation (optional)

### 5-Step Setup

```bash
# 1. Clone repository
git clone <your-orchestrator-repo> enterprise-claude-orchestration
cd enterprise-claude-orchestration

# 2. Run initialization script
./scripts/init-project.sh
# Expected output: "Project initialization complete!" in < 5 minutes

# 3. Configure Anthropic API key
export ANTHROPIC_API_KEY='your-api-key-here'
# Add to ~/.bashrc or ~/.zshrc for persistence

# 4. Start Claude Code
claude
# Claude Code CLI should start in the project directory

# 5. Verify subagents are loaded
# In Claude chat, type:
/agents

# Expected output: List of 8+ orchestration subagents:
# - workflow-orchestrator
# - multi-agent-coordinator
# - task-distributor
# - agent-organizer
# - context-manager
# - error-coordinator
# - knowledge-synthesizer
# - performance-monitor
```

### Validation

Test orchestration by asking Claude:

```
"Have the workflow-orchestrator subagent design a deployment workflow
for a microservices application with 3 services"
```

**Expected behavior**: Claude invokes the workflow-orchestrator subagent, which returns a structured workflow with phases, states, and transitions.

---

## Quick Start (Docker)

### Prerequisites

- **Docker**: Version 20.0+
- **Anthropic API Key**: Get from https://console.anthropic.com/

### 3-Step Setup

```bash
# 1. Build development container
docker build -t claude-orchestrator:dev \
    -f infrastructure/docker/Dockerfile.dev .
# Expected: Image size ~500MB, build time ~5 minutes

# 2. Run container with volume mounts
docker run -it \
    -v $(pwd):/workspace \
    -e ANTHROPIC_API_KEY=$ANTHROPIC_API_KEY \
    --name claude-orchestrator-dev \
    claude-orchestrator:dev

# 3. Inside container, start Claude Code
claude
# Then: /agents to verify subagents
```

### Container Features

- **Non-root user**: Runs as `claude` user (UID 1000)
- **Pre-installed tools**: Python 3.11, pytest, jq, git
- **Persistent storage**: /workspace mounted to host
- **Automatic cleanup**: Remove with `docker rm claude-orchestrator-dev`

---

## Project Architecture Overview

### Directory Structure

```
enterprise-claude-orchestration/
├── .claude/
│   ├── settings.json                 # Project configuration (editable)
│   └── agents/                       # Orchestration subagents (immutable copies)
│       ├── workflow-orchestrator.md
│       ├── multi-agent-coordinator.md
│       ├── task-distributor.md
│       ├── agent-organizer.md
│       ├── context-manager.md
│       ├── error-coordinator.md
│       ├── knowledge-synthesizer.md
│       └── performance-monitor.md
│
├── subagent-library/
│   └── awesome-claude-code-subagents/   # Git submodule (IMMUTABLE)
│       └── categories/
│           └── 09-meta-orchestration/   # Source of truth
│
├── orchestrator-core/                   # Custom orchestrator code
│   ├── orchestrator_wrapper.py          # Python wrapper (Phase 3)
│   └── monitoring.py                    # Logging & metrics (Phase 6)
│
├── infrastructure/                      # Deployment infrastructure
│   ├── docker/
│   │   ├── Dockerfile.dev               # Development container
│   │   └── Dockerfile.prod              # Production container (Phase 6)
│   ├── systemd/
│   │   └── claude-orchestrator.service  # Systemd service (Phase 6)
│   └── k8s/                             # Kubernetes manifests (future)
│
├── scripts/
│   ├── init-project.sh                  # Project initialization ✅
│   └── validate-config.sh               # Config validation (Phase 2)
│
├── tests/                               # Testing suite (Phase 4)
│   ├── unit/
│   ├── integration/
│   └── e2e/
│
├── global-config/                       # Environment-specific configs
│   ├── production/claude/settings.json
│   ├── staging/claude/settings.json
│   └── development/claude/settings.json
│
├── docs/
│   ├── developer-onboarding.md          # This file ✅
│   ├── architecture.md                  # System design (Phase 7)
│   ├── runbook.md                       # Operations guide (Phase 7)
│   └── adr/                             # Architectural decisions (Phase 7)
│
└── knowledge-base/                      # Reusable patterns
    ├── patterns/                        # Common orchestration patterns
    ├── templates/                       # Project templates
    └── workflows/                       # Example workflows
```

### Key Principles

#### 1. Immutability of Subagents

**awesome-claude-code-subagents** are community-maintained, battle-tested assets.

✅ **Allowed**:
- Copy to `.claude/agents/`
- Reference in documentation
- Invoke via Claude Code
- Compose into workflows
- Configure via settings.json

❌ **Forbidden**:
- Edit source files in `subagent-library/`
- Modify prompts or tool lists
- Change subagent behavior directly

**Improvement workflow**: Submit PRs to upstream repository

#### 2. Claude-Native Orchestration

- **Main Claude Code session** = orchestrator
- **Subagents** = specialized workers in isolated contexts
- **No external API orchestration**: Claude Code handles lifecycle internally
- **Natural invocation**: "Have X subagent do Y"
- **Explicit invocation**: `/agents` command

#### 3. Configuration Hierarchy

Precedence (highest to lowest):
1. **Project-level**: `.claude/settings.json` (this repository)
2. **Global**: `$CLAUDE_CONFIG_DIR/settings.json` (via env var)
3. **User-level**: `~/.claude/settings.json` (home directory)
4. **Built-in defaults**: Claude Code defaults

**Development**: Use `.claude/settings.json` (version controlled)
**Production**: Use `CLAUDE_CONFIG_DIR=/opt/claude/global-config-prod/claude`

---

## Available Orchestration Subagents

### Core Orchestration (8 Subagents)

| Subagent | Purpose | When to Use |
|----------|---------|-------------|
| **workflow-orchestrator** | Design complex workflows with state machines, BPMN | Multi-phase deployments, approval workflows |
| **multi-agent-coordinator** | Coordinate multiple agents with dependencies | Parallel task execution, inter-agent communication |
| **task-distributor** | Distribute work across resources with load balancing | Large-scale data processing, distributed builds |
| **agent-organizer** | Assemble optimal agent teams based on capabilities | Complex projects requiring multiple specializations |
| **context-manager** | Persist state and share context across invocations | Long-running orchestrations, resume after failure |
| **error-coordinator** | Handle errors with recovery workflows (saga patterns) | Distributed transactions, rollback scenarios |
| **knowledge-synthesizer** | Extract patterns and insights from execution logs | Post-mortem analysis, continuous improvement |
| **performance-monitor** | Collect metrics and optimize orchestration | Performance tuning, bottleneck identification |

### Usage Examples

#### Simple Workflow Design
```
"Have the workflow-orchestrator subagent design a CI/CD pipeline
for a Node.js application with testing, building, and deployment phases"
```

#### Multi-Agent Coordination
```
"Have the multi-agent-coordinator subagent orchestrate a deployment
that requires frontend-build, backend-build, and database-migration
agents running in parallel with proper dependency management"
```

#### Error Recovery
```
"Have the error-coordinator subagent design error handling for a
distributed payment system with compensating transactions for
order-service, payment-service, and inventory-service"
```

---

## Development Workflow

### Phase 1: Local Development (Current Phase) ✅

**Status**: Environment setup complete
**Validation**: Subagents loaded and invocable

**Daily workflow**:
1. Start Claude Code: `claude`
2. Verify subagents: `/agents`
3. Invoke orchestration subagents for task planning
4. Implement workflows based on subagent recommendations
5. Document patterns in `knowledge-base/`

### Phase 2: Integration & Testing (Next Phase)

**Objectives**:
- Validate all 8 subagents structurally
- Test communication protocols
- Configure production settings with least-privilege

**Commands** (to be created):
```bash
./tests/integration/test-subagents.sh
./tests/integration/test-communication-protocol.sh
./scripts/validate-config.sh
```

### Phase 3: Custom Orchestrator Wrapper (Optional)

**Use cases**:
- Automated CI/CD pipelines
- Programmatic API invocation
- Custom workflow logic beyond Claude-native orchestration

**Deliverable**: `orchestrator-core/orchestrator_wrapper.py`

### Phase 4: Testing Suite

**Coverage targets**:
- Unit tests: >80% coverage
- Integration tests: All subagent interactions
- E2E tests: Full orchestration scenarios

### Phase 5: CI/CD Automation

**GitHub Actions pipelines**:
- Configuration validation on every commit
- Automated testing
- Security scanning
- Container image builds

### Phase 6: Production Deployment

**Infrastructure**:
- Systemd service with security hardening
- Prometheus metrics exporter
- Structured JSON logging (audit.jsonl, metrics.jsonl)
- Non-root execution with resource limits

### Phase 7: Documentation & Handover

**Deliverables**:
- Architecture documentation
- Operational runbook with incident response
- Contribution guidelines
- Architectural Decision Records (ADRs)

---

## Troubleshooting

### Issue: Subagents not visible with `/agents`

**Symptoms**: `/agents` command shows no orchestration subagents

**Diagnosis**:
```bash
# Check if subagents exist
ls -la .claude/agents/*.md

# Verify settings.json
cat .claude/settings.json | jq '.agents.discovery'
```

**Resolution**:
```bash
# Re-run initialization
./scripts/init-project.sh

# Restart Claude Code
exit  # from Claude
claude
```

### Issue: "Permission denied" when invoking subagents

**Symptoms**: Subagent invocation fails with permission errors

**Diagnosis**: Check allowlist in `.claude/settings.json`

**Resolution**: Ensure required tools are in allowlist:
```json
{
  "tools": {
    "allowlist": [
      {"tool": "bash", "patterns": ["read:**/*.md"]},
      {"tool": "file_operations", "patterns": ["read:**/*.md"]}
    ]
  }
}
```

### Issue: API key not recognized

**Symptoms**: Claude Code fails to start or shows authentication error

**Resolution**:
```bash
# Verify API key is set
echo $ANTHROPIC_API_KEY

# Set API key (if missing)
export ANTHROPIC_API_KEY='your-api-key-here'

# Make persistent (add to ~/.bashrc or ~/.zshrc)
echo 'export ANTHROPIC_API_KEY="your-api-key-here"' >> ~/.bashrc
source ~/.bashrc
```

### Issue: Docker container build fails

**Symptoms**: `docker build` fails during Claude Code CLI installation

**Diagnosis**: Claude Code installation placeholder in Dockerfile.dev

**Resolution**: Update `infrastructure/docker/Dockerfile.dev` with actual Claude Code installation method from official documentation

### Getting Help

1. **Check official docs**: https://docs.anthropic.com/en/docs/claude-code
2. **Review subagent README**: `subagent-library/awesome-claude-code-subagents/categories/09-meta-orchestration/README.md`
3. **Consult production guide**: `doc/production-ready-claude-agent-orchestration-system.md`
4. **Team support**: Contact orchestrator-dev-team

---

## Next Steps

### Immediate (This Week)

✅ Complete Phase 1: Local development environment
⬜ Validate orchestration with simple workflow
⬜ Document first orchestration pattern in `knowledge-base/patterns/`

### Short-term (Next 2 Weeks)

⬜ Implement Phase 2: Subagent validation tests
⬜ Configure production settings template
⬜ Create subagent catalog with usage examples

### Medium-term (Next Month)

⬜ Complete Phase 3: Optional orchestrator wrapper (if needed)
⬜ Implement Phase 4: Comprehensive testing suite
⬜ Begin Phase 5: CI/CD automation

### Long-term (Next Quarter)

⬜ Complete Phase 6: Production deployment with monitoring
⬜ Complete Phase 7: Full documentation and runbooks
⬜ Production readiness review

---

## Additional Resources

### Official Documentation
- **Claude Code**: https://docs.anthropic.com/en/docs/claude-code
- **Subagents**: https://docs.anthropic.com/en/docs/claude-code/subagents
- **Configuration**: https://docs.anthropic.com/en/docs/claude-code/configuration
- **MCP Tools**: https://docs.anthropic.com/en/docs/claude-code/mcp

### Repository Resources
- **awesome-claude-code-subagents**: https://github.com/VoltAgent/awesome-claude-code-subagents
- **Meta-orchestration README**: `subagent-library/awesome-claude-code-subagents/categories/09-meta-orchestration/README.md`
- **Production system guide**: `doc/production-ready-claude-agent-orchestration-system.md`

### Internal Documentation
- **Architecture overview**: `docs/architecture.md` (Phase 7)
- **Operational runbook**: `docs/runbook.md` (Phase 7)
- **Contribution guidelines**: `docs/CONTRIBUTING.md` (Phase 7)
- **ADRs**: `docs/adr/` (Phase 7)

---

**Welcome to the team! 🚀**

You now have a production-grade Claude Code orchestration environment. Start by invoking the `workflow-orchestrator` subagent to design your first complex workflow.

Questions? Consult this guide or reach out to the orchestrator-dev-team.
