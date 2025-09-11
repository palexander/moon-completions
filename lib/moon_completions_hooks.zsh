# Moon completions hooks for workspace detection and cache management
# Optimized version that consolidates all hook functionality

setopt extendedglob
autoload -Uz add-zsh-hook
zmodload zsh/stat 2>/dev/null

# Workspace tracking variables
typeset -g MOON_COMPLETIONS_CURRENT_ROOT=""
typeset -g MOON_COMPLETIONS_CURRENT_CACHE=""

# Load core functions lazily
_moon_completions_load_core() {
  if ! (( $+functions[moon_completions_detect_root] )); then
    local base=${MOON_COMPLETIONS_HOME:-${${(%):-%x}:A:h:h}}
    [[ -f $base/lib/moon_completions_core.zsh ]] && source $base/lib/moon_completions_core.zsh
    return $?
  fi
  return 0
}

# Directory change hook - lightweight workspace detection only
moon_completions_chpwd() {
  # Only do quick workspace detection, defer everything else
  _moon_completions_load_core || return 0
  
  local root
  root=$(moon_completions_detect_root "$PWD" 2>/dev/null)
  
  # Update globals immediately (lightweight)
  if [[ $root != $MOON_COMPLETIONS_CURRENT_ROOT ]]; then
    typeset -g MOON_COMPLETIONS_CURRENT_ROOT="$root"
    if [[ -n $root ]]; then
      typeset -g MOON_COMPLETIONS_CURRENT_CACHE="$(moon_completions_cache_path "$root")"
    else
      typeset -g MOON_COMPLETIONS_CURRENT_CACHE=""
    fi
    
    # Set flag for precmd to handle cache generation
    typeset -g MOON_COMPLETIONS_NEEDS_INIT="1"
  fi
}

# Pre-command hook - handle deferred init and cache refresh
moon_completions_precmd() {
  # Handle deferred initialization from chpwd
  if [[ -n $MOON_COMPLETIONS_NEEDS_INIT ]]; then
    unset MOON_COMPLETIONS_NEEDS_INIT
    if [[ -n $MOON_COMPLETIONS_CURRENT_ROOT && -n $MOON_COMPLETIONS_CURRENT_CACHE ]]; then
      # Background cache generation if missing (truly async)
      if [[ ! -s $MOON_COMPLETIONS_CURRENT_CACHE ]]; then
        {
          _moon_completions_load_core 2>/dev/null || return 0
          moon_completions_refresh_cache_bg "$MOON_COMPLETIONS_CURRENT_ROOT" "$MOON_COMPLETIONS_CURRENT_CACHE"
        } &!
      fi
    fi
  fi
  
  # Skip regular refresh checks if not in a moon workspace
  [[ -n $MOON_COMPLETIONS_CURRENT_ROOT ]] || return 0
  [[ -n $MOON_COMPLETIONS_CURRENT_CACHE ]] || return 0
  
  # Background refresh check (lightweight)
  {
    _moon_completions_load_core 2>/dev/null || return 0
    if moon_completions_cache_needs_refresh "$MOON_COMPLETIONS_CURRENT_ROOT" "$MOON_COMPLETIONS_CURRENT_CACHE" 2>/dev/null; then
      moon_completions_refresh_cache_bg "$MOON_COMPLETIONS_CURRENT_ROOT" "$MOON_COMPLETIONS_CURRENT_CACHE"
    fi
  } &!
}

# Install hooks
add-zsh-hook chpwd moon_completions_chpwd
add-zsh-hook precmd moon_completions_precmd

# Note: Workspace detection happens on first completion or directory change
# This keeps plugin loading instant while ensuring completions work