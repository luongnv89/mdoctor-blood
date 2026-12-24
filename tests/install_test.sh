#!/bin/sh
# Tests install.sh and uninstall.sh with a made-up release, in a temporary home folder and without
# the network.
#
#   sh tests/install_test.sh             # with a stand-in for the program
#   sh tests/install_test.sh ./mdoctor   # also installs and removes this real program

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
real=${1:-}
work=$(mktemp -d)
# Only the system's own programs, not a mdoctor that is installed here.
clean_path=/usr/bin:/bin:/usr/sbin:/sbin
trap 'rm -rf "$work"' EXIT
failed=0
started=0

# A curl that answers from $RELEASE instead of the network, and a uname for any machine.
mkdir "$work/fake"
cat >"$work/fake/curl" <<'END'
#!/bin/sh
out=
while [ $# -gt 1 ]; do
    case $1 in
        -o) out=$2; shift 2 ;;
        --proto | --retry | --connect-timeout | -w) shift 2 ;;
        *) shift ;;
    esac
done
printf '%s\n' "$1" >>"$RELEASE/requests"
[ ! -f "$RELEASE/offline" ] || exit 6
# As if someone pressed Ctrl-C or closed the terminal during a download.
if [ -f "$RELEASE/signal" ] && [ -n "$out" ] && [ "$out" != /dev/null ]; then kill -s "$(cat "$RELEASE/signal")" "$PPID"; fi
case $1 in
    */releases/latest)
        if [ -f "$RELEASE/tag" ]; then printf '%s/tag/%s' "${1%/latest}" "$(cat "$RELEASE/tag")"; else printf '%s' "${1%/latest}"; fi
        ;;
    */releases/download/"$(cat "$RELEASE/tag")"/*) cp "$RELEASE/files/${1##*/}" "$out" 2>/dev/null || exit 22 ;;
    *) exit 22 ;;
esac
END
cat >"$work/fake/uname" <<'END'
#!/bin/sh
if [ "$1" = -s ]; then echo "$SYSTEM"; else echo "$MACHINE"; fi
END
chmod +x "$work/fake/curl" "$work/fake/uname"

sha() { if command -v sha256sum >/dev/null; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }

# A program that says it is version $1, for the file $2.
program() {
    printf '#!/bin/sh\n# /.mdoctor-blood/history.jsonl\necho "mdoctor %s (Blood)"\n' "$1" >"$2"
    chmod +x "$2"
}

sums() { (cd "$RELEASE/files" && sha mdoctor-* >SHA256SUMS); }

# Publishes version $1 for every platform.
release() {
    mkdir -p "$RELEASE/files"
    echo "v$1" >"$RELEASE/tag"
    for p in macos-arm64 linux-x86_64 linux-arm64; do program "$1" "$RELEASE/files/mdoctor-$p"; done
    sums
}

# Every path under the home folder, with the content of each file.
tree() { (cd "$HOME" && find . | sort && find . -type f | sort | while IFS= read -r f; do sha "$f"; done); }

# Starts test $1 with an empty home folder and a release 1.2.3.
start() {
    started=$((started + 1))
    test_name=$1
    rm -rf "${work:?}/home" "$work/release"
    mkdir -p "$work/home" "$work/release"
    export HOME="$work/home" RELEASE="$work/release" SYSTEM=Linux MACHINE=x86_64 PATH="$work/fake:$clean_path"
    unset MDOCTOR_BIN_DIR MDOCTOR_BINARY_NAME
    bin=$HOME/.local/bin
    release 1.2.3
}

fail() {
    failed=$((failed + 1))
    printf 'FAIL  %s: %s\n' "$test_name" "$1"
    sed 's/^/      /' "$work/out"
}

# Runs script $1 with the other arguments and keeps its output and exit status.
run() {
    script=$1
    shift
    status=0
    sh "$root/$script" "$@" >"$work/out" 2>&1 </dev/null || status=$?
}

ok() { [ "$status" = 0 ] || fail "exit status $status instead of 0"; }
refused() { [ "$status" = "$1" ] || fail "exit status $status instead of $1"; }
says() { grep -qF -- "$1" "$work/out" || fail "does not say '$1'"; }
prints() { [ "$("$1" version 2>/dev/null)" = "$2" ] || fail "$1 is not '$2'"; }
same() { [ "$(tree)" = "$1" ] || fail "the home folder changed"; }

start "installs the latest release in ~/.local/bin"
run install.sh
ok
prints "$bin/mdoctor" "mdoctor 1.2.3 (Blood)"
says "Installed mdoctor 1.2.3 (Blood) as $bin/mdoctor"
says "Add $bin to your PATH"
[ "$(ls -A "$bin")" = mdoctor ] || fail "leaves something else in the folder"

start "picks the file for the machine"
for m in "Darwin arm64 macos-arm64" "Linux aarch64 linux-arm64" "Linux arm64 linux-arm64" "Linux x86_64 linux-x86_64"; do
    # shellcheck disable=SC2086 # three words
    set -- $m
    SYSTEM=$1 MACHINE=$2
    run install.sh
    ok
    grep -q "/releases/download/v1.2.3/mdoctor-$3\$" "$RELEASE/requests" || fail "$1 $2 does not get $3"
    rm "$RELEASE/requests"
done

start "names an unsupported machine and downloads nothing"
SYSTEM=Darwin MACHINE=x86_64
before=$(tree)
run install.sh
refused 1
says "no released program for Darwin x86_64"
[ ! -e "$RELEASE/requests" ] || fail "asked the network"
same "$before"

start "says when GitHub can't be reached"
before=$(tree)
: >"$RELEASE/offline"
run install.sh
refused 1
says "could not reach https://github.com/"
same "$before"

start "says when it can't write to the folder"
echo mine >"$HOME/file"
before=$(tree)
run install.sh --dir "$HOME/file/bin"
refused 1
says "can't write to $HOME/file/bin"
same "$before"

start "says when there is no release yet"
rm "$RELEASE/tag"
before=$(tree)
run install.sh
refused 1
says "no release yet"
same "$before"

start "a new release replaces the installed one"
run install.sh
release 1.3.0
run install.sh
ok
prints "$bin/mdoctor" "mdoctor 1.3.0 (Blood)"

# What a bad release may not do: change the version that is installed.
bad_release() {
    [ "$(ls -A "$bin")" = mdoctor ] || fail "leaves something else in the folder"
    prints "$bin/mdoctor" "mdoctor 1.2.3 (Blood)"
    refused 1
}

for bad in wrong missing double "not hexadecimal" "for another file"; do
    start "refuses a checksum that is $bad"
    run install.sh
    release 1.3.0
    list=$RELEASE/files/SHA256SUMS
    good=$(grep x86_64 "$list")
    why="no usable checksum"
    case $bad in
        wrong)
            printf '%064d  mdoctor-linux-x86_64\n' 0 >"$list"
            why="checksum of mdoctor-linux-x86_64 is wrong"
            ;;
        missing) : >"$list" ;;
        double) printf '%s\n%s\n' "$good" "$good" >"$list" ;;
        "not hexadecimal") printf '%s\n' "${good%  *}x  mdoctor-linux-x86_64" >"$list" ;;
        "for another file") printf '%s.old\n' "$good" >"$list" ;;
    esac
    run install.sh
    says "$why"
    bad_release
done

start "refuses a release without a checksum list or a program"
run install.sh
release 1.3.0
rm "$RELEASE/files/SHA256SUMS"
run install.sh
says "could not download"
bad_release
sums
rm "$RELEASE/files/mdoctor-linux-x86_64"
run install.sh
says "could not download"
bad_release

start "refuses a program that does not run here"
run install.sh
release 1.3.0
printf '#!/bin/sh\nexit 1\n' >"$RELEASE/files/mdoctor-linux-x86_64"
sums
run install.sh
says "does not run on this machine"
bad_release

for signal in HUP INT TERM; do
    start "$signal during a download leaves the installed version"
    run install.sh
    release 1.3.0
    echo "$signal" >"$RELEASE/signal"
    run install.sh
    [ "$(ls -A "$bin")" = mdoctor ] || fail "leaves something else in the folder"
    prints "$bin/mdoctor" "mdoctor 1.2.3 (Blood)"
    case $signal in HUP) refused 129 ;; INT) refused 130 ;; TERM) refused 143 ;; esac
done

start "the options choose the folder and the name"
mkdir "$HOME/my tools"
run install.sh --dir "$HOME/my tools" --name mdoctor-blood
ok
prints "$HOME/my tools/mdoctor-blood" "mdoctor 1.2.3 (Blood)"
[ ! -e "$bin" ] || fail "also uses the default folder"
run uninstall.sh --dir "$HOME/my tools" --name mdoctor-blood
ok
[ -d "$HOME/my tools" ] || fail "removes the folder"
[ -z "$(ls -A "$HOME/my tools")" ] || fail "does not remove the program"

start "the variables choose too, and an option wins"
export MDOCTOR_BIN_DIR="$HOME/a" MDOCTOR_BINARY_NAME=blood
run install.sh
ok
prints "$HOME/a/blood" "mdoctor 1.2.3 (Blood)"
run install.sh --dir "$HOME/b" --name other
ok
prints "$HOME/b/other" "mdoctor 1.2.3 (Blood)"
run uninstall.sh
ok
[ ! -e "$HOME/a/blood" ] || fail "does not remove the program"
prints "$HOME/b/other" "mdoctor 1.2.3 (Blood)"

start "says when another program of that name comes first"
mkdir "$HOME/first"
program 5.0.0 "$HOME/first/mdoctor"
PATH=$HOME/first:$PATH:$bin
run install.sh
ok
says "mdoctor still runs $HOME/first/mdoctor"
PATH=$bin/:$PATH
run install.sh
ok
if grep -q "still runs" "$work/out"; then fail "takes itself for another program"; fi

for script in install.sh uninstall.sh; do
    start "$script refuses a wrong option, folder or name"
    before=$(tree)
    run "$script" --prefix /x
    refused 2
    says "unknown option: --prefix"
    run "$script" --dir
    refused 2
    says "--dir needs a value"
    # shellcheck disable=SC2088 # a ~ that no shell has replaced
    for d in "" bin ../bin "~/bin"; do
        run "$script" --dir "$d"
        refused 2
        says "full path"
    done
    for n in "" . .. ../mdoctor a/b "a b" -x "a;b" é; do
        run "$script" --name "$n"
        refused 2
        says "the name may only have"
    done
    run "$script" --help
    ok
    says "--name NAME"
    same "$before"

    start "$script leaves the original mdoctor and other files alone"
    mkdir -p "$HOME/original" "$bin/folder"
    echo 'echo "mdoctor 5.0.0"' >"$HOME/original/mdoctor"
    program 1.0.0 "$HOME/original/blood"
    ln -s "$HOME/original/mdoctor" "$bin/mdoctor"
    ln -s "$HOME/original/blood" "$bin/link"
    ln -s "$HOME/nowhere" "$bin/broken"
    echo mine >"$bin/file"
    before=$(tree)
    for n in mdoctor link broken file folder; do
        run "$script" --name "$n"
        refused 1
        says "$bin/$n is not mdoctor-blood"
        same "$before"
    done
done

start "uninstall removes the program and nothing else"
mkdir -p "$bin" "$HOME/.mdoctor-blood" "$HOME/.config/mdoctor" "$HOME/.cache/mdoctor"
echo '{"score":96}' >"$HOME/.mdoctor-blood/history.jsonl"
echo /made/up/keep >"$HOME/.config/mdoctor/cleanup_whitelist"
echo mine >"$bin/mdoctor-other"
before=$(tree)
run install.sh
ok
run uninstall.sh
ok
says "Removed $bin/mdoctor"
says "are kept"
same "$before"

start "uninstall says when there is nothing to remove"
before=$(tree)
run uninstall.sh
refused 1
says "there is no $bin/mdoctor"
same "$before"

start "a script that was cut off does nothing"
before=$(tree)
for script in install.sh uninstall.sh; do
    sed '$d' "$root/$script" >"$work/cut.sh"
    sh "$work/cut.sh" >"$work/out" 2>&1 || fail "$script fails"
    [ ! -s "$work/out" ] || fail "$script runs something"
    same "$before"
done

if [ -n "$real" ]; then
    start "installs and removes $real"
    for f in "$RELEASE"/files/mdoctor-*; do cp "$real" "$f"; done
    sums
    run install.sh
    ok
    says "$("$real" version)"
    cmp -s "$real" "$bin/mdoctor" || fail "installs a different file"
    run uninstall.sh
    ok
    [ ! -e "$bin/mdoctor" ] || fail "does not remove the program"
fi

if [ "$failed" != 0 ]; then
    echo "$failed checks failed in $started tests"
    exit 1
fi
echo "ok: $started tests"
