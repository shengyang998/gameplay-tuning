#!/bin/bash
# Offline, user-local installer. Compatible with macOS Bash 3.2.
set -euo pipefail

usage() {
    printf '%s\n' 'Usage: ./install.sh [--dry-run] [--all | TARGET ...]
  --agents        ~/.agents/skills
  --claude        ~/.claude/skills
  --codex         ~/.codex/skills
  --kiro          ~/.kiro/skills
  --antigravity   ~/.gemini/config/skills
  --gemini        ~/.gemini/skills
  --opencode      ~/.config/opencode/skills
  --all           Install to all seven locations
  --dry-run       Check sources and preview actions without writing
  -h, --help      Show this help

Default: install gameplay-tuning in shared skills and, if ~/.claude exists,
in Claude Code. Refresh existing copies in the other locations.
Explicit targets replace the defaults. Conflicting unmanaged files cause
that target to be skipped with a warning and a nonzero exit status.'
}

dry_run=false
requested=""
for arg in "$@"; do
    case "$arg" in
        -h|--help) usage; exit 0 ;;
        --dry-run) dry_run=true ;;
        --all|--agents|--claude|--codex|--kiro|--antigravity|--gemini|--opencode)
            requested="$requested $arg" ;;
        *) printf 'Unknown option: %s\n' "$arg" >&2; usage >&2; exit 2 ;;
    esac
done

case "${HOME:-}" in
    /*) ;;
    *) printf 'HOME must be an absolute path.\n' >&2; exit 1 ;;
esac
cd -P -- "$(dirname -- "$0")"

# Check the complete release before creating even the first target directory.
required=(
    SKILL.md
    references/decisions-and-stakes.md
    references/execution-and-mastery.md
    references/builds-and-systems.md
    references/pacing-and-competition.md
    references/failure-and-replay.md
    references/interactions.md
    references/runtime-and-playtest.md
)
files=(SKILL.md references/*.md)
for file in "${required[@]}" "${files[@]}"; do
    if [[ ! -f "$file" || ! -s "$file" || ! -r "$file" || -L "$file" || "$file" == *$'\n'* ]]; then
        printf 'Missing or invalid package file: %s\n' "$file" >&2
        exit 1
    fi
done

# Accept only the same one-level paths that this installer can produce.
package_path() {
    case "$1" in
        SKILL.md) return 0 ;;
        references/*/*|references/.*) return 1 ;;
        references/*.md) return 0 ;;
        *) return 1 ;;
    esac
}

contains_path() {
    local needle=$1 item
    shift
    for item in "$@"; do
        [[ "$item" != "$needle" ]] || return 0
    done
    return 1
}

# Validate every path before changing this target, including obsolete paths.
# Bash 3.2 with nounset cannot expand an empty array. The sentinel never matches.
check_target() {
    local dest=$1 manifest="$1/.installed-manifest" path
    previous=("")
    # Check ancestors through HOME and above, even when mkdir is skipped.
    path=${dest%/*}
    while [[ -n "$path" ]]; do
        if [[ ! -d "$path" && ( -e "$path" || -L "$path" ) ]]; then
            printf 'Not a directory: %s\n' "$path" >&2
            return 1
        fi
        path=${path%/*}
    done
    for path in "$dest" "$dest/references"; do
        if [[ -L "$path" || ( -e "$path" && ! -d "$path" ) ]]; then
            printf 'Unsafe directory: %s\n' "$path" >&2
            return 1
        fi
    done
    if [[ -L "$manifest" || ( -e "$manifest" && ( ! -f "$manifest" || ! -r "$manifest" ) ) ]]; then
        printf 'Unsafe manifest: %s\n' "$manifest" >&2
        return 1
    fi
    if [[ -f "$manifest" ]]; then
        while IFS= read -r path || [[ -n "$path" ]]; do
            if ! package_path "$path"; then
                printf 'Invalid manifest entry: %s\n' "$path" >&2
                return 1
            fi
            previous+=("$path")
        done < "$manifest" || return 1
    fi
    for path in "${previous[@]:1}" "${files[@]}"; do
        if [[ -L "$dest/$path" || ( -e "$dest/$path" && ! -f "$dest/$path" ) ]]; then
            printf 'Unsafe destination: %s\n' "$dest/$path" >&2
            return 1
        fi
        if [[ -f "$dest/$path" ]] && ! contains_path "$path" "${previous[@]}" &&
            ! cmp -s "$path" "$dest/$path"; then
            printf 'Unmanaged file differs: %s\n' "$dest/$path" >&2
            return 1
        fi
    done
    return 0
}

# Replace files by rename so updating a hard link cannot edit an outside file.
# Commit the manifest last. An interrupted copy can be adopted on the next run.
temp=""
trap 'if [[ -n "$temp" ]]; then rm -f "$temp"; fi' EXIT

# A case-only rename can leave both spellings pointing to the new file on macOS.
still_packaged() {
    local dest=$1 old=$2 current
    for current in "${files[@]}"; do
        if [[ "$old" == "$current" || "$dest/$old" -ef "$dest/$current" ]]; then
            return 0
        fi
    done
    return 1
}

install_target() {
    local dest=$1 path
    if "$dry_run"; then
        printf 'Would install: %s\n' "$dest"
    else
        mkdir -p "$dest/references"
    fi
    for path in "${files[@]}"; do
        if "$dry_run"; then
            printf '  copy %s\n' "$path"
        else
            temp=$(mktemp "$dest/.install.XXXXXXXX")
            cp "$path" "$temp"
            mv -f "$temp" "$dest/$path"
            temp=""
        fi
    done
    for path in "${previous[@]:1}"; do
        if [[ -f "$dest/$path" ]] && ! still_packaged "$dest" "$path"; then
            if "$dry_run"; then
                printf '  remove %s\n' "$path"
            else
                rm -f "$dest/$path"
            fi
        fi
    done
    if ! "$dry_run"; then
        temp=$(mktemp "$dest/.install.XXXXXXXX")
        printf '%s\n' "${files[@]}" > "$temp"
        mv -f "$temp" "$dest/.installed-manifest"
        temp=""
        printf 'Installed: %s\n' "$dest"
    fi
}

status=0
for target in agents claude codex kiro antigravity gemini opencode; do
    case "$target" in
        agents)      root="$HOME/.agents" ;;
        claude)      root="$HOME/.claude" ;;
        codex)       root="$HOME/.codex" ;;
        kiro)        root="$HOME/.kiro" ;;
        antigravity) root="$HOME/.gemini/config" ;;
        gemini)      root="$HOME/.gemini" ;;
        opencode)    root="$HOME/.config/opencode" ;;
    esac
    dest="$root/skills/gameplay-tuning"
    if [[ -z "$requested" ]]; then
        [[ "$target" == agents || ( "$target" == claude && -d "$root" ) ||
            -e "$dest" || -L "$dest" ]] || continue
    else
        [[ " $requested " == *" --all "* || " $requested " == *" --$target "* ]] || continue
    fi
    if check_target "$dest"; then
        install_target "$dest"
    else
        printf 'Warning: skipping %s\n' "$dest" >&2
        status=1
    fi
done
exit "$status"
