# Project Zomboid Network Chaos Testing Guide

> **AI-Assisted Development Disclosure:** This guide was developed using Claude AI (Anthropic).


## Quick Start

1. Upload files to your VPS: 
   ```bash
   scp zomboid-network-chaos.sh zomboid-chaos.conf zomboid-chaos-vars.conf user@your-vps:/home/user/
   ```
2. Make executable: `chmod +x zomboid-network-chaos.sh`
3. Optional - Install configs system-wide (recommended):
   ```bash
   sudo cp zomboid-chaos.conf /etc/
   sudo cp zomboid-chaos-vars.conf /etc/
   ```
4. Customize your settings (optional):
   ```bash
   sudo nano /etc/zomboid-chaos-vars.conf
   # Uncomment and modify values as needed
   ```
5. Run with sudo: `sudo ./zomboid-network-chaos.sh [command]`

## Configuration Files

### Variables Config (zomboid-chaos-vars.conf)

This file lets you customize all the operational settings:

**Port Configuration:**
```bash
PORT1=27450          # Your main server port
PORT2=27451          # Your query port
```

**Common Customizations:**
```bash
# Use different ports
PORT1=16261
PORT2=16262

# Change log location
LOG_FILE=/home/zomboid/logs/chaos.log

# Enable verbose logging
VERBOSE=true

# Set safety limits
MAX_DELAY=1000ms
MAX_PACKET_LOSS=10%

# Customize default variance
DEFAULT_VARIANCE=10ms
DEFAULT_COMBINED_VARIANCE=30ms
```

**Check your current configuration:**
```bash
sudo ./zomboid-network-chaos.sh show-config
```

## Using the Config File

### Variables Configuration

View your current settings:
```bash
sudo ./zomboid-network-chaos.sh show-config
```

### Scenarios Configuration

### List Available Scenarios
```bash
sudo ./zomboid-network-chaos.sh list
```

### Load a Scenario from Config
```bash
sudo ./zomboid-network-chaos.sh load rubber_band_test
```

### Check Config Location
```bash
sudo ./zomboid-network-chaos.sh config-path
```

### Config File Locations (searched in order)
1. `/etc/zomboid-chaos.conf` (system-wide, recommended)
2. `./zomboid-chaos.conf` (current directory)
3. `~/zomboid-chaos.conf` (user home directory)

You can also set a custom location:
```bash
export CONFIG_FILE=/path/to/my-config.conf
sudo -E ./zomboid-network-chaos.sh load my_scenario
```

## Pre-configured Scenarios in Config File

The config file includes ready-to-use scenarios:

**Mobile Networks:**
- `mobile_3g` - 3G simulation
- `mobile_4g` - 4G simulation  
- `mobile_5g` - 5G simulation

**WiFi Quality:**
- `good_wifi` - Stable home WiFi
- `average_wifi` - Typical WiFi
- `bad_wifi` - Poor WiFi
- `terrible_wifi` - Very bad WiFi

**Connection Types:**
- `satellite` - High latency satellite
- `dsl` - DSL connection
- `cable` - Cable internet
- `fiber` - Fiber optic

**Congestion Levels:**
- `light_congestion` - Slight network load
- `moderate_congestion` - Medium load
- `heavy_congestion` - High load
- `extreme_congestion` - Severe congestion

**Zomboid-Specific:**
- `rubber_band_test` - Test rubber-banding issues
- `desync_test` - Test player desync
- `timeout_test` - Test connection timeouts
- `inventory_glitch` - Test inventory sync

**Australian Server Tests:**
- `au_to_us` - AU to US latency
- `au_to_eu` - AU to EU latency
- `au_to_asia` - AU to Asia latency
- `au_rural` - Australian rural connection

## Common Test Scenarios for Bug Reports

### Using Pre-configured Scenarios (Recommended)

```bash
# List all available scenarios
sudo ./zomboid-network-chaos.sh list

# Load a specific scenario
sudo ./zomboid-network-chaos.sh load rubber_band_test
```

### Manual Configuration (Advanced)

### 1. High Latency (Lag Spikes)
```bash
sudo ./zomboid-network-chaos.sh lag 300ms
```
**What to test**: Player desyncs, zombie rubber-banding, item duplication

### 2. Packet Loss (Unstable Connection)
```bash
sudo ./zomboid-network-chaos.sh packetloss 10%
```
**What to test**: Missing actions, inventory sync issues, disconnections

### 3. Mobile Connection (3G/4G)
```bash
sudo ./zomboid-network-chaos.sh 3g
# or
sudo ./zomboid-network-chaos.sh 4g
```
**What to test**: General playability on mobile hotspots

### 4. Variable Latency (Jitter)
```bash
sudo ./zomboid-network-chaos.sh lag 100ms 75ms
```
**What to test**: Inconsistent player movement, combat timing issues

### 5. Bad WiFi
```bash
sudo ./zomboid-network-chaos.sh bad-wifi
```
**What to test**: Typical home network issues

### 6. Extreme Conditions (Satellite)
```bash
sudo ./zomboid-network-chaos.sh satellite
```
**What to test**: Edge case handling, timeout behaviors

### 7. Bandwidth Throttling
```bash
sudo ./zomboid-network-chaos.sh throttle 512kbit
```
**What to test**: Slow data transfer, chunk loading issues

### 8. Packet Corruption
```bash
sudo ./zomboid-network-chaos.sh corrupt 5%
```
**What to test**: Data validation, error handling

### 9. Combined Realistic Scenario
```bash
sudo ./zomboid-network-chaos.sh combined 150ms 5% 50ms
```
**What to test**: Real-world congested network behavior

## Bug Reporting Workflow

1. **Before Testing**: 
   ```bash
   sudo ./zomboid-network-chaos.sh status
   ```

2. **Apply Condition**:
   ```bash
   sudo ./zomboid-network-chaos.sh [scenario]
   ```

3. **Test & Document**:
   - Note exact conditions in bug report
   - Screenshot/record the issue
   - Check log: `tail -f /var/log/zomboid-network-chaos.log`

4. **Reset After Testing**:
   ```bash
   sudo ./zomboid-network-chaos.sh reset
   ```

## Ports Being Affected

- **27450**: Main game server port
- **27451**: Query port

## Important Notes

- **Always reset** before applying new conditions
- Conditions only affect traffic on ports 27450 and 27451
- Changes are immediate
- All actions are logged for your bug reports
- You can check status anytime without interrupting tests

## Example Bug Report Format

```
Title: Player inventory desyncs under packet loss

Environment:
- Server: Ubuntu 24.04, Project Zomboid build XXXXX
- Network: 10% packet loss (zomboid-network-chaos.sh)
- Ports: 27450, 27451

Steps to reproduce:
1. Applied: sudo ./zomboid-network-chaos.sh packetloss 10%
2. Connected with 2 players
3. Player A picks up item
4. Player B sees duplicate item appear

Expected: Item should be removed from world
Actual: Item remains visible to other players
```

## Troubleshooting

### Script won't run
- Make sure you're using `sudo`
- Check script is executable: `chmod +x zomboid-network-chaos.sh`

### Network still broken after reset
```bash
sudo ./zomboid-network-chaos.sh reset
# If that doesn't work:
sudo tc qdisc del dev $(ip route | grep default | awk '{print $5}' | head -n1) root
```

### Want to affect all server traffic (not just Zomboid)
Modify the script to remove the port filters, but be careful - this will affect SSH and everything else!

## Advanced: Custom Scenarios

You can combine multiple conditions by editing the script or chaining commands, but generally the `combined` command is your best bet:

```bash
# Combine latency, loss, and jitter
sudo ./zomboid-network-chaos.sh combined 200ms 8% 60ms
```

## Automation Example

To automatically cycle through conditions for stress testing:

```bash
#!/bin/bash
for scenario in 3g 4g bad-wifi satellite; do
    echo "Testing $scenario..."
    sudo ./zomboid-network-chaos.sh $scenario
    sleep 300  # Test for 5 minutes
    sudo ./zomboid-network-chaos.sh reset
    sleep 60   # 1 minute break
done
```

## Creating Custom Scenarios in Config File

You can edit `zomboid-chaos.conf` to add your own scenarios:

### Config File Format
```
scenario_name:type:param1:param2:param3
```

### Examples

**Simple lag:**
```
my_lag_test:lag:250ms:75ms
```

**Packet loss only:**
```
my_loss_test:packetloss:15%
```

**Bandwidth throttle:**
```
my_slow_test:throttle:512kbit
```

**Combined (most common):**
```
my_custom_test:combined:150ms:8%:50ms
```

### Full Custom Config Example

Create your own scenarios based on your bug reports:

```bash
# Edit the config file
sudo nano /etc/zomboid-chaos.conf

# Add your scenarios:
player_report_lag:combined:200ms:5%:60ms
disconnect_bug:packetloss:20%
slow_login:throttle:256kbit
combat_desync:combined:180ms:12%:70ms

# Save and use
sudo ./zomboid-network-chaos.sh load player_report_lag
```

### Testing Workflow with Config

1. **Create scenario based on player report:**
   ```bash
   echo "player123_bug:combined:300ms:10%:100ms" | sudo tee -a /etc/zomboid-chaos.conf
   ```

2. **Test the scenario:**
   ```bash
   sudo ./zomboid-network-chaos.sh load player123_bug
   ```

3. **Document in bug report:**
   ```
   Tested with scenario: player123_bug (300ms ±100ms, 10% loss)
   Config entry: player123_bug:combined:300ms:10%:100ms
   ```

4. **Reset when done:**
   ```bash
   sudo ./zomboid-network-chaos.sh reset
   ```

## Customizing for Different Servers

If you're running multiple Zomboid servers or using non-standard ports:

### Method 1: Edit Variables Config
```bash
sudo nano /etc/zomboid-chaos-vars.conf
```

Uncomment and set:
```bash
PORT1=16261
PORT2=16262
```

### Method 2: Use Environment Variables
```bash
export PORT1=16261
export PORT2=16262
sudo -E ./zomboid-network-chaos.sh lag 100ms
```

### Method 3: Per-Directory Config
Keep different configs for different servers:
```bash
# Server 1 directory
cd /home/zomboid/server1/
cp zomboid-chaos-vars.conf ./
nano zomboid-chaos-vars.conf  # Set PORT1=27450, PORT2=27451

# Server 2 directory  
cd /home/zomboid/server2/
cp zomboid-chaos-vars.conf ./
nano zomboid-chaos-vars.conf  # Set PORT1=16261, PORT2=16262
```

The script automatically finds the config in the current directory!
