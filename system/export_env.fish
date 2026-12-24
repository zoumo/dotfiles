#!/usr/bin/env fish

set -g __dotfiles_export_names \
    DOTFILES \
    EDITOR \
    LC_CTYPE \
    LC_ALL \
    OPT_PATH \
    CC \
    CXX \
    GO111MODULE \
    GOPRIVATE \
    RUSTUP_UPDATE_ROOT \
    RUSTUP_DIST_SERVER \
    UV_PYTHON_INSTALL_MIRROR \
    PYTHONDONTWRITEBYTECODE \
    PNPM_HOME \
    KUSION_HOME \
    KUSION_PATH \
    HOMEBREW_PREFIX \
    HOMEBREW_CELLAR \
    HOMEBREW_REPOSITORY \
    HOMEBREW_API_DOMAIN \
    HOMEBREW_BOTTLE_DOMAIN \
    HOMEBREW_PIP_INDEX_URL \
    ZEROBREW_PREFIX \
    no_proxy \
    NO_PROXY \
    http_proxy \
    https_proxy \
    HTTP_PROXY \
    HTTPS_PROXY \
    ALL_PROXY \
    SSL_CERT_FILE

function __dotfiles_write_env
    set -l directories
    for directory in $PATH
        string match -qr '^/(private/)?(tmp|var/(folders|tmp))(/|$)' -- "$directory"; and continue
        string match -q '/*' -- "$directory"; or continue
        test -d "$directory"; or continue
        contains -- "$directory" $directories; or set -a directories "$directory"
    end
    contains -- /usr/bin $directories; or return 1
    contains -- /bin $directories; or return 1

    for name in $__dotfiles_export_names PATH
        set -qx $name; or continue
        set -l value "$$name"
        if test "$name" = PATH
            set value (string join : -- $directories | string collect)
        else if string match -qi '*proxy' -- "$name"; and string match -q '*@*' -- "$value"
            continue
        end
        set -l quoted (string replace -a -- "'" "'\\''" "$value" | string collect)
        printf "export %s='%s'\n" "$name" "$quoted"; or return 1
    end
end

function __dotfiles_export_env
    set -l cache_dir "$HOME/.cache/dotfiles"
    set -l env_file "$cache_dir/env.sh"

    /bin/mkdir -p "$cache_dir"; or return 1
    set -l temp_file (/usr/bin/mktemp "$cache_dir/env.sh.XXXXXX")

    if test $status -ne 0
        return 1
    end

    if not __dotfiles_write_env > $temp_file
        /bin/rm -f $temp_file
        return 1
    end
    if test -r $env_file; and /usr/bin/cmp -s $temp_file $env_file
        /bin/rm -f $temp_file
        return 0
    end

    /bin/mv -f $temp_file $env_file
end

function __dotfiles_sync_env_once --on-event fish_prompt
    functions --erase __dotfiles_sync_env_once
    __dotfiles_export_env
end

function dotfiles-sync-env
    __dotfiles_export_env
end
