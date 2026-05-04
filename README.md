# moon-completions

Cached zsh completions for [moon](https://moonrepo.dev/) `run` targets. Keeps a local cache of `project:task` targets so tab completion doesn't have to shell out to `moon query` every time.

## Version support

The `main` branch targets moon v2. For moon v1, use the final v1 release tag `v1.0.0` or the `moon-v1` maintenance branch.

## Performance

- Tab completion: <50ms (reads from cache file)
- Cache rebuild: ~800ms (single `moon query tasks` call)
- Shell startup impact: <5ms

## What it does

- Caches `project:task`, bare project, and `:task` targets in a text file
- Detects your workspace root by walking up the directory tree looking for `.moon/`
- Regenerates the cache when moon project or `.moon/` config files are newer than the cache
- Keeps separate cache files per workspace (hashed by root path)
- Falls back to default completion if anything goes wrong

## Prerequisites

- [moon](https://moonrepo.dev/)
- [jq](https://jqlang.github.io/jq/)
- zsh

## Installation

### Manual

1. Clone the repository:
```bash
git clone https://github.com/palexander/moon-completions ~/.config/moon-completions
```

2. Add to your `.zshrc`:
```bash
# Generate moon's native completion first
if command -v moon >/dev/null; then
  mkdir -p ~/.zshfunctions
  moon completions --shell zsh > ~/.zshfunctions/_moon
  fpath=(~/.zshfunctions $fpath)
fi

# Load moon-completions plugin
source ~/.config/moon-completions/moon-completions.plugin.zsh
```

### Oh My Zsh

1. Clone into the custom plugins directory:
```bash
git clone https://github.com/palexander/moon-completions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/moon-completions
```

2. Add to your plugins list in `.zshrc`:
```bash
plugins=(... moon-completions)
```

## Configuration

These environment variables can be set in `.zshrc` before loading the plugin:

```bash
# Override the plugin directory (auto-detected by default)
export MOON_COMPLETIONS_HOME=~/.config/moon-completions

# Override the path to moon's native completion file
export MOON_NATIVE_COMPLETION=~/.zshfunctions/_moon

# Override the cache directory (default: $XDG_CACHE_HOME or ~/.cache)
export XDG_CACHE_HOME=~/.cache
```

## Usage

After installation, `moon run <TAB>` will complete against cached targets:

- `moon run <TAB>` -- all targets
- `moon run project:<TAB>` -- tasks for a specific project
- `moon run :<TAB>` -- task names across all projects

To force a cache refresh:

```bash
_moon_targets_refresh
```

## How it works

```
moon-completions/
├── moon-completions.plugin.zsh   # Plugin entry point
├── init/
│   └── moon_targets_init.zsh    # Patches moon's completion to use our cache
└── functions/
    └── _moon_targets_cached     # Completion function, cache generation, change detection
```

On first tab completion (or when config files have changed), the plugin runs `moon query tasks`, extracts all targets with `jq`, and writes them to `~/.cache/moon_targets_<hash>.txt`. Subsequent completions read from that file.

For compatibility with moon v1 workspaces, cache generation falls back to `moon query tasks --json` if the v2 query form fails.

Config freshness checks include project files named `moon.yml`, `moon.yaml`, `moon.json`, `moon.jsonc`, `moon.toml`, `moon.hcl`, or `moon.pkl`, plus matching config files under `.moon/`.

## Testing

Run the lightweight smoke tests:

```bash
zsh tests/smoke.sh
```

The smoke test verifies v2 completion patching, v2 cache generation, v1 query fallback, and `.moon/tasks/` config invalidation.

Each workspace gets its own cache file based on a SHA-256 hash of the workspace root path.

## Troubleshooting

**No completions showing up:**

1. Make sure you're inside a moon workspace (`ls .moon/`)
2. Check that `moon` and `jq` are both on your PATH (`command -v moon jq`)
3. Try a manual refresh: `_moon_targets_refresh`

**Completions feel slow:**

1. Check that a cache file exists: `ls -la ~/.cache/moon_targets_*.txt`

**Debugging:**

```bash
set -x
_moon_targets_cached
set +x
```

## License

MIT. See [LICENSE](LICENSE).
