# Detect moon workspace root by walking up the tree.
# Priority:
# 1) Directory containing .moon/workspace.yml
# 2) Directory containing a .moon/ directory (fallback for repos lacking workspace.yml)
moon_completions_detect_root() {
  local start=${1:-$PWD}
  local dir=$start
  while [[ $dir != / ]]; do
    if [[ -f $dir/.moon/workspace.yml ]]; then
      print -r -- "$dir"
      return 0
    fi
    if [[ -d $dir/.moon ]]; then
      print -r -- "$dir"
      return 0
    fi
    dir=${dir:h}
  done
  return 1
}
