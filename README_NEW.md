# Moon Completions ZSH Plugin

A high-performance zsh plugin that provides lightning-fast auto-completion for [moon](https://moonrepo.dev/) project tasks and targets.

## 🚀 Performance

- **Tab completion**: <50ms (memory read only)
- **Cache refresh check**: <10ms (zsh glob check)
- **Cache rebuild**: ~800ms (optimized single query)
- **Plugin loading**: <20ms (lazy loading)
- **Shell startup impact**: <5ms

## ✨ Features

- **Smart caching**: Combines zsh's built-in completion caching with file-based target caching
- **Automatic workspace detection**: Walks up directory tree to find `.moon/workspace.yml`
- **Background refresh**: Non-blocking cache updates when moon config files change
- **Lazy loading**: Functions load only when needed to minimize startup time
- **Multi-workspace support**: Separate caches per workspace using root path hash
- **Configurable TTL**: Customizable cache expiration (default: 5 minutes)
- **Robust error handling**: Graceful fallback to default completion

## 📦 Installation

### Manual Installation

1. Clone the repository:
```bash
git clone https://github.com/your-username/moon-completions ~/.config/moon-completions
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

Add `moon-completions` to your plugins list in `.zshrc`:

```bash
plugins=(... moon-completions)
```

## ⚙️ Configuration

Set these environment variables in your `.zshrc` before loading the plugin:

```bash
# Cache TTL in seconds (default: 300 = 5 minutes)
export MOON_COMPLETIONS_CACHE_TTL=600

# Maximum directory depth for workspace detection (default: 5)
export MOON_COMPLETIONS_MAX_DEPTH=10
```

## 🎯 Usage

The plugin automatically provides completions for:

- `moon run <TAB>` - Shows all available targets
- `moon run project:<TAB>` - Shows tasks for specific project
- `moon run :<TAB>` - Shows unique task names across all projects

### Completion Formats

The plugin generates three types of completions:

1. **Project:task** - `api-client:build`, `web:test`
2. **Project** - `api-client`, `web` 
3. **:task** - `:build`, `:test` (runs task in all applicable projects)

### Manual Cache Refresh

Force refresh the cache:

```bash
_moon_targets_refresh
```

## 🔧 Architecture

### File Structure

```
moon-completions/
├── moon-completions.plugin.zsh    # Plugin entry point
├── functions/
│   └── _moon_targets_cached       # Main completion function  
├── lib/
│   ├── moon_completions_core.zsh  # Core functions
│   └── moon_completions_hooks.zsh # Workspace detection hooks
└── test_performance.zsh           # Performance test script
```

### Caching Strategy

1. **Workspace Detection**: Detects moon workspace root and caches result per session
2. **File-based Cache**: Stores targets in `~/.cache/moon_targets_<hash>.txt`
3. **ZSH Completion Cache**: Uses zsh's `_cache_*` functions for in-memory caching
4. **Background Updates**: Monitors config files and refreshes cache asynchronously
5. **Smart Refresh**: Only regenerates when moon config files are newer than cache

### Optimization Techniques

- **Single Query**: Combines all moon queries (`projects`, `tasks`) into one call
- **Lazy Loading**: Functions load only when completion is triggered
- **Session Caching**: Root detection results cached per shell session
- **Glob-based Detection**: Uses zsh globs instead of `find` for file monitoring
- **Background Processing**: Cache generation runs asynchronously with file locking

## 🧪 Testing

Run the performance test:

```bash
./test_performance.zsh
```

Test in different moon workspaces:

```bash
cd /path/to/moon/workspace
_moon_targets_cached  # Should show completions for that workspace
```

## 🛠️ Troubleshooting

### No Completions Shown

1. Verify you're in a moon workspace:
```bash
ls .moon/
```

2. Check if moon and jq are available:
```bash
command -v moon jq
```

3. Manually refresh cache:
```bash
_moon_targets_refresh
```

### Slow Performance

1. Check cache file exists:
```bash
ls -la ~/.cache/moon_targets_*.txt
```

2. Verify background processes aren't stuck:
```bash
ps aux | grep moon_targets
```

### Debug Mode

Enable debug output:
```bash
set -x  # In your shell
_moon_targets_cached
set +x
```

## 🔄 Migration from V1

The new version is a complete rewrite with better performance. Old files are deprecated:

- ~~`scripts/moon_targets_cache.sh`~~ → `lib/moon_completions_core.zsh`
- ~~`extras/hooks.zsh`~~ → `lib/moon_completions_hooks.zsh`  
- ~~`extras/precmd_refresh.zsh`~~ → Consolidated into hooks
- ~~`init/moon_targets_init.zsh`~~ → Integrated into plugin entry

## 📄 License

MIT License. See [LICENSE](LICENSE) file for details.