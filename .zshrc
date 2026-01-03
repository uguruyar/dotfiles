# Kiro CLI pre block. Keep at the top of this file.
[[ -f "$HOME/Library/Application Support/kiro-cli/shell/zshrc.pre.zsh" ]] && builtin source "$HOME/Library/Application Support/kiro-cli/shell/zshrc.pre.zsh"

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ -f "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"

# PATH configuration
export PATH="/opt/homebrew/bin:$PATH"
export PATH="$PATH:/path/to/your/install/directory"

# Added by Windsurf
export PATH="$HOME/.codeium/windsurf/bin:$PATH"

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# Aliases
alias brewup="brew update && brew upgrade && brew autoremove && brew cleanup --prune=all"
alias cdkinit="cdk init app --language typescript"

# Kiro shell integration
[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"

# Kiro CLI post block. Keep at the bottom of this file.
[[ -f "$HOME/Library/Application Support/kiro-cli/shell/zshrc.post.zsh" ]] && builtin source "$HOME/Library/Application Support/kiro-cli/shell/zshrc.post.zsh"

# --------------------
# git helpers
# --------------------

# returns default branch name (origin/HEAD -> main, master, etc.)
function gdefault() {
  git symbolic-ref --quiet refs/remotes/origin/HEAD \
    | sed 's@^refs/remotes/origin/@@'
}

alias gs="git status"                         # show git status
alias gas="git add -A && git status"          # stage all changes, then status

# commits
alias gc='git commit'                         # git commit (editor)
alias gcm='git commit -m'                     # git commit with message
alias gca='git commit --amend --no-edit'      # amend last commit, keep message

# checkout / branches
alias gco='git checkout'                      # checkout branch / commit

function gcopm() {                            # checkout default branch and pull --rebase
  local main_branch
  main_branch=$(gdefault) || return 1
  git checkout "$main_branch" && git pull --rebase
}

function gnewbr() {                           # checkout default branch, pull, create new branch
  gcopm && git checkout -b "$1"
}

# reset (explicit)
alias grh='git reset --soft HEAD~'             # undo last commit, keep changes staged
alias grhh='git reset --hard HEAD'             # discard all local changes

# logs
alias gl="git --no-pager log --graph --abbrev-commit \
  --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset'"  
                                              # full commit graph log

alias gpr="git pull --rebase && git --no-pager log -15 --graph --abbrev-commit \
  --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)[%an]%Creset'"  
                                              # pull --rebase, then show last 15 commits

# push
alias gpo='git push -u origin HEAD'            # push current branch and set upstream

# add + commit flows
function gac() {                              # add all and commit (any git commit args)
  gas && git commit "$@"
}

function gcp() {                              # add, commit with message, push
  gas && git commit "$1" && gpo
}

function gcpp() {                             # add, commit, pull --rebase, push
  gas && git commit "$1" && gpr && gpo
}

# stash helpers
alias gsu='git stash -u'                      # stash including untracked files
alias gsp='git stash pop'                     # apply and drop latest stash

function gstnewbr() {                         # stash changes, create new branch, restore stash
  git stash -u && gnewbr "$1" && git stash pop
}

# delete all local branches except default
function gdelbr() {                           # force-delete all local branches except default
  local main_branch
  main_branch=$(gdefault) || return 1
  git checkout "$main_branch" || return 1
  git branch --format='%(refname:short)' \
    | grep -vE "^${main_branch}$" \
    | xargs -r git branch -D
}

# --------------------
# PR helper (GitHub)
# --------------------

function pr() {                               # open GitHub compare page for current branch
  local github_url branch_name main_branch opener

  github_url=$(git remote get-url origin \
    | sed -E 's#(git@github.com:|https://github.com/)#https://github.com/#; s#\.git$##')

  branch_name=$(git symbolic-ref --short HEAD)
  main_branch=$(gdefault) || return 1

  case "$(uname)" in
    Darwin) opener='open' ;;                  # macOS
    Linux)  opener='xdg-open' ;;               # Linux
    CYGWIN*|MINGW*) opener='start' ;;          # Windows
    *) return 1 ;;
  esac

  "$opener" "${github_url}/compare/${main_branch}...${branch_name}"
}

function gcpr() {                             # add, commit, push, open PR
  gcp "$1" && pr
}

# --------------------
# general
# --------------------

alias reload='source ~/.zshrc'                # reload zsh config
alias zshrc='code ~/.zshrc'                   # open .zshrc in VS Code

# --------------------
# docker
# --------------------

alias dps='docker ps'                         # list running containers
alias dpsa='docker ps -a'                     # list all containers
alias dcd='docker compose down'               # stop docker compose stack
alias dcu='docker compose up'                 # start docker compose stack
alias dcreset='docker compose down && docker compose up'  
                                              # restart docker compose stack

function dkill() {                            # remove all containers and prune networks
  docker ps -aq | xargs -r docker rm -f
  docker network prune -f
}

# --------------------
# k8s
# --------------------

alias k='kubectl'                             # kubectl shorthand

# --------------------
# nvm (zsh-safe)
# --------------------

export NVM_DIR="$HOME/.nvm"                   # nvm directory
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" # load nvm