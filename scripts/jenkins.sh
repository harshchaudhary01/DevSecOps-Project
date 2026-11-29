#!/bin/bash
# Upgraded Jenkins installation script for Ubuntu (2026 LTS)
set -e

sudo apt update -y
sudo apt install -y fontconfig openjdk-21-jre wget

# Ensure the keyrings directory exists and download the 2026 signing key
sudo mkdir -p /etc/apt/keyrings
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://jenkins.io

# Add the official Jenkins LTS repository
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc]" \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

# Update package index and install Jenkins
sudo apt-get update -y
sudo apt-get install -y jenkins

# Enable and start the Jenkins service
sudo systemctl enable --now jenkins
sudo systemctl status jenkins --no-pager
