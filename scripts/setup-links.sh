#!/usr/bin/env bash

install_setup_link() {
    local source=$1 directory=$2 target
    target="$directory/${source##*/}"

    if [[ -L "$target" && "$target" -ef "$source" ]]; then
        printf 'Уже установлено: %s\n' "$target"
    elif [[ -e "$target" || -L "$target" ]]; then
        printf 'Путь уже занят: %s\n' "$target" >&2
        return 1
    else
        mkdir -p -- "$directory" && ln -s -- "$source" "$directory/" || return
        printf 'Установлено: %s\n' "$target"
    fi
}

remove_setup_link() {
    local source=$1 directory=$2 target
    target="$directory/${source##*/}"

    if [[ -L "$target" && "$target" -ef "$source" ]]; then
        unlink -- "$target" || return
        printf 'Удалена ссылка: %s\n' "$target"
    elif [[ -e "$target" || -L "$target" ]]; then
        printf 'Пропущено стороннее подключение: %s\n' "$target"
    else
        printf 'Ссылка уже отсутствует: %s\n' "$target"
    fi
}
