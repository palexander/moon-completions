# Compute per-workspace cache path based on root hash
moon_completions_cache_path() {
  local root=$1
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
  local key
  key=$(printf %s "$root" | shasum -a 256 2>/dev/null | awk '{print $1}' | cut -c1-12)
  print -r -- "$cache_dir/moon_targets_${key}.txt"
}
