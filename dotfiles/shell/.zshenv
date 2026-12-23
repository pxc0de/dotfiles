for prefix in /opt/homebrew /usr/local; do
  [[ -x $prefix/bin/brew ]] && eval "$($prefix/bin/brew shellenv)" && break
done
typeset -U path
path+=(~/.local/bin ~/.cargo/bin ~/go/bin)
# Guards that stand in front of real tools, such as terraform. They come first
# so every shell, script and agent started from here goes through them.
path=(~/.local/guard $path)

# One shared copy of each Terraform provider instead of one per folder.
# Terraform ignores the cache unless the folder already exists.
export TF_PLUGIN_CACHE_DIR=~/.terraform.d/plugin-cache
[[ -d $TF_PLUGIN_CACHE_DIR ]] || mkdir -p $TF_PLUGIN_CACHE_DIR

# Keep Claude Code auto-memory disabled across all projects and sub-invocations.
export CLAUDE_CODE_DISABLE_AUTO_MEMORY=1
