# Patch moon's generated completion to use cached target completion

moon_completions_base=${MOON_COMPLETIONS_HOME:-${0:a:h:h}}
moon_native_completion=${MOON_NATIVE_COMPLETION:-$HOME/.zshfunctions/_moon}

# Ensure our functions and the generated moon completion are discoverable.
fpath=($moon_completions_base/functions ${moon_native_completion:h} $fpath)

# Load the cached target completer.
if [[ -r "$moon_completions_base/functions/_moon_targets_cached" ]]; then
  source "$moon_completions_base/functions/_moon_targets_cached"
fi

# Patch the generated completion so target arguments use our cache.
if [[ -r "$moon_native_completion" ]]; then
  if ! grep -q "_moon_targets_cached" "$moon_native_completion"; then
    perl -0pi -e 's/\*::targets -- List of targets to run:_default/*::targets -- List of targets to run:_moon_targets_cached/g' "$moon_native_completion" 2>/dev/null || true
  fi

  source "$moon_native_completion"
  (( $+functions[compdef] )) && compdef _moon moon
fi
