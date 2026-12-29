_note_add_paths()
{
    local cur=$1 notes entry rel

    notes=${NOTES:-"$HOME/Documents"}
    # shellcheck disable=SC2088
    case $notes in
        '~')   notes=$HOME ;;
        '~/'*) notes=$HOME/${notes#\~/} ;;
    esac

    while IFS= read -r -d '' entry; do
        rel=${entry#./}
        [[ $rel == "$cur"* ]] || continue

        [[ -d "$notes/$rel" ]] && rel+=/
        COMPREPLY+=("$rel")
    done < <(
        cd -- "$notes" 2>/dev/null &&
            find . -mindepth 1 \( -type f -o -type d \) -print0 2>/dev/null
    )
}

_note()
{
    local cur cmd i arg_idx
    cur=${COMP_WORDS[COMP_CWORD]}
    cmd=
    arg_idx=-1

    for ((i = 1; i < COMP_CWORD; i++)); do
        case ${COMP_WORDS[i]} in
            -h|--help|-v|--version) ;;
            *)
                cmd=${COMP_WORDS[i]}
                arg_idx=$((COMP_CWORD - i))
                break
                ;;
        esac
    done

    if ((arg_idx == -1)); then
        # shellcheck disable=SC2207
        COMPREPLY=( $(compgen -W \
            '-h --help -v --version h help v version o open c cat hist whist l last ls lsf lsr lsd t tree p path s search g grep mv rm rmrf' \
            -- "$cur") )
        _note_add_paths "$cur"
        compopt -o filenames
        return
    fi

    # Continue if command name specified or return (path is specified)
    case $cmd in
        h|help|v|version|o|open|c|cat|hist|whist|l|last|ls|lsf|lsr|lsd|t|tree|p|path|s|search|g|grep|mv|rm|rmrf)
            ;;
        *)
            return
            ;;
    esac

    # Complete for commands that expects an argument(s)
    case $cmd in
        o|open|p|path)
            ((arg_idx == 1)) || return
            ;;
        c|cat|rm|rmrf) # variadic arguments
            : ;;
        mv)
            ((arg_idx == 1 || arg_idx == 2)) || return
            ;;
        *)
            return
            ;;
    esac

    COMPREPLY=()
    _note_add_paths "$cur"
    compopt -o filenames
}

complete -F _note n
complete -F _note n!
