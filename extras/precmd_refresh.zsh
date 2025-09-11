# Optional: fast mtime-based refresh (no git, no find)
setopt extendedglob
autoload -Uz add-zsh-hook
zmodload zsh/stat

moon_targets_precmd() {
  local base=${MOON_COMPLETIONS_HOME:-$HOME/Developer/moon-completions}
  # Source lib helpers (zsh + sh)
  [[ -f $base/lib/root_detect.zsh ]] && source $base/lib/root_detect.zsh
  [[ -f $base/lib/cache_path.sh  ]] && source $base/lib/cache_path.sh

  local detected_root
  if typeset -f moon_completions_detect_root >/dev/null; then
    detected_root=$(moon_completions_detect_root "${MOON_COMPLETIONS_ROOT:-$PWD}" 2>/dev/null)
  fi
  local root=${detected_root:-${MOON_COMPLETIONS_ROOT:-$PWD}}

  local cache
  if typeset -f moon_completions_cache_path >/dev/null; then
    cache="${MOON_COMPLETIONS_CACHE:-$(moon_completions_cache_path "$root" 2>/dev/null)}"
  else
    cache="${XDG_CACHE_HOME:-$HOME/.cache}/moon_targets.txt"
  fi

  local gen_dir=$base
  local gen="$gen_dir/scripts/moon_targets_cache.sh"
  [[ -x $gen ]] || return

  # If cache missing or empty, rebuild synchronously (deterministic first-run)
  if [[ ! -s $cache ]]; then
    "$gen" "$root" >/dev/null 2>&1
    return
  fi

  # Short-circuit with find -newer and prune heavy dirs (fast)
  if find "$root" \
    \( -path '*/.git' -o -path '*/node_modules' -o -path '*/dist' -o -path '*/build' -o -path '*/.venv' -o -path '*/.direnv' \) -prune -o \
    \( -name 'moon.yml' -o -path '*/.moon/*.yml' \) -type f -newer "$cache" -print -quit >/dev/null 2>&1; then
    "$gen" "$root" >/dev/null 2>&1 &!
  fi
}
add-zsh-hook precmd moon_targets_precmd
