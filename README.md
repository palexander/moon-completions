# moon-completions

Fast, cached zsh completions for `moon run` project:task targets.

- Sub-150ms Tab completions: completion reads a prebuilt cache, no external calls
- Supports:
  - `project:task` targets
  - bare project IDs
  - global `:task` (colon-prefixed) targets
- Optional mtime-based auto-refresh without git

## Install

```sh
# Clone
git clone ~/Developer/moon-completions ~/Developer/moon-completions

# Ensure scripts on PATH (optional)
chmod +x ~/Developer/moon-completions/scripts/moon_targets_cache.sh

# Generate initial cache
~/Developer/moon-completions/scripts/moon_targets_cache.sh

# Source init from your ~/.zshrc after compinit and after moon completion is generated
# (moon completion usually written to ~/.zshfunctions/_moon)
source ~/Developer/moon-completions/init/moon_targets_init.zsh

# Optional: add fast mtime watcher (set MOON_COMPLETIONS_ROOT to your repo root)
export MOON_COMPLETIONS_ROOT="$HOME/caremaze/monorepo"
source ~/Developer/moon-completions/extras/precmd_refresh.zsh
```

Ensure your zsh writes the moon completion (usual snippet):
```zsh
if command -v moon >/dev/null 2>&1; then
  moon completions --shell zsh > ~/.zshfunctions/_moon 2>/dev/null || true
fi
```

## How it works

- `scripts/moon_targets_cache.sh` builds `~/.cache/moon_targets.txt` with:
  - `project:task` lines from `moon query tasks --json`
  - bare project IDs from `moon query projects --json`
  - unique `:task` targets across projects
- `functions/_moon_targets_cached` uses `compadd` to complete from the cache
- `init/moon_targets_init.zsh` patches the moon completion to use the cached completer and refreshes the cache in the background if missing/stale (>60s)
- `extras/precmd_refresh.zsh` (optional) checks watched files by mtime with zsh-only globbing and refreshes in the background when newer than the cache

## Commands

- Rebuild cache manually:
```sh
~/Developer/moon-completions/scripts/moon_targets_cache.sh
```
- Refresh via function (zsh):
```zsh
_moon_targets_refresh
```

## Performance

- Cache generation: ~1s for medium monorepos (depends on moon + jq speed)
- Tab completion: ~instant, reads a file only

## Environment

- `MOON_COMPLETIONS_HOME`: override repo directory (default `~/Developer/moon-completions`)
- `MOON_COMPLETIONS_ROOT`: repo root for precmd watcher (default `~/caremaze/monorepo`)
- `XDG_CACHE_HOME`: cache directory (default `~/.cache`)

## Uninstall

- Remove `source .../init/moon_targets_init.zsh` and optional precmd lines from `~/.zshrc`
- Delete cache: `rm ~/.cache/moon_targets.txt`
- Delete repo directory
