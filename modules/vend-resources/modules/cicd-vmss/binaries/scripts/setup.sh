#!/bin/bash
#
# Agent setup script
#
# Purpose: Setup required components on raw marketplace images at machine creation time
# 

###################################
# Prerequisites

# Set non interactive installation
export DEBIAN_FRONTEND=noninteractive

# Update the list of packages
sudo apt-get update

# Install pre-requisite packages.
sudo apt-get install -yq wget
sudo apt-get install -yq apt-transport-https
sudo apt-get install -yq software-properties-common
sudo apt-get install -yq unzip
sudo apt-get install -yq jq

# Download the Microsoft repository keys
wget -q https://packages.microsoft.com/config/ubuntu/$(lsb_release -rs)/packages-microsoft-prod.deb

# Register the Microsoft repository keys
sudo dpkg -i packages-microsoft-prod.deb

# Delete the Microsoft repository keys file
rm packages-microsoft-prod.deb

# Update the list of packages after we added packages.microsoft.com
sudo apt-get update

###################################
# Install PowerShell
sudo apt-get install -yq powershell

###################################
# Install Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash