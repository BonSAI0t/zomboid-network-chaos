#!/bin/bash

# Zomboid Network Chaos - Installation Script
# This script installs the tool and its configuration files
#
# AI-Assisted Development Disclosure:
# This script was developed using Claude AI (Anthropic) with human review.
# Please report any issues at: https://github.com/BonSAI0t/zomboid-network-chaos/issues

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}=====================================${NC}"
echo -e "${YELLOW}Zomboid Network Chaos - Installer${NC}"
echo -e "${YELLOW}=====================================${NC}"
echo ""

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    echo -e "${RED}Please do NOT run this installer as root${NC}"
    echo "Run as a regular user. It will ask for sudo when needed."
    exit 1
fi

# Check for required tools
echo -e "${YELLOW}Checking dependencies...${NC}"

if ! command -v tc &> /dev/null; then
    echo -e "${RED}Error: 'tc' command not found${NC}"
    echo "Installing iproute2..."
    sudo apt update
    sudo apt install -y iproute2
fi

if ! command -v ip &> /dev/null; then
    echo -e "${RED}Error: 'ip' command not found${NC}"
    echo "Installing iproute2..."
    sudo apt update
    sudo apt install -y iproute2
fi

echo -e "${GREEN}✓ All dependencies satisfied${NC}"
echo ""

# Installation options
echo -e "${YELLOW}Installation Options:${NC}"
echo "1) System-wide installation (recommended)"
echo "   - Script: /usr/local/bin/zomboid-chaos"
echo "   - Configs: /etc/zomboid-chaos*.conf"
echo ""
echo "2) User installation"
echo "   - Script: ~/bin/zomboid-chaos"
echo "   - Configs: ~/zomboid-chaos*.conf"
echo ""
echo "3) Local installation (current directory)"
echo "   - Everything stays in $(pwd)"
echo ""

read -p "Choose installation type [1-3]: " install_type

case $install_type in
    1)
        echo ""
        echo -e "${YELLOW}Installing system-wide...${NC}"
        
        # Install script
        sudo install -m 755 zomboid-network-chaos.sh /usr/local/bin/zomboid-chaos
        echo -e "${GREEN}✓ Script installed to /usr/local/bin/zomboid-chaos${NC}"
        
        # Install configs
        if [ ! -f /etc/zomboid-chaos-vars.conf ]; then
            sudo cp zomboid-chaos-vars.conf /etc/
            echo -e "${GREEN}✓ Variables config installed to /etc/zomboid-chaos-vars.conf${NC}"
        else
            echo -e "${YELLOW}⚠ Variables config already exists, skipping${NC}"
        fi
        
        if [ ! -f /etc/zomboid-chaos.conf ]; then
            sudo cp zomboid-chaos.conf /etc/
            echo -e "${GREEN}✓ Scenarios config installed to /etc/zomboid-chaos.conf${NC}"
        else
            echo -e "${YELLOW}⚠ Scenarios config already exists, skipping${NC}"
        fi
        
        # Create log file with proper permissions
        sudo touch /var/log/zomboid-network-chaos.log
        sudo chmod 644 /var/log/zomboid-network-chaos.log
        echo -e "${GREEN}✓ Log file created at /var/log/zomboid-network-chaos.log${NC}"
        
        echo ""
        echo -e "${GREEN}✓ Installation complete!${NC}"
        echo ""
        echo -e "You can now run: ${YELLOW}sudo zomboid-chaos help${NC}"
        ;;
        
    2)
        echo ""
        echo -e "${YELLOW}Installing for current user...${NC}"
        
        # Create ~/bin if it doesn't exist
        mkdir -p ~/bin
        
        # Install script
        install -m 755 zomboid-network-chaos.sh ~/bin/zomboid-chaos
        echo -e "${GREEN}✓ Script installed to ~/bin/zomboid-chaos${NC}"
        
        # Install configs
        if [ ! -f ~/zomboid-chaos-vars.conf ]; then
            cp zomboid-chaos-vars.conf ~/
            echo -e "${GREEN}✓ Variables config installed to ~/zomboid-chaos-vars.conf${NC}"
        else
            echo -e "${YELLOW}⚠ Variables config already exists, skipping${NC}"
        fi
        
        if [ ! -f ~/zomboid-chaos.conf ]; then
            cp zomboid-chaos.conf ~/
            echo -e "${GREEN}✓ Scenarios config installed to ~/zomboid-chaos.conf${NC}"
        else
            echo -e "${YELLOW}⚠ Scenarios config already exists, skipping${NC}"
        fi
        
        # Add ~/bin to PATH if not already there
        if [[ ":$PATH:" != *":$HOME/bin:"* ]]; then
            echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
            echo -e "${YELLOW}Added ~/bin to PATH in ~/.bashrc${NC}"
            echo -e "${YELLOW}Run: source ~/.bashrc or start a new terminal${NC}"
        fi
        
        echo ""
        echo -e "${GREEN}✓ Installation complete!${NC}"
        echo ""
        echo -e "You can now run: ${YELLOW}sudo ~/bin/zomboid-chaos help${NC}"
        echo -e "Or after reloading bashrc: ${YELLOW}sudo zomboid-chaos help${NC}"
        ;;
        
    3)
        echo ""
        echo -e "${YELLOW}Local installation - no changes made${NC}"
        
        # Just make the script executable
        chmod +x zomboid-network-chaos.sh
        echo -e "${GREEN}✓ Made script executable${NC}"
        
        echo ""
        echo -e "${GREEN}✓ Setup complete!${NC}"
        echo ""
        echo -e "You can now run: ${YELLOW}sudo ./zomboid-network-chaos.sh help${NC}"
        ;;
        
    *)
        echo -e "${RED}Invalid choice. Exiting.${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${YELLOW}=====================================${NC}"
echo -e "${YELLOW}Quick Start:${NC}"
echo -e "${YELLOW}=====================================${NC}"
echo ""
echo "1. View available scenarios:"

if [ "$install_type" = "1" ]; then
    echo -e "   ${GREEN}sudo zomboid-chaos list${NC}"
elif [ "$install_type" = "2" ]; then
    echo -e "   ${GREEN}sudo ~/bin/zomboid-chaos list${NC}"
else
    echo -e "   ${GREEN}sudo ./zomboid-network-chaos.sh list${NC}"
fi

echo ""
echo "2. Test a scenario:"

if [ "$install_type" = "1" ]; then
    echo -e "   ${GREEN}sudo zomboid-chaos load 3g${NC}"
elif [ "$install_type" = "2" ]; then
    echo -e "   ${GREEN}sudo ~/bin/zomboid-chaos load 3g${NC}"
else
    echo -e "   ${GREEN}sudo ./zomboid-network-chaos.sh load 3g${NC}"
fi

echo ""
echo "3. Check status:"

if [ "$install_type" = "1" ]; then
    echo -e "   ${GREEN}sudo zomboid-chaos status${NC}"
elif [ "$install_type" = "2" ]; then
    echo -e "   ${GREEN}sudo ~/bin/zomboid-chaos status${NC}"
else
    echo -e "   ${GREEN}sudo ./zomboid-network-chaos.sh status${NC}"
fi

echo ""
echo "4. Reset when done:"

if [ "$install_type" = "1" ]; then
    echo -e "   ${GREEN}sudo zomboid-chaos reset${NC}"
elif [ "$install_type" = "2" ]; then
    echo -e "   ${GREEN}sudo ~/bin/zomboid-chaos reset${NC}"
else
    echo -e "   ${GREEN}sudo ./zomboid-network-chaos.sh reset${NC}"
fi

echo ""
echo -e "${YELLOW}For help:${NC}"

if [ "$install_type" = "1" ]; then
    echo -e "   ${GREEN}sudo zomboid-chaos help${NC}"
elif [ "$install_type" = "2" ]; then
    echo -e "   ${GREEN}sudo ~/bin/zomboid-chaos help${NC}"
else
    echo -e "   ${GREEN}sudo ./zomboid-network-chaos.sh help${NC}"
fi

echo ""
echo -e "${GREEN}Happy testing! 🎮🧟${NC}"
