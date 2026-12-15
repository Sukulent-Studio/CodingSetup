#!/usr/bin/env bash

# Return the selected index. Titles can repeat without changing which script runs.
choose_setup_option() {
    local title=$1
    shift
    local option index=0 PS3='Выберите номер: '
    local -a choices=("$@") gum_options=()

    if [[ -t 0 && -t 2 ]] && command -v gum >/dev/null 2>&1; then
        for option in "${choices[@]}"; do
            gum_options+=("$option"$'\t'"$index")
            index=$((index + 1))
        done
        gum choose --header "$title" --label-delimiter=$'\t' -- "${gum_options[@]}"
        return
    fi

    printf '\n%s\n' "$title" >&2
    select option in "${choices[@]}"; do
        if [[ -n "$option" ]]; then
            index=${REPLY//[[:space:]]/}
            printf '%s\n' "$((10#$index - 1))"
            return
        fi
    done
    return 1
}

# Discover only direct children of the current level.
setup_menu() {
    local directory=$1 entrypoint=$2 title=$3 exit_label=$4
    local script label selected
    local -a choices=() scripts=()

    for script in "$directory"/*/"$entrypoint"; do
        [[ -f "$script" ]] || continue
        label=$(bash "$script" -d) || continue
        [[ -n "$label" && "$label" != *$'\n'* && "$label" != *$'\t'* ]] || continue
        choices+=("$label")
        scripts+=("$script")
    done

    if (( ${#scripts[@]} == 0 )); then
        printf '%s: нет доступных пунктов.\n' "$title" >&2
        return
    fi

    while selected=$(choose_setup_option "$title" "${choices[@]}" "$exit_label"); do
        [[ "$selected" != "${#scripts[@]}" ]] || return 0
        bash "${scripts[$selected]}" || printf 'Не удалось запустить «%s».\n' "${choices[$selected]}" >&2
    done
    return 0
}
