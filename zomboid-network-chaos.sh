#!/bin/bash

# Network Chaos Script for Project Zomboid Server Testing
# Target Ports: 27450 (main), 27451 (query)
# Usage: ./zomboid-network-chaos.sh [command] [parameters]
#
# AI-Assisted Development Disclosure:
# This script was developed using Claude AI (Anthropic)
# Please report any issues at: https://github.com/BonSAI0t/zomboid-network-chaos/issues

set -e

# =============================================================================
# LOAD USER CONFIGURATION
# =============================================================================

# Default configuration values
DEFAULT_PORT1=16261
DEFAULT_PORT2=16262
DEFAULT_LOG_FILE="/var/log/zomboid-network-chaos.log"
DEFAULT_VARIANCE="0ms"
DEFAULT_COMBINED_VARIANCE="20ms"
DEFAULT_MAX_DELAY="5000ms"
DEFAULT_MAX_PACKET_LOSS="50%"
DEFAULT_VERBOSE="false"
DEFAULT_REQUIRE_CONFIRMATION="false"

# Look for variables config file
VARS_CONFIG_FILE=""
for config_path in "/etc/zomboid-chaos-vars.conf" "./zomboid-chaos-vars.conf" "$HOME/zomboid-chaos-vars.conf"; do
    if [ -f "$config_path" ]; then
        VARS_CONFIG_FILE="$config_path"
        break
    fi
done

# Load variables from config file if it exists
if [ -n "$VARS_CONFIG_FILE" ]; then
    # Source the config file, filtering out comments and empty lines
    while IFS='=' read -r key value; do
        # Skip comments and empty lines
        [[ "$key" =~ ^#.*$ ]] && continue
        [[ -z "$key" ]] && continue
        
        # Trim whitespace
        key=$(echo "$key" | xargs)
        value=$(echo "$value" | xargs)
        
        # Export the variable
        [ -n "$key" ] && [ -n "$value" ] && export "$key=$value"
    done < <(grep -v '^#' "$VARS_CONFIG_FILE" 2>/dev/null | grep -v '^$')
fi

# Set configuration with precedence: config file > defaults
PORT1=${PORT1:-$DEFAULT_PORT1}
PORT2=${PORT2:-$DEFAULT_PORT2}
LOG_FILE=${LOG_FILE:-$DEFAULT_LOG_FILE}
DEFAULT_VARIANCE=${DEFAULT_VARIANCE:-$DEFAULT_VARIANCE}
DEFAULT_COMBINED_VARIANCE=${DEFAULT_COMBINED_VARIANCE:-$DEFAULT_COMBINED_VARIANCE}
MAX_DELAY=${MAX_DELAY:-$DEFAULT_MAX_DELAY}
MAX_PACKET_LOSS=${MAX_PACKET_LOSS:-$DEFAULT_MAX_PACKET_LOSS}
VERBOSE=${VERBOSE:-$DEFAULT_VERBOSE}
REQUIRE_CONFIRMATION=${REQUIRE_CONFIRMATION:-$DEFAULT_REQUIRE_CONFIRMATION}

# Network interface detection
if [ -z "$INTERFACE" ]; then
    INTERFACE=$(ip route | grep default | awk '{print $5}' | head -n1)
fi

# Scenarios config file
CONFIG_FILE="${SCENARIOS_CONFIG:-${CONFIG_FILE:-/etc/zomboid-chaos.conf}}"

# Check for config file in multiple locations
if [ ! -f "$CONFIG_FILE" ]; then
    if [ -f "./zomboid-chaos.conf" ]; then
        CONFIG_FILE="./zomboid-chaos.conf"
    elif [ -f "/home/$(logname)/zomboid-chaos.conf" ]; then
        CONFIG_FILE="/home/$(logname)/zomboid-chaos.conf"
    fi
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Error: This script must be run as root (use sudo)${NC}"
    exit 1
fi

# Logging function
log() {
    local message="$1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" >> "$LOG_FILE"
    
    if [ "$VERBOSE" = "true" ]; then
        echo "[LOG] $message"
    fi
}

# Verbose logging function
log_verbose() {
    if [ "$VERBOSE" = "true" ]; then
        echo "[VERBOSE] $1"
    fi
    log "$1"
}

# Show current status
show_status() {
    echo -e "${YELLOW}=== Network Chaos Configuration ===${NC}"
    echo "Ports: $PORT1, $PORT2"
    echo "Interface: $INTERFACE"
    echo "Log file: $LOG_FILE"
    if [ -n "$VARS_CONFIG_FILE" ]; then
        echo "Variables config: $VARS_CONFIG_FILE"
    else
        echo "Variables config: Using defaults (no config file found)"
    fi
    echo ""
    
    echo -e "${YELLOW}=== Current Network Conditions ===${NC}"
    tc qdisc show dev $INTERFACE
    echo ""
    
    if [ -f /tmp/zomboid-chaos-active ]; then
        echo -e "${YELLOW}Active chaos configuration:${NC}"
        cat /tmp/zomboid-chaos-active
    else
        echo -e "${GREEN}No chaos conditions active${NC}"
    fi
}

# Reset all network conditions
reset_network() {
    echo -e "${GREEN}Resetting all network conditions...${NC}"
    tc qdisc del dev $INTERFACE root 2>/dev/null || true
    rm -f /tmp/zomboid-chaos-active
    log "Network conditions reset to normal"
    echo -e "${GREEN}✓ Network reset complete${NC}"
}

# Apply latency/lag
apply_latency() {
    local delay=$1
    local variance=${2:-$DEFAULT_VARIANCE}
    
    log_verbose "Applying latency: delay=$delay, variance=$variance"
    
    reset_network
    
    tc qdisc add dev $INTERFACE root handle 1: prio
    tc qdisc add dev $INTERFACE parent 1:3 handle 30: netem delay $delay $variance
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT2 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT2 0xffff flowid 1:3
    
    echo "latency: ${delay} ±${variance}" > /tmp/zomboid-chaos-active
    log "Applied latency: ${delay} ±${variance}"
    echo -e "${GREEN}✓ Latency applied: ${delay} ±${variance}${NC}"
}

# Apply packet loss
apply_packetloss() {
    local loss=$1
    
    reset_network
    
    tc qdisc add dev $INTERFACE root handle 1: prio
    tc qdisc add dev $INTERFACE parent 1:3 handle 30: netem loss $loss
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT2 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT2 0xffff flowid 1:3
    
    echo "packet loss: ${loss}" > /tmp/zomboid-chaos-active
    log "Applied packet loss: ${loss}"
    echo -e "${GREEN}✓ Packet loss applied: ${loss}${NC}"
}

# Apply bandwidth throttle
apply_throttle() {
    local rate=$1
    
    reset_network
    
    tc qdisc add dev $INTERFACE root handle 1: prio
    tc qdisc add dev $INTERFACE parent 1:3 handle 30: tbf rate $rate burst 32kbit latency 400ms
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT2 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT2 0xffff flowid 1:3
    
    echo "bandwidth throttle: ${rate}" > /tmp/zomboid-chaos-active
    log "Applied bandwidth throttle: ${rate}"
    echo -e "${GREEN}✓ Bandwidth throttled to: ${rate}${NC}"
}

# Apply packet corruption
apply_corruption() {
    local corrupt=$1
    
    reset_network
    
    tc qdisc add dev $INTERFACE root handle 1: prio
    tc qdisc add dev $INTERFACE parent 1:3 handle 30: netem corrupt $corrupt
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT2 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT2 0xffff flowid 1:3
    
    echo "packet corruption: ${corrupt}" > /tmp/zomboid-chaos-active
    log "Applied packet corruption: ${corrupt}"
    echo -e "${GREEN}✓ Packet corruption applied: ${corrupt}${NC}"
}

# Apply packet duplication
apply_duplicate() {
    local dup=$1
    
    reset_network
    
    tc qdisc add dev $INTERFACE root handle 1: prio
    tc qdisc add dev $INTERFACE parent 1:3 handle 30: netem duplicate $dup
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT2 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT2 0xffff flowid 1:3
    
    echo "packet duplication: ${dup}" > /tmp/zomboid-chaos-active
    log "Applied packet duplication: ${dup}"
    echo -e "${GREEN}✓ Packet duplication applied: ${dup}${NC}"
}

# Apply combined conditions (realistic scenarios)
apply_combined() {
    local delay=$1
    local loss=$2
    local variance=${3:-$DEFAULT_COMBINED_VARIANCE}
    
    log_verbose "Applying combined: delay=$delay, loss=$loss, variance=$variance"
    
    reset_network
    
    tc qdisc add dev $INTERFACE root handle 1: prio
    tc qdisc add dev $INTERFACE parent 1:3 handle 30: netem delay $delay $variance loss $loss
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip dport $PORT2 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT1 0xffff flowid 1:3
    tc filter add dev $INTERFACE protocol ip parent 1:0 prio 3 u32 match ip sport $PORT2 0xffff flowid 1:3
    
    echo "combined: delay ${delay}±${variance}, loss ${loss}" > /tmp/zomboid-chaos-active
    log "Applied combined: delay ${delay}±${variance}, loss ${loss}"
    echo -e "${GREEN}✓ Combined conditions applied${NC}"
}

# Load scenario from config file
load_scenario() {
    local scenario_name=$1
    
    if [ ! -f "$CONFIG_FILE" ]; then
        echo -e "${RED}Error: Config file not found at $CONFIG_FILE${NC}"
        echo "Looking for config in:"
        echo "  - /etc/zomboid-chaos.conf"
        echo "  - ./zomboid-chaos.conf"
        echo "  - ~/zomboid-chaos.conf"
        exit 1
    fi
    
    # Find the scenario in config file
    local scenario_line=$(grep "^${scenario_name}:" "$CONFIG_FILE" | head -n1)
    
    if [ -z "$scenario_line" ]; then
        echo -e "${RED}Error: Scenario '${scenario_name}' not found in config file${NC}"
        echo ""
        echo "Available scenarios in config:"
        list_scenarios
        exit 1
    fi
    
    # Parse the scenario
    IFS=':' read -r name type param1 param2 param3 <<< "$scenario_line"
    
    echo -e "${YELLOW}Loading scenario '${scenario_name}' from config...${NC}"
    echo -e "${YELLOW}Type: ${type}, Params: ${param1} ${param2} ${param3}${NC}"
    
    case "$type" in
        lag|latency)
            apply_latency "$param1" "${param2:-0ms}"
            ;;
        packetloss|loss)
            apply_packetloss "$param1"
            ;;
        throttle|bandwidth)
            apply_throttle "$param1"
            ;;
        corrupt|corruption)
            apply_corruption "$param1"
            ;;
        duplicate|dup)
            apply_duplicate "$param1"
            ;;
        combined|combo)
            apply_combined "$param1" "$param2" "${param3:-20ms}"
            ;;
        *)
            echo -e "${RED}Error: Unknown scenario type '${type}' in config${NC}"
            exit 1
            ;;
    esac
    
    echo "scenario: ${scenario_name}" >> /tmp/zomboid-chaos-active
}

# List available scenarios from config
list_scenarios() {
    if [ ! -f "$CONFIG_FILE" ]; then
        echo -e "${RED}Config file not found${NC}"
        return
    fi
    
    echo -e "${YELLOW}Available scenarios from config file:${NC}"
    echo ""
    
    local current_category=""
    while IFS=':' read -r name type param1 param2 param3 || [ -n "$name" ]; do
        # Skip comments and empty lines
        [[ "$name" =~ ^#.*$ ]] && continue
        [ -z "$name" ] && continue
        
        # Print scenario name and details
        case "$type" in
            combined)
                printf "  ${GREEN}%-25s${NC} %s (delay: %s ±%s, loss: %s)\n" "$name" "$type" "$param1" "${param3:-20ms}" "$param2"
                ;;
            lag|latency)
                printf "  ${GREEN}%-25s${NC} %s (delay: %s ±%s)\n" "$name" "$type" "$param1" "${param2:-0ms}"
                ;;
            *)
                printf "  ${GREEN}%-25s${NC} %s (%s)\n" "$name" "$type" "$param1"
                ;;
        esac
    done < "$CONFIG_FILE"
    
    echo ""
    echo -e "Config file location: ${CONFIG_FILE}"
}

# Preset scenarios
preset_mobile_3g() {
    echo -e "${YELLOW}Applying 3G mobile network simulation...${NC}"
    local delay=${PRESET_3G_DELAY:-100ms}
    local variance=${PRESET_3G_VARIANCE:-50ms}
    local loss=${PRESET_3G_LOSS:-1%}
    apply_combined $delay $loss $variance
}

preset_mobile_4g() {
    echo -e "${YELLOW}Applying 4G mobile network simulation...${NC}"
    local delay=${PRESET_4G_DELAY:-50ms}
    local variance=${PRESET_4G_VARIANCE:-20ms}
    local loss=${PRESET_4G_LOSS:-0.5%}
    apply_combined $delay $loss $variance
}

preset_bad_wifi() {
    echo -e "${YELLOW}Applying bad WiFi simulation...${NC}"
    local delay=${PRESET_BAD_WIFI_DELAY:-80ms}
    local variance=${PRESET_BAD_WIFI_VARIANCE:-40ms}
    local loss=${PRESET_BAD_WIFI_LOSS:-3%}
    apply_combined $delay $loss $variance
}

preset_satellite() {
    echo -e "${YELLOW}Applying satellite connection simulation...${NC}"
    local delay=${PRESET_SATELLITE_DELAY:-600ms}
    local variance=${PRESET_SATELLITE_VARIANCE:-100ms}
    local loss=${PRESET_SATELLITE_LOSS:-2%}
    apply_combined $delay $loss $variance
}

preset_congested() {
    echo -e "${YELLOW}Applying congested network simulation...${NC}"
    local delay=${PRESET_CONGESTED_DELAY:-150ms}
    local variance=${PRESET_CONGESTED_VARIANCE:-75ms}
    local loss=${PRESET_CONGESTED_LOSS:-5%}
    apply_combined $delay $loss $variance
}

# Show usage
show_usage() {
    cat << EOF
${YELLOW}Zomboid Network Chaos Testing Tool${NC}
Targets ports: ${PORT1}, ${PORT2}

${GREEN}USAGE:${NC}
    sudo ./zomboid-network-chaos.sh [command] [parameters]

${GREEN}COMMANDS:${NC}
    ${YELLOW}Basic Conditions:${NC}
    lag <delay> [variance]       Add latency (e.g., lag 100ms, lag 200ms 50ms)
    packetloss <percent>         Drop packets (e.g., packetloss 5%)
    throttle <rate>              Limit bandwidth (e.g., throttle 1mbit)
    corrupt <percent>            Corrupt packets (e.g., corrupt 2%)
    duplicate <percent>          Duplicate packets (e.g., duplicate 1%)
    combined <delay> <loss> [var] Combine delay and loss
    
    ${YELLOW}Preset Scenarios:${NC}
    3g                          Simulate 3G mobile (100ms ±50ms, 1% loss)
    4g                          Simulate 4G mobile (50ms ±20ms, 0.5% loss)
    bad-wifi                    Simulate bad WiFi (80ms ±40ms, 3% loss)
    satellite                   Simulate satellite (600ms ±100ms, 2% loss)
    congested                   Simulate congested network (150ms ±75ms, 5% loss)
    
    ${YELLOW}Config File:${NC}
    load <scenario>             Load scenario from config file
    list                        List all available scenarios in config
    config-path                 Show current scenarios config file location
    show-config                 Show all current configuration values
    
    ${YELLOW}Control:${NC}
    status                      Show current network conditions
    reset                       Remove all network conditions
    help                        Show this help message

${GREEN}EXAMPLES:${NC}
    sudo ./zomboid-network-chaos.sh lag 200ms
    sudo ./zomboid-network-chaos.sh packetloss 10%
    sudo ./zomboid-network-chaos.sh combined 100ms 5% 30ms
    sudo ./zomboid-network-chaos.sh 3g
    sudo ./zomboid-network-chaos.sh load rubber_band_test
    sudo ./zomboid-network-chaos.sh list
    sudo ./zomboid-network-chaos.sh reset

${GREEN}CONFIG FILES:${NC}
    ${YELLOW}Variables Configuration (zomboid-chaos-vars.conf):${NC}
    The script looks for a variables config file in:
    1. /etc/zomboid-chaos-vars.conf (system-wide, recommended)
    2. ./zomboid-chaos-vars.conf (current directory)
    3. ~/zomboid-chaos-vars.conf (user home directory)
    
    This file lets you customize ports, logging, defaults, and more.
    Use 'show-config' to see current values.
    
    ${YELLOW}Scenarios Configuration (zomboid-chaos.conf):${NC}
    The script looks for a scenarios config file in:
    1. /etc/zomboid-chaos.conf (system-wide, recommended)
    2. ./zomboid-chaos.conf (current directory)
    3. ~/zomboid-chaos.conf (user home directory)
    
    This file contains your test scenarios.
    Use 'list' to see available scenarios.

${GREEN}NOTES:${NC}
    - All commands require sudo/root privileges
    - Conditions are logged to ${LOG_FILE}
    - Use 'reset' to return to normal before testing new conditions
    - Network interface detected: ${INTERFACE}

EOF
}

# Main command handler
case "${1:-help}" in
    lag|latency)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Delay parameter required${NC}"
            echo "Usage: $0 lag <delay> [variance]"
            exit 1
        fi
        apply_latency "$2" "${3:-0ms}"
        ;;
    packetloss|loss)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Loss percentage required${NC}"
            echo "Usage: $0 packetloss <percent>"
            exit 1
        fi
        apply_packetloss "$2"
        ;;
    throttle|bandwidth)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Rate parameter required${NC}"
            echo "Usage: $0 throttle <rate>"
            exit 1
        fi
        apply_throttle "$2"
        ;;
    corrupt|corruption)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Corruption percentage required${NC}"
            echo "Usage: $0 corrupt <percent>"
            exit 1
        fi
        apply_corruption "$2"
        ;;
    duplicate|dup)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Duplication percentage required${NC}"
            echo "Usage: $0 duplicate <percent>"
            exit 1
        fi
        apply_duplicate "$2"
        ;;
    combined|combo)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo -e "${RED}Error: Delay and loss parameters required${NC}"
            echo "Usage: $0 combined <delay> <loss> [variance]"
            exit 1
        fi
        apply_combined "$2" "$3" "${4:-20ms}"
        ;;
    load|scenario)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: Scenario name required${NC}"
            echo "Usage: $0 load <scenario_name>"
            echo ""
            list_scenarios
            exit 1
        fi
        load_scenario "$2"
        ;;
    list|scenarios|ls)
        list_scenarios
        ;;
    config-path|config)
        if [ -f "$CONFIG_FILE" ]; then
            echo -e "${GREEN}Scenarios config file found at: ${CONFIG_FILE}${NC}"
        else
            echo -e "${RED}Scenarios config file not found${NC}"
            echo "Searched locations:"
            echo "  - /etc/zomboid-chaos.conf"
            echo "  - ./zomboid-chaos.conf"
            echo "  - ~/zomboid-chaos.conf"
        fi
        ;;
    show-config|vars)
        echo -e "${YELLOW}=== Current Configuration ===${NC}"
        echo ""
        echo -e "${GREEN}Port Configuration:${NC}"
        echo "  PORT1: $PORT1"
        echo "  PORT2: $PORT2"
        echo ""
        echo -e "${GREEN}Network:${NC}"
        echo "  INTERFACE: $INTERFACE"
        echo ""
        echo -e "${GREEN}Logging:${NC}"
        echo "  LOG_FILE: $LOG_FILE"
        echo "  VERBOSE: $VERBOSE"
        echo ""
        echo -e "${GREEN}Defaults:${NC}"
        echo "  DEFAULT_VARIANCE: $DEFAULT_VARIANCE"
        echo "  DEFAULT_COMBINED_VARIANCE: $DEFAULT_COMBINED_VARIANCE"
        echo ""
        echo -e "${GREEN}Safety Settings:${NC}"
        echo "  MAX_DELAY: $MAX_DELAY"
        echo "  MAX_PACKET_LOSS: $MAX_PACKET_LOSS"
        echo "  REQUIRE_CONFIRMATION: $REQUIRE_CONFIRMATION"
        echo ""
        echo -e "${GREEN}Config Files:${NC}"
        if [ -n "$VARS_CONFIG_FILE" ]; then
            echo "  Variables: $VARS_CONFIG_FILE"
        else
            echo "  Variables: Using defaults (no config file)"
        fi
        if [ -f "$CONFIG_FILE" ]; then
            echo "  Scenarios: $CONFIG_FILE"
        else
            echo "  Scenarios: Not found"
        fi
        ;;
    3g)
        preset_mobile_3g
        ;;
    4g)
        preset_mobile_4g
        ;;
    bad-wifi|badwifi)
        preset_bad_wifi
        ;;
    satellite|sat)
        preset_satellite
        ;;
    congested|congestion)
        preset_congested
        ;;
    status)
        show_status
        ;;
    reset|clear|stop)
        reset_network
        ;;
    help|--help|-h)
        show_usage
        ;;
    *)
        echo -e "${RED}Error: Unknown command '$1'${NC}"
        echo ""
        show_usage
        exit 1
        ;;
esac

exit 0