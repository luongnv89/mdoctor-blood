#!/bin/sh
# Installs the latest released mdoctor-blood program after checking its SHA-256 checksum.
#
#   curl -fsSL https://raw.githubusercontent.com/luongnv89/mdoctor-blood/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/luongnv89/mdoctor-blood/main/install.sh | sh -s -- --name mdoctor-blood

set -eu
# In other language settings, a range such as a-z in the patterns below can hold accented letters.
LC_ALL=C

REPO=https://github.com/luongnv89/mdoctor-blood
# Text that only this program contains. uninstall.sh looks for the same.
MARK=/.mdoctor-blood/history.jsonl

usage() {
    cat <<'END'
Installs the latest released mdoctor-blood program.

Usage: install.sh [--dir FOLDER] [--name NAME]

  --dir FOLDER   Where to install, as a full path (default: ~/.local/bin)
  --name NAME    Name of the program (default: mdoctor)
  -h, --help     Show this help

MDOCTOR_BIN_DIR and MDOCTOR_BINARY_NAME set the same. An option wins over a variable.
END
}

die() {
    printf 'install.sh: %s\n' "$1" >&2
    exit 1
}

usage_error() {
    printf "install.sh: %s. Run it with --help to see the options.\n" "$1" >&2
    exit 2
}

# The name this machine has in the release files.
platform() {
    case "$(uname -s) $(uname -m)" in
        "Darwin arm64") echo macos-arm64 ;;
        "Linux x86_64") echo linux-x86_64 ;;
        "Linux aarch64" | "Linux arm64") echo linux-arm64 ;;
        *) return 1 ;;
    esac
}

download() {
    curl -fsSL --proto '=https' --retry 2 --connect-timeout 20 -o "$2" "$1" || die "could not download $1"
}

sha256() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum <"$1" | cut -d ' ' -f 1
    else
        shasum -a 256 <"$1" | cut -d ' ' -f 1
    fi
}

is_mdoctor_blood() {
    [ -f "$1" ] && [ ! -L "$1" ] && LC_ALL=C grep -qaF "$MARK" "$1"
}

cleanup() {
    [ -z "$tmp" ] || rm -rf "$tmp"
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

    target_platform=$(platform) || die "there is no released program for $(uname -s) $(uname -m), only for macOS on Apple Silicon and Linux on x86_64 and arm64. Build it from source: $REPO#build-from-source"
    asset=mdoctor-$target_platform
    command -v curl >/dev/null 2>&1 || die "curl is needed. Install it and try again"
    command -v sha256sum >/dev/null 2>&1 || command -v shasum >/dev/null 2>&1 || die "sha256sum or shasum is needed to check the download. Install one of them and try again"
    if [ -e "$target" ] || [ -L "$target" ]; then
        is_mdoctor_blood "$target" || die "$target is not mdoctor-blood, so it is left as it is. Choose another name with --name or another folder with --dir"
    fi

    # The tag is read once, so that both files come from the same release.
    latest=$(curl -fsSLI --proto '=https' --retry 2 --connect-timeout 20 -o /dev/null -w '%{url_effective}' "$REPO/releases/latest") || die "could not reach $REPO"
    tag=${latest##*/tag/}
    case $tag in
        v[0-9]*) ;;
        *) die "there is no release yet. Build it from source: $REPO#build-from-source" ;;
    esac

    tmp=
    trap cleanup EXIT
    trap 'exit 129' HUP
    trap 'exit 130' INT
    trap 'exit 143' TERM
    # Inside the install folder, so that the last step is a rename and never half a program.
    { mkdir -p "$dir" && tmp=$(mktemp -d "${dir%/}/.mdoctor-install.XXXXXX"); } || die "can't write to $dir. Choose another folder with --dir"

    [ ! -t 2 ] || printf 'Downloading mdoctor %s for %s\n' "$tag" "$target_platform" >&2
    download "$REPO/releases/download/$tag/SHA256SUMS" "$tmp/SHA256SUMS"
    download "$REPO/releases/download/$tag/$asset" "$tmp/mdoctor"

    want=$(awk -v file="$asset" '$2 == file || $2 == "*" file { print $1 }' "$tmp/SHA256SUMS")
    case $want in
        '' | *[!0-9a-f]*) die "the release has no usable checksum for $asset. Nothing was installed" ;;
    esac
    got=$(sha256 "$tmp/mdoctor")
    [ "$got" = "$want" ] || die "the checksum of $asset is wrong, so the download is damaged or was changed. Nothing was installed"

    chmod 755 "$tmp/mdoctor"
    version=$("$tmp/mdoctor" version </dev/null) || die "the released program does not run on this machine. It needs macOS 15 or newer, or Linux with glibc 2.34 or newer. Nothing was installed"
    mv -f "$tmp/mdoctor" "$target"
    printf 'Installed %s as %s\n' "$version" "$target"

    # A folder in PATH may end in a slash.
    found=$(command -v "$name" | tr -s /)
    installed=$(printf '%s' "$target" | tr -s /)
    if [ -z "$found" ]; then
        printf 'Add %s to your PATH to run it as %s.\n' "$dir" "$name"
    elif [ "$found" != "$installed" ]; then
        folder=${installed%/*}
        case ":$(printf '%s' "$PATH" | tr -s /):" in
            *":$folder:"* | *":$folder/:"*) printf 'Note: %s still runs %s, which comes first in your PATH.\n' "$name" "$found" ;;
            *) printf 'Note: %s is not in your PATH, so %s still runs %s.\n' "$dir" "$name" "$found" ;;
        esac
    fi
}

main "$@"
