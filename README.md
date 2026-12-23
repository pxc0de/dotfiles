# dotfiles

One command sets up a Mac for coding: tools, apps, editor, terminal and system settings. Works on Apple Silicon and Intel.

Each Mac has one account, the administrator created in Setup Assistant, and one of three roles:

| Role | Mac | Runs | GitHub access | SSH |
|---|---|---|---|---|
| `main` | Your laptop | You, and your personal data | Your account, with an SSH key | Connects to the headless Mac, accepts nothing |
| `headless` | An iMac or Mac mini | Always-on AI agents | Your account, with an SSH key | Accepts logins from the main Mac |
| `work` | Your work laptop | Your job | None. You add your work account yourself. | None set up |

`main` and `headless` are personal Macs. They also get the personal apps at the end of the `Brewfile`: Tailscale, Notion, WhatsApp and NordVPN. A `work` Mac gets the shared tools and apps, which include Claude and Claude Code, plus the [work tools](#work-tools).

On the personal Macs, agents run as you and have full access to your GitHub account. On the headless Mac, nothing can sign in to the main Mac or reach it over Tailscale, so a misbehaving agent there stays on that Mac. It still reaches the internet as normal.

The setup doesn't cover fine-grained personal access tokens. Use one on the headless Mac instead of your account's SSH key if you want agents to:

- reach only the repos you choose, not every repo you own
- have only the permissions you choose, such as Contents and Pull requests, and never delete repos, change their settings or add SSH keys and tokens to your account
- lose access on a set date, when the token expires

To switch after the setup, create the token at [Settings > Developer settings > Fine-grained tokens](https://github.com/settings/personal-access-tokens/new), then on the headless Mac:

```bash
gh auth logout -h github.com
gh auth login -h github.com --with-token   # paste the token, press Return, then Control-D
gh config set -h github.com git_protocol https
GIT_CONFIG_GLOBAL=~/.gitconfig gh auth setup-git -h github.com
git -C ~/dotfiles remote set-url origin https://github.com/pxc0de/dotfiles.git
```

Then delete the headless Mac's key under [Settings > SSH and GPG keys](https://github.com/settings/keys), and `~/.ssh/id_ed25519` on that Mac. `GIT_CONFIG_GLOBAL` keeps git's credential setting out of this repo's tracked git config. Rerunning the setup undoes the switch: it signs `gh` in to your account again and adds a new SSH key.

The setup is safe to rerun. It updates its copy of this repo and skips whatever is already done. A yellow `warning:` line means one step failed and the rest still ran.

## New Macs

Set up the two personal Macs in either order, then Tailscale and SSH, which need both. For a work Mac, see [Work Mac](#5-work-mac).

### 1. Main Mac

1. In Setup Assistant, create your account, sign in to your Apple ID and leave FileVault on.
2. In Safari, sign in to GitHub.
3. In Terminal, run:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/pxc0de/dotfiles/main/setup.sh | bash
   ```

   Answer its questions:

   | Prompt | Answer |
   |---|---|
   | `Password:` | Your account password |
   | `Is this Mac main, headless or work?` | `main` |
   | GitHub one-time code | Press Return, then enter the code in Safari and authorize |
   | Two passphrases, one per SSH key | New passphrases. Keychain remembers them. |

   It installs the Xcode Command Line Tools, Homebrew and the `Brewfile`, including the personal apps, makes SSH keys-only and turns on the firewall. It makes an SSH key for GitHub and adds it to your account, and `~/.ssh/mac` for logging in to the headless Mac. It then links the dotfiles, installs the Rust toolchain and the tmux and Neovim plugins, and applies `macos.sh`. Homebrew asks for your password again before apps with an installer, such as Tailscale. If macOS later asks whether an app may accept incoming connections, choose Deny.
4. Restart the Mac.
5. Open Ghostty and check:

   | Command | Expected |
   |---|---|
   | `ssh -T git@github.com` | `Hi <github-user>! You've successfully authenticated` |
   | `git -C ~/dotfiles remote get-url origin` | Starts with `git@github.com:` |
   | `ls ~/.ssh` | Includes `id_ed25519` and `mac` |

   Then run the [checks for every Mac](#checks-for-every-mac).

### 2. Headless Mac

1. In Setup Assistant, create your account, sign in to your Apple ID and leave FileVault on.
2. In Safari, sign in to GitHub.
3. In Terminal, run the same command:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/pxc0de/dotfiles/main/setup.sh | bash
   ```

   Answer its questions:

   | Prompt | Answer |
   |---|---|
   | `Password:` | Your account password |
   | `Is this Mac main, headless or work?` | `headless` |
   | GitHub one-time code | Press Return, then enter the code in Safari and authorize |
   | One passphrase, for the GitHub SSH key | A new passphrase. Keychain remembers it. |

   It installs and configures the same things as on the main Mac, without the `~/.ssh/mac` key, since the headless Mac never logs in to the main Mac. It also installs Ghostty's terminfo for SSH sessions from the main Mac, keeps the Mac awake and turns it back on after a power failure.
4. Restart the Mac.
5. Open Ghostty and check:

   | Command | Expected |
   |---|---|
   | `ssh -T git@github.com` | `Hi <github-user>! You've successfully authenticated` |
   | `git -C ~/dotfiles remote get-url origin` | Starts with `git@github.com:` |
   | `pmset -g \| grep -E '^ *(sleep\|autorestart)'` | `sleep 0` and `autorestart 1` |
   | `ls -ld ~/.ssh` | Starts with `drwx------`, not `l` |
   | `ls ~/.ssh` | Includes `id_ed25519`, but no `mac` |
   | `id -un` | Your account name, which is `<user>` below |

   Then run the [checks for every Mac](#checks-for-every-mac).

### 3. Tailscale

1. The setup installed Tailscale on both Macs. Open it on each and sign in with the same login, protected by two-factor. Install it on your phone too if you want to open dev servers from it.
2. On the main Mac, run `pbcopy < ~/dotfiles/tailscale.json`. In the [admin console](https://login.tailscale.com/admin/acls), select everything under **Access controls**, paste over it and save. The console refuses to save if the policy's tests fail.
3. Under [**Machines**](https://login.tailscale.com/admin/machines), open each device's ⋯ menu, choose **Edit ACL tags** and add one tag: `tag:main` for the main Mac, `tag:headless` for the headless Mac and `tag:phone` for your phone. Untagged devices lose access.
4. The headless Mac's name in that list, such as `my-imac`, is `<headless-mac>` below.

The main Mac can reach the headless Mac. The phone reaches the headless Mac's web ports but not SSH. The headless Mac can't start a connection to any of them. Don't add a `funnel` attribute to the policy: without one, nothing on the headless Mac can share a port with the public internet.

### 4. SSH from the main Mac to the headless Mac

1. On the headless Mac, open System Settings > General > Sharing and turn on **Remote Login**. Under ⓘ, set **Allow access for** to Only these users, remove Administrators and add your account. Leave full disk access off. On the main Mac, leave Remote Login off.
2. On the main Mac, copy its public key:

   ```bash
   pbcopy < ~/.ssh/mac.pub
   ```
3. On the headless Mac, add it:

   ```bash
   pbpaste >> ~/.ssh/authorized_keys
   ```

   If pasting doesn't work, turn on Handoff and Bluetooth on both Macs, or AirDrop `mac.pub` and run `cat ~/Downloads/mac.pub >> ~/.ssh/authorized_keys` instead. Copy only the `.pub` file, and never add a key from the headless Mac to the main Mac.
4. On the main Mac, point `mac` at the headless Mac, then open a new Ghostty tab:

   ```bash
   echo 'MAC=<user>@<headless-mac>' >> ~/.zshrc.local
   ```
5. From the main Mac, check:

   | Command | Expected |
   |---|---|
   | `mac whoami` | `<user>`, after you type `yes` to accept the host key the first time |
   | `ssh -o PubkeyAuthentication=no <user>@<headless-mac>` | `Permission denied`, with no password prompt |
6. Restart the headless Mac and run `mac whoami` again once it's back. FileVault waits for your password at the login screen, and Tailscale may not run until you log in. If it doesn't connect, log in at the headless Mac's keyboard; it will need that after every restart.

### 5. Work Mac

The setup needs an administrator account, because it installs Homebrew and turns on the firewall. Check that your company allows Homebrew and personal dotfiles on its Mac before you start.

1. Set up the Mac the way your IT team asks.
2. In Terminal, run the same command and answer `work`:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/pxc0de/dotfiles/main/setup.sh | bash
   ```

   It asks once for the name, email and GitHub org for work commits, and saves them in `~/.config/git/work`, outside this public repo. It installs the Xcode Command Line Tools, Homebrew and the shared part of the `Brewfile`, plus the [work tools](#work-tools), turns on the firewall, links the dotfiles, installs the Rust toolchain and the tmux and Neovim plugins, and applies `macos.sh`. It doesn't:

   - sign in to GitHub or make SSH keys
   - change the SSH server
   - link the `ssh` dotfiles, which hold your personal keys
   - install Tailscale or the other personal apps

   Skip [Tailscale](#3-tailscale) and [SSH](#4-ssh-from-the-main-mac-to-the-headless-mac) on a work Mac, and don't add it to your tailnet.

   Its copy of this repo stays read-only over HTTPS. Edit this repo from a personal Mac.
3. Sign in to GitHub yourself with `gh auth login`. [Git](#git) picks the commit identity by folder, so don't run `git config --global user.name` or `user.email`: with no `~/.gitconfig`, `--global` writes into this repo's `dotfiles/git/.config/git/config`.
4. Restart the Mac, then run the [checks for every Mac](#checks-for-every-mac). `sudo fdesetup list` may also list accounts your IT team manages, and its device management may turn the firewall off again.

#### Work tools

| Tool | Source | Notes |
|---|---|---|
| Terraform, AWS CLI, Session Manager plugin | `Brewfile` | |
| TFLint | `setup.sh` | Latest release binary in `~/.local/bin`, checked against the release checksums. |
| Colima, Docker CLI, docker-buildx | `Brewfile` | Docker without Docker Desktop. Start with `colima start`. The VM lives in `~/.colima`. |
| Bun 1.5.0 | `Brewfile` | Pinned to the version eggroll-api's Console names. |
| HTTPie, Bruno, DB Browser for SQLite | `Brewfile` | For exploring eggroll-api's API and SQLite ledger. |
| Python 3.14 | `setup.sh` | `uv python install 3.14`, which eggroll-api pins. |
| Amp CLI and desktop | `setup.sh`, `Brewfile` | The CLI uses Amp's own installer in `~/.amp/bin`. Run `amp login`. The setup copies `templates/amp-settings.json` once, and the settings stay on the Mac. |
| Pi CLI | `setup.sh` | Pi's own installer in `~/.pi/agent`, updated with `pi update`. Run `/login` inside `pi`. |
| Antigravity CLI (`agy`) and Gemini | `setup.sh`, `Brewfile` | |

The company's device management installs Jamf Protect. Leave it alone.

Settings you add on a work Mac go in files outside this repo: `~/.zshrc.local`, `~/.config/git/work` and `~/.ssh/config`. Don't create `~/.gitconfig`: git reads it last, so an identity or hook setting in it overrides this repo's, and the setup warns if it finds one. Keep work registries and tokens out of `~/.npmrc`: it links into this repo, so `npm login` and `npm config set` write into the repo. Put them in each project's `.npmrc` instead. Install scripts are off; if a work project needs them, run `npm install --ignore-scripts=false` there.

### Checks for every Mac

In Ghostty:

| Command | Expected |
|---|---|
| `which nvim node python cargo` | All under `/opt/homebrew`, or `/usr/local` on Intel |
| `npm config get ignore-scripts` | `true` |
| `ls -ld ~` | Starts with `drwx------` |
| `brew bundle check --file ~/dotfiles/Brewfile` | `The Brewfile's dependencies are satisfied.` |
| `sudo fdesetup list` | Your account |
| `/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate` | `Firewall is enabled` |
| `git -C ~/dotfiles whoami` | Your personal name and email, from `~/.config/git/config` |
| `git verify-emails` | Every commit email marked `verified` |
| `which terraform` | `~/.local/guard/terraform` |
| `agents-link --check` | `AGENTS.md and CLAUDE.md are linked everywhere.` |
| `agents-sync --check ~` | `Agent setup is in order.` |

On a work Mac, `git -C ~/code/work/<repo> whoami` shows the work name and email, from `~/.config/git/work`.

## Daily use

`mac` opens a shell on the headless Mac and `mac <command>` runs one command there:

```bash
mac                          # open a shell
mac whoami                   # run one command
mac -t tmux new -A -s main   # attach to the main session, creating it if needed
mac -t tmux attach           # attach to the most recent session
mac -t tmux attach -t work   # attach to a named session
mac tmux ls                  # list sessions
```

tmux needs `-t`, which gives the command a terminal. Detach with `prefix d` and the session keeps running. Run agents inside tmux so they keep running after you disconnect. Never use `ssh -A`. It would let the headless Mac use your keys.

The firewall blocks other devices from reaching servers you run, such as `npm run dev`. To open one from the main Mac or your phone, keep it on localhost and share it over the tailnet, on the headless Mac:

```bash
/Applications/Tailscale.app/Contents/MacOS/Tailscale serve --bg 3000   # https://<headless-mac>.<tailnet>.ts.net
/Applications/Tailscale.app/Contents/MacOS/Tailscale serve status
/Applications/Tailscale.app/Contents/MacOS/Tailscale serve reset       # stop sharing
```

## Git

The `git` package links `~/.config/git/`: the config, the global ignore file and the hooks. Every Mac links it.

**Identity by folder.** Commits use your personal identity, except in repos whose git folder is under `~/code/work/`. Those include `~/.config/git/work`, which the setup writes on a work Mac. Two aliases help:

- `git whoami` shows the name and email this repo commits with, and which file they came from.
- `git fix-author` resets the last commit's author to the current identity.

`git verify-emails` checks that GitHub has verified every commit email, so commits link to your account. It needs `gh auth refresh -h github.com -s user` once.

**Global ignore.** Agent instruction files (`CLAUDE.md`, `AGENTS.md` and others), skills (`SKILL.md`, `skills-lock.json`) and agent folders (`.claude/`, `.agents/` and others) never get added to a repo. Files a repo already tracks stay tracked.

The one exception is `agents/` in this repo, which its `.gitignore` tracks.

**Hooks.** `core.hooksPath` points every repo at `~/.config/git/hooks/`. After its own checks, each hook runs the repo's hook of the same name from `.git/hooks/`, if there is one.

| Hook | Refuses |
|---|---|
| `pre-commit` | Committing in a reference clone under `~/code/work/refs/`. A repo-specific `user.name` or `user.email`, or an author or committer that doesn't match the folder's identity. A work-org repo outside `~/code/work/`, or another owner's repo inside it. Committing on `main` or `master` in a work repo. Staged `.env` files (templates such as `.env.example` are fine), model weights, datasets, build output, Terraform state and `.tfvars`, files over 5 MB, and anything `gitleaks` flags as a secret. |
| `commit-msg` | `Co-Authored-By`, `Assisted-by` and `Amp-Thread` trailers, "Generated with" or "Generated by" lines, the 🤖 emoji, and links to agent threads. |
| `pre-push` | Pushing to `main` or `master` in a work repo. Force-pushes: any branch in a work repo, and `main` or `master` anywhere else. |

The work org comes from `work.org` in `~/.config/git/work`. Never skip the hooks with `--no-verify`. If one blocks something it shouldn't, fix the hook here.

## Commands and guards

The `bin` package links commands into `~/.local/bin` and guards into `~/.local/guard`.

- `agents-link [--check] [folder...]` keeps `AGENTS.md` and `CLAUDE.md` linked in every folder under `~/code`, or the folders you name. Where only one is a file, the other becomes a link to it. Identical files become a link. Different files, and broken links, are reported for you to merge by hand. `--check` only reports. It skips `node_modules` and the reference clones in `~/code/work/refs/`.
- `~/.local/guard/terraform` stands in front of Terraform. `.zshenv` and `.zshrc` put `~/.local/guard` first on the `PATH`, so shells, scripts and agents started from them all go through it. Under `~/code/work/`, it refuses `apply`, `destroy`, `import`, `taint`, `untaint`, `force-unlock`, `state rm`/`mv`/`push`/`replace-provider` and `workspace new`/`delete`, because only CI applies Terraform there. `plan` and other read-only commands run as normal. In a folder named `bootstrap`, it asks you to type `<command> bootstrap` first, and it refuses agents and scripts, which have no terminal. Outside `~/code/work/`, Terraform runs untouched.

## Agents

`agents-sync` shares one copy of each skill and MCP config between Claude Code, Amp, Pi and Antigravity (`agy`), using symlinks.

**Global.** `agents/AGENTS.md` and the two skills in `agents/skills/`, `writing` and `commit`. There are no global MCP servers.

**Per project.** Put skills in `.agents/skills/` and MCP servers in `.mcp.json`, then run `agents-sync` in the project folder.

| Tool | Skills | MCP |
|---|---|---|
| Claude Code | links in `.claude/skills/` | `.mcp.json` |
| Pi | `.agents/skills/` | `.pi/mcp.json` links to `.mcp.json` |
| Amp | `.agents/skills/` | add with `amp mcp add --workspace`, because it cannot read `.mcp.json` |
| `agy` | `.agents/skills/` | a plugin in `.agents/plugins/` links to `.mcp.json` |

The global git ignore hides these files, so they stay on this Mac. `agents-sync --check` changes nothing and reports missing links and anything installed globally. It cannot see skills or MCP servers held in your claude.ai or Amp accounts.

## Updates

Run the setup again on each Mac:

```bash
curl -fsSL https://raw.githubusercontent.com/pxc0de/dotfiles/main/setup.sh | bash
```

It asks for your password and offers the saved role from `~/.config/dotfiles/role`; press Return to keep it. It installs new `Brewfile` entries, upgrades everything, relinks the dotfiles and updates Rust and the tmux and Neovim plugins. Commit `lazy-lock.json` if it changed.

A file in the way of a link moves to `.bak`.

Nothing is uninstalled, even after you remove it from the `Brewfile`. To remove one app or tool, run `brew uninstall --cask <app>` or `brew uninstall <tool>` on each Mac. To remove everything that isn't in the `Brewfile`, preview the list first:

```bash
brew bundle cleanup --file ~/dotfiles/Brewfile          # lists what would be removed
brew bundle cleanup --file ~/dotfiles/Brewfile --force  # removes it
```

`cleanup` also removes anything you installed with `brew install` but never added to the `Brewfile`. It leaves apps from the App Store or a downloaded installer alone, because Homebrew doesn't manage them.

## Forking

Change `REPO_URL` in `setup.sh`, the `curl` URLs here, your name and email in `dotfiles/git/.config/git/config`, and the `Brewfile`. The work identity isn't in the repo: the setup asks for it on a work Mac.

## Layout

| Path | Contents |
|---|---|
| `Brewfile` | Tools and apps for every Mac, and personal apps for `main` and `headless`. |
| `setup.sh` | The whole setup, for any role. |
| `macos.sh` | System settings, including a private home folder. |
| `tailscale.json` | Tailscale policy letting the main Mac reach the headless Mac, with tests. |
| `dotfiles/` | One [GNU Stow](https://www.gnu.org/software/stow/) package per program, plus `bin` for the [commands and guards](#commands-and-guards). |

`dotfiles/npm/.npmrc` turns off npm install scripts. Allow them for one install with `npm install --ignore-scripts=false`.

To try a tool without adding it to the `Brewfile`, install it in your home folder: `uv tool install`, `cargo install`, `go install`, `npm install -g` or a binary in `~/.local/bin`, which come after Homebrew on the `PATH` (only `~/.local/guard` comes before it), and apps in `~/Applications`. Add keepers to the `Brewfile`.

Per-Mac settings, such as private aliases, go in `~/.zshrc.local`, which isn't in the repo.
