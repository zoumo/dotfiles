# macOS ships Bash 3.2. The framework uses declare -g from Bash 4.2.
if (( BASH_VERSINFO[0] < 4 )) && [[ $OSTYPE == darwin* && -f $0 ]]; then
    for shell_path in /opt/zerobrew/bin/bash /opt/homebrew/bin/bash /usr/local/bin/bash; do
        if [[ -x "$shell_path" && ! "$shell_path" -ef "$BASH" ]]; then
            export PATH="${shell_path%/*}:$PATH"
            exec "$shell_path" "$0" "$@"
        fi
    done
fi
