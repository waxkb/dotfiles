#!/usr/bin/env bash
# Setup for WPILib FRC inside a distrobox Ubuntu 26.04 container.
# HOST (NixOS, once):
#   distrobox create -i docker.io/library/ubuntu:26.04 --name frc2604
#   distrobox enter frc2604
# THEN (inside frc2604):
#   bash ~/setup-frc-2604.sh
set -e

if ! grep -q '^ID=ubuntu' /etc/os-release 2>/dev/null; then
  echo "ERROR: run this INSIDE the container: distrobox enter frc2604"
  exit 1
fi

echo "==> apt base + build tools"
sudo apt update
sudo apt install -y \
  build-essential git curl wget unzip pkg-config \
  python3 \
  libx11-6 libice6 libsm6 libfontconfig1 libgl1 libxext6 libxrender1 \
  libnspr4 libnss3 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 \
  libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 \
  libgbm1 libcairo2 libpango-1.0-0 libx11-xcb1 fzf starship neovim

  # x11-apps fonts-noto \

# Noble/Resolute rename: libasound2 -> libasound2t64, try both
sudo apt install -y libasound2t64 || sudo apt install -y libasound2 || true

sudo apt install -y wget apt-transport-https gpg

echo "Downloading Eclipse Adoptium GPG key"
wget -qO - https://packages.adoptium.net/artifactory/api/gpg/key/public | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/adoptium.gpg > /dev/null

echo "Configuring Eclipse Adoptium apt repository"
echo "deb https://packages.adoptium.net/artifactory/deb $(awk -F= '/^VERSION_CODENAME/{print$2}' /etc/os-release) main" | sudo tee /etc/apt/sources.list.d/adoptium.list

echo "Updating system"
sudo apt update

echo "Installing Temurin"
sudo apt install -y temurin-21-jdk

# echo "==> helpers to dodge NixOS NIX_LD leak (container only)"
# mkdir -p "$HOME/.local/bin"
# cat > "$HOME/.local/bin/frc-code" <<EOF
# #!/usr/bin/env bash
# # Launch WPILib VS Code without host Nix libs
# exec env -u LD_LIBRARY_PATH -u NIX_LD_LIBRARY_PATH -u NIX_LD "\$HOME/robotics/wpilib/2026/vscode/VSCode-linux-x64/code" --no-sandbox "\$@"
# EOF
# chmod +x "$HOME/.local/bin/frc-code"

echo ""
echo "DONE. Next:"
echo "  1. cd ~/Downloads && tar -xf WPILib_Linux-*.tar.gz && cd WPILib_Linux-*/"
echo "     env -u LD_LIBRARY_PATH -u NIX_LD_LIBRARY_PATH -u NIX_LD ./WPILibInstaller"
echo "  2. launch VS Code: ~/.local/bin/frc-code --new-window ~/robotics/RainMaker26 &"
echo "  3. in VS Code: WPILib: Simulate Robot Code (keep Sim GUI checked)"
echo "  4. quick display test: xclock &"
