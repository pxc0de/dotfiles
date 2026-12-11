role = (File.read(File.expand_path("~/.config/dotfiles/role")).strip rescue "")

tap "stablyai/orca"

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
cask "stablyai/orca/orca"

if role != "work"
  cask "tailscale-app"
  cask "notion"
  cask "whatsapp"
  cask "nordvpn"
end

if role == "work"
  tap "hashicorp/tap"

  brew "hashicorp/tap/terraform"
  brew "awscli"
  cask "session-manager-plugin"
end
