# Patch moon's generated completion to use cached target completion

moon_completions_base=${MOON_COMPLETIONS_HOME:-${0:a:h:h}}
moon_native_completion=${MOON_NATIVE_COMPLETION:-$HOME/.zshfunctions/_moon}

# Ensure our functions and the generated moon completion are discoverable.
fpath=($moon_completions_base/functions ${moon_native_completion:h} $fpath)

# Load the cached target completer.
if [[ -r "$moon_completions_base/functions/_moon_targets_cached" ]]; then
  source "$moon_completions_base/functions/_moon_targets_cached"
fi

_moon_patch_native_completion() {
  local native_completion=$1
  local tmp_file="${native_completion}.tmp.$$"
  local in_run=0
  local patched=1

  while IFS= read -r line; do
    if [[ "$line" == *"(run)"* ]]; then
      in_run=1
    elif (( in_run )) && [[ "$line" == *";;"* ]]; then
      in_run=0
    fi

    if (( in_run )) &&
      [[ "$line" == *"::targets --"*":_default"* ]] &&
      [[ "$line" == *"target"* ]]; then
      print -r -- "'*::targets -- List of explicit task targets to run:_moon_targets_cached' \\"
      patched=0
    else
      print -r -- "$line"
    fi
  done < "$native_completion" > "$tmp_file"

  if (( patched == 0 )); then
    mv "$tmp_file" "$native_completion"
  else
    rm -f "$tmp_file"
  fi
}

# Patch the generated completion so target arguments use our cache.
if [[ -r "$moon_native_completion" ]]; then
  if ! grep -q "_moon_targets_cached" "$moon_native_completion"; then
    _moon_patch_native_completion "$moon_native_completion" 2>/dev/null || true
  fi

  source "$moon_native_completion"
  (( $+functions[compdef] )) && compdef _moon moon
fi
