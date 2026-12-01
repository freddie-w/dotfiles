# fzf utilities

# key bindings (ctrl-r, ctrl-t, alt-c) and ** completion
if [[ $- == *i* ]]; then
  _fzf_shell="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/fzf/shell"
  [[ -r "$_fzf_shell/completion.zsh" ]] && source "$_fzf_shell/completion.zsh"
  [[ -r "$_fzf_shell/key-bindings.zsh" ]] && source "$_fzf_shell/key-bindings.zsh"
  unset _fzf_shell
fi

# cd into a subdirectory (recursive, uses fd)
fcd() {
  local dir
  dir=$(fd --type d | fzf +m --preview "ls {}") && cd "$dir"
}

# cd into an immediate subdirectory (fast, no recursion)
fls() {
  local dir
  dir=$(ls -d */ | fzf +m --preview "ls {}") && cd "$dir"
}

# open a file in $EDITOR
fe() {
  local file
  file=$(fd --type f | fzf --preview "bat --color=always {}") && ${EDITOR:-vim} "$file"
}

# checkout a git branch (deduped: local wins over remote)
fbr() {
  local branch
  branch=$(git branch --all --sort=-committerdate | grep -v HEAD | sed "s/.* //" | sed "s#remotes/origin/##" | awk "!seen[\$0]++" | fzf +m --preview "git log --oneline -20 {}") &&
    git checkout "$branch"
}

# cd into a git worktree
fwt() {
  local dir
  dir=$(git worktree list | fzf +m --preview "git -C {1} status --short && echo && git -C {1} log --oneline -20" | awk "{print \$1}") &&
    [ -n "$dir" ] && cd "$dir"
}

# Use the local override, the conventional projects directory, or cwd.
_project_root() {
  if [[ -n $PROJECTS_DIR ]]; then
    print -r -- "$PROJECTS_DIR"
  elif [[ -d $HOME/Projects ]]; then
    print -r -- "$HOME/Projects"
  else
    print -r -- "$PWD"
  fi
}

# cd into a project
frepo() {
  local root=$(_project_root) dir
  local -a dirs=("$root"/*(/N))
  (( ${#dirs} )) || return 1
  dir=$(printf '%s\n' "${dirs[@]}" | fzf +m --preview "ls {}") && cd -- "$dir"
}

# npm scripts picker
fnpm() {
  local script
  script=$(jq -r ".scripts | keys[]" package.json | fzf --preview "jq -r \".scripts.\\\"{}\\\"\" package.json")
  [ -n "$script" ] && npm run "$script"
}

# copy files (e.g. a repo's .env into its worktree): pick sources, then a
# destination under cwd. Sources come from `fcp <dir>`, else the current repo's
# main checkout, else $FCP_ROOT or the configured projects directory.
# Searches hidden and gitignored files, since that's where .env files are,
# but skips caches, dependencies and agent worktrees (copies of whole repos).
fcp() {
  local root=$1
  [[ -z $root ]] && root=$(git worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')
  [[ -z $root ]] && root=${FCP_ROOT:-$(_project_root)}
  root=${root%/}
  local -a skip=(--exclude .git --exclude node_modules --exclude .venv --exclude __pycache__ --exclude ".*cache" --exclude worktrees --exclude dist --exclude build)
  local -a files
  files=("${(@f)$(fd --type f --hidden --no-ignore $skip --base-directory "$root" |
    fzf -m --prompt "copy from $root/ > " --preview "bat --color=always --style=numbers -- ${(q)root}/{}")}")
  [[ -z ${files[1]} ]] && return 1
  local dest
  dest=$({ echo .; fd --type d --hidden $skip; } |
    fzf +m --prompt "copy to > " --preview "ls -A {}") || return 1
  cp -iv -- "${files[@]/#/$root/}" "$dest/"
}
