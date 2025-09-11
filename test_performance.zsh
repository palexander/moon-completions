#!/usr/bin/env zsh

# Performance test script for moon completions

set -e

# Configuration
TEST_DIR="/Users/palexander/caremaze/monorepo"
PLUGIN_DIR="/Users/palexander/Developer/moon-completions"

echo "🚀 Moon Completions Performance Test"
echo "===================================="

cd "$TEST_DIR"

# Test 1: Plugin loading time
echo -n "Plugin loading time: "
time_output=$(time (source "$PLUGIN_DIR/moon-completions.plugin.zsh") 2>&1)
echo "$time_output" | tail -1

# Test 2: Root detection performance
echo -n "Root detection (with caching): "
source "$PLUGIN_DIR/lib/moon_completions_core.zsh"
time_output=$(time moon_completions_detect_root "$PWD" >/dev/null 2>&1)
echo "$time_output" | tail -1

# Test 3: Cache generation performance
echo -n "Cache generation: "
time_output=$(time (moon_completions_generate_cache "$PWD" "/tmp/perf_test_cache.txt" && wait) 2>&1)
echo "$time_output" | tail -1
cache_size=$(wc -l < "/tmp/perf_test_cache.txt")
echo "Generated $cache_size completion targets"

# Test 4: Completion function performance (simulated)
echo -n "Cache read simulation: "
time_output=$(time (targets=($(< "/tmp/perf_test_cache.txt")); echo "Read ${#targets} targets") 2>&1)
echo "$time_output" | tail -1

# Test 5: Cache refresh check performance
echo -n "Cache refresh check: "
touch "/tmp/perf_test_cache.txt"  # Make cache current
time_output=$(time moon_completions_cache_needs_refresh "$PWD" "/tmp/perf_test_cache.txt" 2>&1)
if [[ $? -eq 0 ]]; then
  echo "$time_output (needs refresh)" | tail -1
else
  echo "$time_output (current)" | tail -1
fi

# Cleanup
rm -f "/tmp/perf_test_cache.txt"

echo ""
echo "✅ Performance test completed!"
echo ""
echo "Expected performance targets:"
echo "- Plugin loading: <5ms"
echo "- Root detection: <1ms (cached)"
echo "- Cache generation: <1s"
echo "- Cache read: <50ms"
echo "- Refresh check: <10ms"