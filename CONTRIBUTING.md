# Contributing to Zomboid Network Chaos

Thank you for your interest in contributing! This tool is built for the Project Zomboid community, and we welcome contributions from everyone.

## 🤖 AI-Assisted Development Disclosure

This project was developed using Claude AI (Anthropic)

We welcome both human and AI-assisted contributions, provided they meet our quality standards and are properly reviewed.

## How to Contribute

### Reporting Bugs

If you find a bug in the tool itself (not game bugs):

1. Check [existing issues](https://github.com/BonSAI0t/zomboid-network-chaos/issues) first
2. Create a new issue with:
   - Your OS and version
   - Output of `sudo ./zomboid-network-chaos.sh show-config`
   - Steps to reproduce
   - Expected vs actual behavior
   - Relevant log entries from `/var/log/zomboid-network-chaos.log`

### Suggesting Enhancements

We're open to new features! Open an issue with:

- Clear description of the feature
- Use case / why it's needed
- Example of how it would work
- Whether you're willing to implement it

### Contributing Code

1. **Fork the repository**

2. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Follow the existing code style
   - Add comments for complex logic
   - Test thoroughly on Ubuntu 24.04

4. **Test your changes**
   ```bash
   # Test basic functionality
   sudo ./zomboid-network-chaos.sh help
   sudo ./zomboid-network-chaos.sh status
   sudo ./zomboid-network-chaos.sh list
   
   # Test a scenario
   sudo ./zomboid-network-chaos.sh load 3g
   sudo ./zomboid-network-chaos.sh reset
   
   # Test with different ports
   export PORT1=16261
   export PORT2=16262
   sudo -E ./zomboid-network-chaos.sh show-config
   ```

5. **Commit your changes**
   ```bash
   git commit -m "Add feature: description"
   ```

6. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request**

## Contributing Test Scenarios

One of the easiest ways to contribute is by adding useful test scenarios to `zomboid-chaos.conf`.

### Good Scenario Contributions

1. **Real-world based**: Based on actual player-reported issues
   ```bash
   github_issue_123:combined:180ms:8%:50ms
   ```

2. **Well-documented**: Include a comment explaining what it tests
   ```bash
   # Tests rubber-banding with Australian players connecting to US servers
   au_to_us_rubberband:combined:200ms:5%:60ms
   ```

3. **Realistic values**: Based on actual network measurements
   ```bash
   # Measured on Telstra 4G in rural Victoria
   telstra_rural_4g:combined:120ms:3%:40ms
   ```

### Scenario Naming Convention

- Use underscores for spaces: `bad_wifi` not `bad-wifi`
- Be descriptive: `mobile_3g_congested` not `test1`
- Include context: `github_issue_123` or `player_report_lag`

### Testing Your Scenarios

Before submitting:

1. Test the scenario on an actual Zomboid server
2. Verify it reproduces the expected behavior
3. Document what issue/condition it's designed to test
4. Note the results in your PR

## Code Style Guidelines

### Bash Script Style

- Use 4 spaces for indentation (not tabs)
- Include comments for non-obvious logic
- Use meaningful variable names
- Follow existing function naming patterns
- Add verbose logging with `log_verbose` for debugging

### Configuration Files

- Keep comments clear and helpful
- Include examples in comments
- Use consistent formatting
- Explain units (ms, kbit, %, etc.)

### Documentation

- Update README.md for new features
- Update TESTING-SCENARIOS.md for new scenarios
- Keep examples working and tested
- Use clear, simple language

## Development Setup

### Prerequisites

```bash
# Ubuntu 24.04 recommended
sudo apt update
sudo apt install iproute2  # Provides 'tc' command
```

### Testing Environment

For development, you might want to:

```bash
# Create a test directory
mkdir ~/zomboid-chaos-test
cd ~/zomboid-chaos-test

# Copy files
cp /path/to/zomboid-network-chaos.sh ./
cp /path/to/zomboid-chaos.conf ./
cp /path/to/zomboid-chaos-vars.conf ./

# Test without affecting system configs
./zomboid-network-chaos.sh help
```

### Running Tests

Currently tests are manual. Future automation would be welcome!

```bash
# Test basic commands
sudo ./zomboid-network-chaos.sh help
sudo ./zomboid-network-chaos.sh list
sudo ./zomboid-network-chaos.sh show-config

# Test network manipulation
sudo ./zomboid-network-chaos.sh lag 100ms
sudo ./zomboid-network-chaos.sh status
sudo ./zomboid-network-chaos.sh reset

# Test config loading
sudo ./zomboid-network-chaos.sh load 3g
sudo ./zomboid-network-chaos.sh reset

# Test error handling
./zomboid-network-chaos.sh lag 100ms  # Should fail without sudo
sudo ./zomboid-network-chaos.sh lag   # Should fail with helpful message
sudo ./zomboid-network-chaos.sh load nonexistent  # Should list scenarios
```

## Pull Request Process

1. **Update documentation** if adding features
2. **Test on Ubuntu 24.04** at minimum
3. **Keep PRs focused** - one feature/fix per PR
4. **Write clear commit messages**
5. **Respond to review comments** promptly

### PR Checklist

- [ ] Code follows existing style
- [ ] All commands tested manually
- [ ] Documentation updated
- [ ] Config files updated if needed
- [ ] No unintended changes to existing functionality
- [ ] Clear description of changes in PR

## Areas We Need Help

### High Priority

- [ ] Automated testing framework
- [ ] More realistic scenarios based on real-world data
- [ ] Support for other Linux distributions
- [ ] Better error handling and user feedback
- [ ] Notification integrations (Discord, Slack)

### Medium Priority

- [ ] Web UI for easier management
- [ ] Real-time graphing of network conditions
- [ ] Integration with monitoring tools
- [ ] Auto-detection of Zomboid server ports
- [ ] Scenario recommendation based on symptoms

### Nice to Have

- [ ] Docker container version
- [ ] MacOS support (using pfctl instead of tc)
- [ ] Windows support guide (using Clumsy)
- [ ] Ansible playbook for easy deployment
- [ ] Prometheus exporter for metrics

## Questions?

- Open a [Discussion](https://github.com/yourusername/zomboid-network-chaos/discussions)
- Comment on relevant issues
- Reach out to maintainers

## Code of Conduct

Be respectful and constructive. We're all here to improve testing for the Zomboid community.

## AI-Assisted Contributions

We accept AI-assisted contributions with the following guidelines:

1. **Disclosure Required**: If you use AI tools (ChatGPT, Claude, Copilot, etc.) to generate code or documentation, please mention it in your PR description
2. **Testing Required**: All code must be tested on actual systems before submission

Example PR description:
```markdown
## Changes
- Added feature X
- Fixed bug Y

## AI Assistance
This PR used Claude AI to generate the initial implementation of feature X.
```

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing! 🎮🧟