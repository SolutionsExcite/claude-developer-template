#!/usr/bin/env bash
#
# Configuration Validation Script
# Validates Claude Code configuration files for security and correctness
#
# Usage: ./scripts/validate-config.sh [config-file]
# Example: ./scripts/validate-config.sh .claude/settings.json
#          ./scripts/validate-config.sh .claude/settings.production.json

set -euo pipefail

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
CHECKS_RUN=0
CHECKS_PASSED=0
CHECKS_FAILED=0
SECURITY_VIOLATIONS=0

# Logging functions
log_check() { echo -e "${BLUE}[CHECK]${NC} $1"; CHECKS_RUN=$((CHECKS_RUN + 1)); }
log_pass() { echo -e "${GREEN}[PASS]${NC} $1"; CHECKS_PASSED=$((CHECKS_PASSED + 1)); }
log_fail() { echo -e "${RED}[FAIL]${NC} $1"; CHECKS_FAILED=$((CHECKS_FAILED + 1)); }
log_security() { echo -e "${RED}[SECURITY]${NC} $1"; SECURITY_VIOLATIONS=$((SECURITY_VIOLATIONS + 1)); }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }

# Check if config file provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <config-file>"
    echo "Example: $0 .claude/settings.json"
    exit 1
fi

CONFIG_FILE="$1"

echo "========================================="
echo "Configuration Validation"
echo "========================================="
echo "File: $CONFIG_FILE"
echo ""

# Check if file exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}ERROR: Configuration file not found: $CONFIG_FILE${NC}"
    exit 1
fi

# Check 1: Valid JSON
log_check "Validate JSON syntax"
if python3 -c "import json; json.load(open('$CONFIG_FILE'))" 2>/dev/null; then
    log_pass "JSON syntax valid"
else
    log_fail "JSON syntax invalid"
    exit 1
fi

# Check 2: Required top-level fields
log_check "Validate required top-level fields"
REQUIRED_FIELDS=("version" "project" "agents")
ALL_PRESENT=true

for field in "${REQUIRED_FIELDS[@]}"; do
    if python3 -c "import json; d=json.load(open('$CONFIG_FILE')); exit(0 if '$field' in d else 1)" 2>/dev/null; then
        : # Field present
    else
        log_fail "Missing required field: $field"
        ALL_PRESENT=false
    fi
done

if [ "$ALL_PRESENT" = true ]; then
    log_pass "All required top-level fields present"
else
    log_fail "Some required fields missing"
fi

# Check 3: Agent discovery configuration
log_check "Validate agent discovery configuration"
if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
assert 'agents' in d, 'agents field required'
assert 'discovery' in d['agents'], 'agents.discovery field required'
assert 'paths' in d['agents']['discovery'], 'agents.discovery.paths required'
assert isinstance(d['agents']['discovery']['paths'], list), 'paths must be array'
assert len(d['agents']['discovery']['paths']) > 0, 'at least one discovery path required'
print('Agent discovery valid')
" 2>/dev/null; then
    log_pass "Agent discovery configuration valid"
else
    log_fail "Agent discovery configuration invalid"
fi

# Check 4: Security - Denylist for secrets
log_check "Validate secret file denylist"
if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'tools' in d and 'denylist' in d['tools']:
    denylist = d['tools']['denylist']
    dangerous_patterns = ['.env', '.key', '.pem', 'secrets']
    found_patterns = []
    for rule in denylist:
        if 'patterns' in rule:
            for pattern in rule['patterns']:
                for dangerous in dangerous_patterns:
                    if dangerous in pattern:
                        found_patterns.append(dangerous)
    if len(found_patterns) >= 3:
        print(f'Found {len(found_patterns)} secret patterns blocked')
        exit(0)
print('WARNING: Insufficient secret protection')
exit(1)
" 2>/dev/null; then
    log_pass "Secret file denylist configured"
else
    log_security "Insufficient secret file protection in denylist"
fi

# Check 5: Security - Dangerous command blocking
log_check "Validate dangerous command blocking"
if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'tools' in d and 'denylist' in d['tools']:
    denylist = d['tools']['denylist']
    dangerous_commands = ['rm', 'sudo', 'chmod', 'curl', 'wget']
    found_blocks = []
    for rule in denylist:
        if 'patterns' in rule:
            for pattern in rule['patterns']:
                for cmd in dangerous_commands:
                    if cmd in pattern.lower():
                        found_blocks.append(cmd)
    if len(found_blocks) >= 3:
        print(f'Found {len(found_blocks)} dangerous commands blocked')
        exit(0)
print('WARNING: Dangerous commands not blocked')
exit(1)
" 2>/dev/null; then
    log_pass "Dangerous commands blocked in denylist"
else
    log_security "Dangerous commands not sufficiently blocked"
fi

# Check 6: Tool allowlist exists (least-privilege)
log_check "Validate tool allowlist (least-privilege principle)"
if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'tools' in d and 'allowlist' in d['tools']:
    allowlist = d['tools']['allowlist']
    if isinstance(allowlist, list) and len(allowlist) > 0:
        print(f'{len(allowlist)} allowlist rules configured')
        exit(0)
print('No allowlist configured')
exit(1)
" 2>/dev/null; then
    log_pass "Tool allowlist configured (least-privilege)"
else
    log_warn "No tool allowlist - consider least-privilege configuration"
fi

# Check 7: Production-specific checks (if production config)
if echo "$CONFIG_FILE" | grep -q "production"; then
    log_info "Running production-specific checks..."

    # Check 7a: Audit logging enabled
    log_check "Validate audit logging enabled (production)"
    if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'security' in d and 'auditLog' in d['security']:
    if d['security']['auditLog'] == True:
        print('Audit logging enabled')
        exit(0)
print('Audit logging not enabled')
exit(1)
" 2>/dev/null; then
        log_pass "Audit logging enabled for production"
    else
        log_security "Audit logging NOT enabled (required for production)"
    fi

    # Check 7b: Concurrent execution limits
    log_check "Validate concurrent execution limits (production)"
    if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'agents' in d and 'execution' in d['agents']:
    exec_config = d['agents']['execution']
    if 'maxConcurrent' in exec_config and exec_config['maxConcurrent'] <= 10:
        print(f'Max concurrent: {exec_config[\"maxConcurrent\"]}')
        exit(0)
print('No concurrent execution limit')
exit(1)
" 2>/dev/null; then
        log_pass "Concurrent execution limits configured"
    else
        log_warn "No concurrent execution limits (consider adding for production)"
    fi

    # Check 7c: Timeout configurations
    log_check "Validate timeout configurations (production)"
    if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'agents' in d and 'execution' in d['agents']:
    exec_config = d['agents']['execution']
    if 'timeoutSeconds' in exec_config and exec_config['timeoutSeconds'] > 0:
        print(f'Timeout: {exec_config[\"timeoutSeconds\"]}s')
        exit(0)
print('No timeout configuration')
exit(1)
" 2>/dev/null; then
        log_pass "Timeout configurations present"
    else
        log_warn "No timeout configurations (recommended for production)"
    fi

    # Check 7d: Error handling configuration
    log_check "Validate error handling configuration (production)"
    if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'errorHandling' in d:
    eh = d['errorHandling']
    if 'retryEnabled' in eh and 'circuitBreakerEnabled' in eh:
        print('Error handling configured')
        exit(0)
print('Error handling not configured')
exit(1)
" 2>/dev/null; then
        log_pass "Error handling configured (retry + circuit breaker)"
    else
        log_warn "Error handling not fully configured"
    fi

    # Check 7e: Resource limits
    log_check "Validate resource limits (production)"
    if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'limits' in d:
    limits = d['limits']
    required_limits = ['maxSubagentInvocations', 'maxExecutionTimeMinutes']
    if all(k in limits for k in required_limits):
        print('Resource limits configured')
        exit(0)
print('Resource limits not configured')
exit(1)
" 2>/dev/null; then
        log_pass "Resource limits configured"
    else
        log_warn "Resource limits not configured"
    fi
fi

# Check 8: Environment variables defined
log_check "Validate environment variables"
if python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
if 'env' in d and isinstance(d['env'], dict) and len(d['env']) > 0:
    print(f'{len(d[\"env\"])} environment variables defined')
    exit(0)
print('No environment variables')
exit(1)
" 2>/dev/null; then
    log_pass "Environment variables configured"
else
    log_warn "No environment variables defined"
fi

# Summary
echo ""
echo "========================================="
echo "Validation Summary"
echo "========================================="
echo "Checks run:          $CHECKS_RUN"
echo -e "Checks passed:       ${GREEN}$CHECKS_PASSED${NC}"
echo -e "Checks failed:       ${RED}$CHECKS_FAILED${NC}"
echo -e "Security violations: ${RED}$SECURITY_VIOLATIONS${NC}"
echo ""

if [ $SECURITY_VIOLATIONS -gt 0 ]; then
    echo -e "${RED}⚠️  $SECURITY_VIOLATIONS security violation(s) detected!${NC}"
    echo -e "${YELLOW}Review security settings before deploying to production${NC}"
    echo ""
    exit 1
elif [ $CHECKS_FAILED -gt 0 ]; then
    echo -e "${YELLOW}⚠️  $CHECKS_FAILED check(s) failed${NC}"
    echo "Configuration may be incomplete or invalid"
    echo ""
    exit 1
else
    echo -e "${GREEN}✅ Configuration validation passed!${NC}"
    echo ""

    # Print configuration summary
    log_info "Configuration Summary:"
    python3 -c "
import json
d = json.load(open('$CONFIG_FILE'))
print(f\"  Project: {d.get('project', {}).get('name', 'N/A')}\")
print(f\"  Version: {d.get('version', 'N/A')}\")
if 'agents' in d and 'discovery' in d['agents']:
    paths = d['agents']['discovery']['paths']
    print(f\"  Agent paths: {len(paths)}\")
if 'tools' in d:
    allowlist = len(d['tools'].get('allowlist', []))
    denylist = len(d['tools'].get('denylist', []))
    print(f\"  Allowlist rules: {allowlist}\")
    print(f\"  Denylist rules: {denylist}\")
if 'security' in d and 'auditLog' in d['security']:
    print(f\"  Audit logging: {d['security']['auditLog']}\")
"
    echo ""
    exit 0
fi
