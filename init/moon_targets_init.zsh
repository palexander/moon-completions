# Init: integrate cached targets into moon completion and refresh cache

# Ensure autoload path includes our functions
fpath=(${MOON_COMPLETIONS_HOME:-$HOME/Developer/moon-completions}/functions $fpath)

# Refresh cache asynchronously if missing or stale (older than 60s)
(
  fpath=(${MOON_COMPLETIONS_HOME:-$HOME/Developer/moon-completions}/lib $fpath)
  autoload -Uz moon_completions_detect_root moon_completions_cache_path 2>/dev/null || true
  local root=$(moon_completions_detect_root "$PWD" 2>/dev/null || echo "$PWD")
  gen_dir=${MOON_COMPLETIONS_HOME:-$HOME/Developer/moon-completions}
  gen="$gen_dir/scripts/moon_targets_cache.sh"
  cache="${MOON_COMPLETIONS_CACHE:-$(moon_completions_cache_path "$root" 2>/dev/null || echo "${XDG_CACHE_HOME:-$HOME/.cache}/moon_targets.txt") }"
  if [[ -x "$gen" ]]; then
    now=$(date +%s)
    last=0
    [[ -e "$cache" ]] && last=$(stat -f %m "$cache" 2>/dev/null || echo 0)
    if [[ ! -s "$cache" || $(( now - last )) -gt 60 ]]; then
      "$gen" >/dev/null 2>&1 &
    fi
  fi
) &!

# Register our own completion for moon run command
autoload -Uz _moon_targets_cached _moon_run_completion
compdef '_moon_run_completion' moon
