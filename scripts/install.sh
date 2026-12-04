#!/usr/bin/env bash
# install.sh - installeert en start de EasyDevOps frontend
# Getest op Ubuntu Server 24.04 LTS.
#
# Stappen:
#   1. .NET SDK 8 installeren
#   2. Git installeren
#   3. De EasyDevOps-repository clonen (of bijwerken als hij er al is)
#   4. De .NET frontend EasyDevOps starten

set -e   # stop direct als een stap mislukt

REPO_URL="https://github.com/BoazStudent/EasyDevOps.git"
DOELMAP="$HOME/EasyDevOps"

echo "=== Stap 1: .NET SDK 8 installeren ==="
sudo apt-get update
sudo apt-get install -y dotnet-sdk-8.0
dotnet --list-sdks

echo "=== Stap 2: Git installeren ==="
sudo apt-get install -y git
git --version

echo "=== Stap 3: Repository clonen ==="
if [ -d "$DOELMAP/.git" ]; then
    echo "Repository staat er al, laatste versie ophalen met git pull"
    git -C "$DOELMAP" pull
else
    git clone "$REPO_URL" "$DOELMAP"
fi

echo "=== Stap 4: EasyDevOps frontend starten ==="
cd "$DOELMAP/frontend/EasyDevOps"
export DOTNET_CLI_TELEMETRY_OPTOUT=1
dotnet run
