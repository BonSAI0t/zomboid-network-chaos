# Zomboid Network Chaos Testing Tool

A network chaos engineering tool specifically designed for testing Project Zomboid multiplayer servers. Simulate realistic network conditions to reproduce bugs, test edge cases, and improve server stability.

## 🎯 Features

- **Targeted Port Control**: Only affects your Zomboid server ports (16261, 16262 by default)
- **Pre-configured Scenarios**: 30+ realistic network conditions ready to use
- **Flexible Configuration**: Two config files for easy customization
- **Comprehensive Testing**: Latency, packet loss, jitter, bandwidth throttling, corruption, and more
- **Safety Built-in**: Configurable limits and easy reset
- **Detailed Logging**: Track all applied conditions for bug reports
- **Multiple Server Support**: Easy configuration for different server instances

## 📋 Requirements

- **OS**: Ubuntu 24.04 (or similar Linux distribution)
- **Privileges**: Root/sudo access required
- **Dependencies**: `tc` (traffic control) - pre-installed on most Linux systems
- **Network**: Server must be accessible via network interface

## 🚀 Quick Start

### Installation

```bash
# Download files
wget https://github.com/yourusername/zomboid-network-chaos/archive/main.zip
unzip main.zip
cd zomboid-network-chaos-main

# Or clone
git clone https://github.com/yourusername/zomboid-network-chaos.git
cd zomboid-network-chaos

# Make script executable
chmod +x zomboid-network-chaos.sh

# Install configs system-wide (recommended)
sudo cp zomboid-chaos.conf /etc/
sudo cp zomboid-chaos-vars.conf /etc/
```

### Basic Usage

```bash
# List available test scenarios
sudo ./zomboid-network-chaos.sh list

# Load a pre-configured scenario
sudo ./zomboid-network-chaos.sh load rubber_band_test

# Apply custom conditions
sudo ./zomboid-network-chaos.sh lag 200ms
sudo ./zomboid-network-chaos.sh packetloss 10%
sudo ./zomboid-network-chaos.sh combined 150ms 5% 50ms

# Check current status
sudo ./zomboid-network-chaos.sh status

# Reset to normal
sudo ./zomboid-network-chaos.sh reset
```

## 📚 Documentation

### Commands

#### Basic Network Conditions

```bash
lag <delay> [variance]          # Add latency (e.g., lag 100ms 50ms)
packetloss <percent>            # Drop packets (e.g., packetloss 5%)
throttle <rate>                 # Limit bandwidth (e.g., throttle 1mbit)
corrupt <percent>               # Corrupt packets (e.g., corrupt 2%)
duplicate <percent>             # Duplicate packets (e.g., duplicate 1%)
combined <delay> <loss> [var]   # Combine delay and loss
```

#### Preset Scenarios

```bash
3g                              # Simulate 3G mobile
4g                              # Simulate 4G mobile
bad-wifi                        # Simulate bad WiFi
satellite                       # Simulate satellite connection
congested                       # Simulate congested network
```

#### Config-based Scenarios

```bash
load <scenario>                 # Load scenario from config file
list                            # List all available scenarios
```

#### Management

```bash
status                          # Show current network conditions
reset                           # Remove all network conditions
show-config                     # Show all configuration values
config-path                     # Show config file locations
help                            # Show help message
```

### Pre-configured Test Scenarios

The tool includes 30+ ready-to-use scenarios in `zomboid-chaos.conf`:

**Mobile Networks:**
- `mobile_3g`, `mobile_4g`, `mobile_5g`

**WiFi Quality:**
- `good_wifi`, `average_wifi`, `bad_wifi`, `terrible_wifi`

**Connection Types:**
- `satellite`, `dsl`, `cable`, `fiber`

**Congestion Levels:**
- `light_congestion`, `moderate_congestion`, `heavy_congestion`, `extreme_congestion`

**Zomboid-Specific Tests:**
- `rubber_band_test` - Test rubber-banding issues
- `desync_test` - Test player desynchronization
- `timeout_test` - Test connection timeouts
- `inventory_glitch` - Test inventory sync issues

**Regional Tests (for AU servers):**
- `au_to_us`, `au_to_eu`, `au_to_asia`, `au_rural`

## ⚙️ Configuration

### Configuration Files

The tool uses two configuration files:

#### 1. Variables Config (`zomboid-chaos-vars.conf`)

Controls operational settings like ports, logging, defaults, and safety limits.

**Example customization:**

```bash
# Change server ports
PORT1=16261
PORT2=16262

# Enable verbose logging
VERBOSE=true

# Set safety limits
MAX_DELAY=1000ms
MAX_PACKET_LOSS=10%

# Customize default variance
DEFAULT_VARIANCE=10ms
DEFAULT_COMBINED_VARIANCE=30ms
```

**Config file locations** (searched in order):
1. `/etc/zomboid-chaos-vars.conf` (system-wide, recommended)
2. `./zomboid-chaos-vars.conf` (current directory)
3. `~/zomboid-chaos-vars.conf` (home directory)

#### 2. Scenarios Config (`zomboid-chaos.conf`)

Defines test scenarios that can be loaded by name.

**Format:**
```
scenario_name:type:param1:param2:param3
```

**Examples:**

```bash
# Simple latency test
my_lag_test:lag:250ms:75ms

# Packet loss only
my_loss_test:packetloss:15%

# Combined conditions (most common)
my_custom_test:combined:150ms:8%:50ms

# Bandwidth throttle
slow_connection:throttle:512kbit
```

### Customizing for Multiple Servers

If you run multiple Zomboid servers on different ports:

**Method 1: System-wide config**
```bash
sudo nano /etc/zomboid-chaos-vars.conf
# Set PORT1 and PORT2
```

**Method 2: Per-directory config**
```bash
# Server 1
cd /home/zomboid/server1/
cp zomboid-chaos-vars.conf ./
echo "PORT1=16261" >> zomboid-chaos-vars.conf
echo "PORT2=16262" >> zomboid-chaos-vars.conf

# Server 2
cd /home/zomboid/server2/
cp zomboid-chaos-vars.conf ./
echo "PORT1=16261" >> zomboid-chaos-vars.conf
echo "PORT2=16262" >> zomboid-chaos-vars.conf
```

**Method 3: Environment variables**
```bash
export PORT1=16261
export PORT2=16262
sudo -E ./zomboid-network-chaos.sh lag 100ms
```

## 🐛 Bug Reporting Workflow

### 1. Identify the Network Condition

Choose or create a scenario that matches the reported issue:

```bash
# List available scenarios
sudo ./zomboid-network-chaos.sh list

# Or create a custom one
echo "player123_bug:combined:300ms:10%:100ms" | sudo tee -a /etc/zomboid-chaos.conf
```

### 2. Apply the Condition

```bash
sudo ./zomboid-network-chaos.sh load player123_bug
# Or use direct commands
sudo ./zomboid-network-chaos.sh combined 300ms 10% 100ms
```

### 3. Test and Document

```bash
# Check what's active
sudo ./zomboid-network-chaos.sh status

# Monitor logs
tail -f /var/log/zomboid-network-chaos.log

# Document the exact conditions in your bug report
```

### 4. Reset After Testing

```bash
sudo ./zomboid-network-chaos.sh reset
```

### Example Bug Report

```markdown
**Bug Title:** Player inventory desyncs under packet loss

**Environment:**
- Server: Ubuntu 24.04, Project Zomboid build 41.78
- Network: 10% packet loss (zomboid-network-chaos.sh)
- Ports: 16261, 16262
- Config: player_desync:packetloss:10%

**Steps to Reproduce:**
1. Applied: `sudo ./zomboid-network-chaos.sh packetloss 10%`
2. Connected with 2 players
3. Player A picks up item
4. Player B sees duplicate item appear

**Expected:** Item removed from world for all players
**Actual:** Item remains visible to other players

**Logs:** See attached /var/log/zomboid-network-chaos.log
```

## 🔧 Advanced Usage

### Automation

Test multiple scenarios automatically:

```bash
#!/bin/bash
scenarios=("3g" "4g" "bad-wifi" "satellite")

for scenario in "${scenarios[@]}"; do
    echo "Testing $scenario..."
    sudo ./zomboid-network-chaos.sh $scenario
    sleep 300  # Test for 5 minutes
    sudo ./zomboid-network-chaos.sh reset
    sleep 60   # 1 minute break between tests
done
```

### Custom Test Suite

Create a comprehensive test suite in the scenarios config:

```bash
# /etc/zomboid-chaos.conf

# Stress tests
stress_light:combined:100ms:5%:30ms
stress_medium:combined:200ms:10%:60ms
stress_heavy:combined:400ms:20%:120ms
stress_extreme:combined:800ms:40%:200ms

# Edge cases
edge_high_jitter:lag:100ms:200ms
edge_constant_loss:packetloss:25%
edge_bandwidth_starved:throttle:128kbit
edge_corruption:corrupt:15%

# Real-world scenarios based on player reports
github_issue_123:combined:180ms:8%:50ms
github_issue_456:packetloss:12%
discord_report_lag:lag:500ms:150ms
```

### Verbose Logging

Enable detailed logging for debugging:

```bash
# In zomboid-chaos-vars.conf
VERBOSE=true

# Or use environment variable
VERBOSE=true sudo ./zomboid-network-chaos.sh load desync_test
```

## 📊 Understanding Network Parameters

### Latency (Delay)
- **What it is:** Time for packets to travel from client to server
- **Typical values:** 
  - LAN: 1-10ms
  - Good broadband: 10-50ms
  - Mobile 4G: 30-80ms
  - Satellite: 500-700ms
- **Use for testing:** Player movement lag, combat timing issues

### Packet Loss
- **What it is:** Percentage of packets that never arrive
- **Typical values:**
  - Good connection: <0.5%
  - Acceptable: 1-2%
  - Poor: 5-10%
  - Unplayable: >15%
- **Use for testing:** Desyncs, missing actions, disconnections

### Jitter (Variance)
- **What it is:** Variation in latency over time
- **Typical values:**
  - Stable: <10ms
  - Acceptable: 10-30ms
  - Problematic: >50ms
- **Use for testing:** Rubber-banding, inconsistent response times

### Bandwidth
- **What it is:** Maximum data transfer rate
- **Typical values:**
  - Dial-up: 56kbit
  - Mobile 3G: 384kbit-2mbit
  - DSL: 1-10mbit
  - Cable/Fiber: 50-1000mbit
- **Use for testing:** Slow chunk loading, texture streaming issues

## ⚠️ Safety and Limitations

### Safety Features

- **Port-specific:** Only affects configured Zomboid ports, SSH remains unaffected
- **Easy reset:** Always can reset with `sudo ./zomboid-network-chaos.sh reset`
- **Logging:** All operations logged to `/var/log/zomboid-network-chaos.log`
- **Configurable limits:** Set `MAX_DELAY` and `MAX_PACKET_LOSS` in vars config

### Important Notes

- ⚠️ Always run `reset` after testing to restore normal network conditions
- ⚠️ Test scenarios may cause temporary disconnections for players
- ⚠️ Monitor your server during testing to catch unexpected behavior
- ⚠️ Document exact conditions used for reproducible bug reports
- ⚠️ The script requires sudo/root privileges to modify network settings

### Troubleshooting

**Script won't run:**
```bash
# Ensure executable
chmod +x zomboid-network-chaos.sh

# Run with sudo
sudo ./zomboid-network-chaos.sh
```

**Network still broken after reset:**
```bash
# Force reset
sudo ./zomboid-network-chaos.sh reset

# Manual reset if needed
sudo tc qdisc del dev $(ip route | grep default | awk '{print $5}' | head -n1) root
```

**Config file not found:**
```bash
# Check config locations
sudo ./zomboid-network-chaos.sh config-path
sudo ./zomboid-network-chaos.sh show-config

# Copy to expected location
sudo cp zomboid-chaos-vars.conf /etc/
sudo cp zomboid-chaos.conf /etc/
```

**Wrong ports being affected:**
```bash
# Check current configuration
sudo ./zomboid-network-chaos.sh show-config

# Set correct ports in config or use environment variables
export PORT1=your_port
export PORT2=your_query_port
sudo -E ./zomboid-network-chaos.sh status
```

## 📝 License

This project is released under the MIT License. See LICENSE file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

### Adding New Scenarios

To contribute new test scenarios:

1. Test the scenario thoroughly
2. Add it to `zomboid-chaos.conf` with a descriptive name
3. Document what it's designed to test
4. Submit a PR with your scenario and testing notes

### Reporting Issues

When reporting issues with the tool:

1. Include your OS and version
2. Include output of `show-config`
3. Include relevant log entries
4. Describe expected vs actual behavior

## 🙏 Acknowledgments

- Inspired by Netflix's Chaos Monkey
- Built for the Project Zomboid community
- Uses Linux `tc` (traffic control) for network manipulation

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/zomboid-network-chaos/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/zomboid-network-chaos/discussions)
- **Project Zomboid**: [Official Forums](https://theindiestone.com/forums/)

## 🔗 Related Tools

- [Clumsy](https://jagt.github.io/clumsy/) - Network condition simulator for Windows
- [Toxiproxy](https://github.com/Shopify/toxiproxy) - Framework for simulating network conditions
- [Comcast](https://github.com/tylertreat/comcast) - Network condition simulator for macOS/Linux

---

**Made with ❤️ for the Project Zomboid community**

*Not affiliated with The Indie Stone or Project Zomboid*

---

## 🤖 AI-Assisted Development

This tool was developed using Claude AI (Anthropic).




If you find issues or have suggestions for improvements, please open an issue or submit a pull request.
