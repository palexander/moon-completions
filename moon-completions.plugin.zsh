# Zsh plugin entrypoint
# Load functions and init, ensure moon completions directory is in fpath
fpath=(${MOON_COMPLETIONS_HOME:-$0:a:h}/functions ~/.zshfunctions $fpath)
source ${MOON_COMPLETIONS_HOME:-$0:a:h}/init/moon_targets_init.zsh
