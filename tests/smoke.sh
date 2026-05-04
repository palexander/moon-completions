#!/usr/bin/env zsh
set -euo pipefail

repo_root=${0:a:h:h}
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

native_completion="$tmp_dir/_moon"
workspace="$tmp_dir/workspace"
cache_dir="$tmp_dir/cache"

mkdir -p "$workspace/.moon/tasks" "$workspace/app" "$cache_dir"

cat > "$native_completion" <<'V2_COMPLETION'
#compdef moon
_moon() {
    case $line[1] in
        (run)
_arguments "${_arguments_options[@]}" : \
'*::targets -- List of explicit task targets to run:_default' \
&& ret=0
;;
    esac
}
V2_COMPLETION

export MOON_COMPLETIONS_HOME="$repo_root"
export MOON_NATIVE_COMPLETION="$native_completion"
source "$repo_root/init/moon_targets_init.zsh"

if ! grep -q "_moon_targets_cached" "$native_completion"; then
  print -u2 "failed to patch v2 run target completion"
  exit 1
fi

cat > "$workspace/.moon/workspace.yml" <<'WORKSPACE'
projects:
  - app
WORKSPACE

cat > "$workspace/.moon/tasks/all.yml" <<'TASKS'
tasks:
  lint:
    command: eslint
TASKS

cat > "$workspace/app/moon.yml" <<'PROJECT'
tasks:
  build:
    command: echo
PROJECT

cat > "$tmp_dir/moon" <<'MOON'
#!/usr/bin/env zsh
if [[ "$*" == "query tasks" ]]; then
  print '{"tasks":{"app":{"build":{},"lint":{}}},"options":{}}'
elif [[ "$*" == "query tasks --json" ]]; then
  print '{"tasks":{"legacy":{"test":{}}},"options":{}}'
else
  exit 1
fi
MOON
chmod +x "$tmp_dir/moon"

PATH="$tmp_dir:$PATH"
XDG_CACHE_HOME="$cache_dir"

_moon_refresh_cache_sync "$workspace" "$cache_dir/moon_targets_test.txt"

if ! grep -q '^app:build$' "$cache_dir/moon_targets_test.txt"; then
  print -u2 "failed to cache v2 project:task target"
  exit 1
fi

if ! grep -q '^:lint$' "$cache_dir/moon_targets_test.txt"; then
  print -u2 "failed to cache bare task target"
  exit 1
fi

touch "$workspace/.moon/tasks/all.yml"
if ! _moon_config_files_changed "$workspace" "$cache_dir/moon_targets_test.txt"; then
  print -u2 "failed to detect .moon/tasks config change"
  exit 1
fi

cat > "$tmp_dir/moon" <<'MOON'
#!/usr/bin/env zsh
if [[ "$*" == "query tasks" ]]; then
  exit 1
elif [[ "$*" == "query tasks --json" ]]; then
  print '{"tasks":{"legacy":{"test":{}}},"options":{}}'
else
  exit 1
fi
MOON
chmod +x "$tmp_dir/moon"

_moon_refresh_cache_sync "$workspace" "$cache_dir/moon_targets_fallback.txt"

if ! grep -q '^legacy:test$' "$cache_dir/moon_targets_fallback.txt"; then
  print -u2 "failed to cache fallback v1 project:task target"
  exit 1
fi

print "smoke tests passed"
