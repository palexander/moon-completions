setopt extendedglob
autoload -Uz add-zsh-hook
zmodload zsh/stat

moon_targets_chpwd() {
  local base=${MOON_COMPLETIONS_HOME:-$0:a:h}
  [[ -f $base/lib/root_detect.zsh ]] && source $base/lib/root_detect.zsh
  [[ -f $base/lib/cache_path.sh  ]] && source $base/lib/cache_path.sh
  local root; root=$(moon_completions_detect_root "$PWD" 2>/dev/null) || root=""
  typeset -g MOON_COMPLETIONS_CURRENT_ROOT="$root"
  if [[ -n $root ]]; then
    typeset -g MOON_COMPLETIONS_CACHE="$(moon_completions_cache_path "$root")"
  else
    typeset -g MOON_COMPLETIONS_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/moon_targets.txt"
  fi
}
add-zsh-hook chpwd moon_targets_chpwd
moon_targets_chpwd

moon_targets_precmd() {
  local base=${MOON_COMPLETIONS_HOME:-$0:a:h}
  local root="$MOON_COMPLETIONS_CURRENT_ROOT"
  local cache="$MOON_COMPLETIONS_CACHE"
  local gen="$base/scripts/moon_targets_cache.sh"
  [[ -x $gen ]] || return

  if [[ ! -s $cache ]]; then
    "$gen" "${root:-$PWD}" >/dev/null 2>&1
    return
  fi

  if find "${root:-$PWD}" \
    \( -path '*/.git' -o -path '*/node_modules' -o -path '*/dist' -o -path '*/build' -o -path '*/.venv' -o -path '*/.direnv' \) -prune -o \
    \( -name 'moon.yml' -o -path '*/.moon/*.yml' \) -type f -newer "$cache" -print -quit >/dev/null 2>&1; then
    "$gen" "${root:-$PWD}" >/dev/null 2>&1 &!
  fi
}
add-zsh-hook precmd moon_targets_precmd
