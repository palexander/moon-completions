# Moon completions core functions
# Lazy-loaded functions for efficient moon workspace detection and caching

# Configuration
typeset -g MOON_COMPLETIONS_CACHE_TTL=${MOON_COMPLETIONS_CACHE_TTL:-300}  # 5 minutes default
typeset -g MOON_COMPLETIONS_MAX_DEPTH=${MOON_COMPLETIONS_MAX_DEPTH:-5}

# Detect moon workspace root with caching per session
moon_completions_detect_root() {
  local start=${1:-$PWD}
  
  # Use cached result if available for this directory
  local cache_key="moon_root_${start//\//_}"
  if [[ -n ${(P)cache_key} ]]; then
    print -r -- "${(P)cache_key}"
    return 0
  fi
  
  local dir=$start depth=0
  while [[ $dir != / && $depth -lt $MOON_COMPLETIONS_MAX_DEPTH ]]; do
    if [[ -f $dir/.moon/workspace.yml ]]; then
      # Cache the result
      typeset -g $cache_key="$dir"
      print -r -- "$dir"
      return 0
    fi
    if [[ -d $dir/.moon ]]; then
      # Cache the result
      typeset -g $cache_key="$dir"
      print -r -- "$dir"
      return 0
    fi
    dir=${dir:h}
    ((depth++))
  done
  return 1
}

# Generate cache path based on root hash
moon_completions_cache_path() {
  local root=$1
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
  local key
  key=$(printf %s "$root" | shasum -a 256 2>/dev/null | cut -c1-12)
  print -r -- "$cache_dir/moon_targets_${key}.txt"
}

# Fast cache generation using single moon query
moon_completions_generate_cache() {
  local root=${1:-$PWD}
  local cache_file=$2
  local tmp_file="${cache_file}.tmp.$$"
  
  # Ensure we're in a moon workspace
  [[ -d "$root/.moon" ]] || return 1
  
  # Create cache directory
  mkdir -p "${cache_file:h}" 2>/dev/null
  
  # Check dependencies
  command -v moon >/dev/null 2>&1 || return 1
  command -v jq >/dev/null 2>&1 || return 1
  
  (
    cd "$root" 2>/dev/null || return 1
    
    # Single query approach - get all data at once
    local moon_data
    moon_data=$(moon query tasks --json 2>/dev/null) || return 1
    
    {
      # Project:task format
      printf '%s' "$moon_data" | jq -r '.tasks | to_entries[] | .key as $p | (.value | keys[] | "\($p):\(.)")'
      
      # Bare project IDs
      printf '%s' "$moon_data" | jq -r '.tasks | keys[]'
      
      # Unique :task format
      printf '%s' "$moon_data" | jq -r '.tasks | [to_entries[].value | keys[]] | unique[] | ":\(.)"'
    } 2>/dev/null | sort -u > "$tmp_file"
    
    # Atomic move
    mv "$tmp_file" "$cache_file" 2>/dev/null
  ) &
}

# Check if cache needs refresh using zsh globs (faster than find)
moon_completions_cache_needs_refresh() {
  local root=$1 cache_file=$2
  
  # Cache missing or empty
  [[ ! -s $cache_file ]] && return 0
  
  # Check TTL
  local now=$(date +%s)
  local cache_mtime
  zstat -A cache_mtime +mtime "$cache_file" 2>/dev/null || return 0
  (( now - cache_mtime[1] > MOON_COMPLETIONS_CACHE_TTL )) && return 0
  
  # Check for newer moon config files using find (more portable)
  local newer_files
  newer_files=$(find "$root" \( -name '*.git' -o -name 'node_modules' -o -name 'dist' -o -name 'build' \) -prune -o \
    \( -name 'moon.yml' -o -path '*/.moon/*.yml' \) -type f -newer "$cache_file" -print -quit 2>/dev/null)
  [[ -n $newer_files ]] && return 0
  
  return 1
}

# Background cache refresh with locking
moon_completions_refresh_cache_bg() {
  local root=$1 cache_file=$2
  local lock_file="${cache_file}.lock"
  
  # Check if already refreshing (simple lock)
  [[ -f $lock_file ]] && return 0
  
  {
    # Create lock
    print $$ > "$lock_file"
    
    # Generate cache
    moon_completions_generate_cache "$root" "$cache_file"
    
    # Remove lock
    rm -f "$lock_file" 2>/dev/null
  } &!
}