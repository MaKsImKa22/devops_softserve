#!/usr/bin/env bash
# Prepares a fresh Ubuntu 24.04 VM: Docker + Jenkins (port 8081).
set -euo pipefail

sudo apt-get update || true  # repos below may not be configured yet
sudo apt-get install -y ca-certificates curl gnupg git jq fontconfig openjdk-21-jre-headless

# --- Docker Engine + Compose plugin ---
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null

# --- Jenkins LTS ---
sudo curl -fsSL -o /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
  | sudo tee /etc/apt/sources.list.d/jenkins.list >/dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin jenkins

# Jenkins on 8081 because the backend uses 8080
sudo mkdir -p /etc/systemd/system/jenkins.service.d
printf '[Service]\nEnvironment="JENKINS_PORT=8081"\n' | sudo tee /etc/systemd/system/jenkins.service.d/override.conf >/dev/null

sudo usermod -aG docker "$USER"
sudo usermod -aG docker jenkins
sudo systemctl daemon-reload
sudo systemctl enable --now docker
sudo systemctl restart jenkins

echo "Docker: $(docker --version)"
echo "Jenkins initial admin password: sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
