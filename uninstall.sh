#!/bin/sh
# Removes the mdoctor-blood program that install.sh installed, and nothing else.
#
#   curl -fsSL https://raw.githubusercontent.com/luongnv89/mdoctor-blood/main/uninstall.sh | sh

set -eu
# In other language settings, a range such as a-z in the patterns below can hold accented letters.
LC_ALL=C

# Text that only this program contains. install.sh looks for the same.
MARK=/.mdoctor-blood/history.jsonl

usage() {
    cat <<'END'
Removes the mdoctor-blood program, and nothing else.

Usage: uninstall.sh [--dir FOLDER] [--name NAME]

  --dir FOLDER   Where it is installed, as a full path (default: ~/.local/bin)
  --name NAME    Name of the program (default: mdoctor)
  -h, --help     Show this help

MDOCTOR_BIN_DIR and MDOCTOR_BINARY_NAME set the same. An option wins over a variable.
END
}

die() {
    printf 'uninstall.sh: %s\n' "$1" >&2
    exit 1
}

usage_error() {
    printf "uninstall.sh: %s. Run it with --help to see the options.\n" "$1" >&2
    exit 2
}

is_mdoctor_blood() {
    [ -f "$1" ] && [ ! -L "$1" ] && LC_ALL=C grep -qaF "$MARK" "$1"
}

main() {
    dir=${MDOCTOR_BIN_DIR:-${HOME:+$HOME/.local/bin}}
    name=${MDOCTOR_BINARY_NAME:-mdoctor}
    while [ $# -gt 0 ]; do
        case $1 in
            --dir | --name)
                [ $# -gt 1 ] || usage_error "$1 needs a value"
                if [ "$1" = --dir ]; then dir=$2; else name=$2; fi
                shift 2
                ;;
            -h | --help)
                usage
                exit 0
                ;;
            *) usage_error "unknown option: $1" ;;
        esac
    done
    case $dir in
        /*) ;;
        *) usage_error "the folder must be a full path that starts with /, not '$dir'" ;;
    esac
    case $name in
        '' | . | .. | -* | *[!A-Za-z0-9_.-]*) usage_error "the name may only have letters, digits, '_', '.' and '-', and can't start with '-': '$name'" ;;
    esac
    target=${dir%/}/$name

    [ -e "$target" ] || [ -L "$target" ] || die "there is no $target. If you installed it elsewhere, use --dir and --name"
    is_mdoctor_blood "$target" || die "$target is not mdoctor-blood, so it is left as it is"
    rm -f "$target"
    printf 'Removed %s\n' "$target"
    printf 'Your score history, reports and cleanup log (~/.mdoctor-blood) and whitelist (~/.config/mdoctor, shared with the original mdoctor) are kept.\n'
}

main "$@"
