role = (File.read(File.expand_path("~/.config/dotfiles/role")).strip rescue "")

brew "stow"
brew "neovim"
brew "tree-sitter-cli"
brew "ripgrep"
brew "tmux"
brew "tpm"
brew "fzf"
brew "zoxide"
brew "tree"
brew "gh"
brew "go"
brew "node"
brew "python"
brew "uv"
brew "rustup"
brew "poppler"

cask "font-jetbrains-mono-nerd-font"
cask "ghostty"
cask "rex-app"
cask "google-chrome"
cask "zed"
cask "claude"
cask "claude-code"

if role != "work"
  cask "tailscale-app"
  cask "notion"
  cask "whatsapp"
  cask "nordvpn"
end

if role == "work"
  tap "hashicorp/tap"
  tap "oven-sh/bun"

  # Cloud and infrastructure
  brew "hashicorp/tap/terraform"
  brew "awscli"
  cask "session-manager-plugin"

  # Containers: Colima runs the Docker VM, so there is no Docker Desktop
  brew "colima"
  brew "docker"
  brew "docker-buildx"

  # Runtimes and API tools. Bun stays on the version eggroll-api's Console pins
  brew "oven-sh/bun/bun@1.5.0"
  brew "httpie"
  cask "bruno"
  cask "db-browser-for-sqlite"

  # AI tools
  cask "amp-app"
  cask "google-gemini"

  # Apps
  cask "notion"
end
