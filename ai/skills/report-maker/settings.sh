#!/usr/bin/env bash

case "${1:-}" in
    -d|--description) printf '%s\n' "Report-Maker"; exit ;;
esac

skill_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
source "$skill_dir/../../../scripts/setup-menu.sh"
source "$skill_dir/../../../scripts/setup-links.sh"

agents_skills_dir=${CODING_SETUP_AGENTS_SKILLS_DIR:-$HOME/.agents/skills}
claude_skills_dir=${CODING_SETUP_CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}
system_packages=(typst python python-pillow poppler ttf-liberation)

install_dependencies() {
    local package
    local -a missing=()
    if command -v pacman >/dev/null 2>&1; then
        for package in "${system_packages[@]}"; do
            pacman -Qq "$package" >/dev/null 2>&1 || missing+=("$package")
        done
        if (( ${#missing[@]} )); then
            sudo pacman -S --needed "${missing[@]}" || return
        fi
    else
        for package in typst pdfinfo pdftotext pdftoppm; do
            command -v "$package" >/dev/null || missing+=("$package")
        done
        if (( ${#missing[@]} )) ||
            ! python3 -c 'import sys; assert sys.version_info >= (3, 11); import PIL' 2>/dev/null; then
            printf '%s\n' 'Установите Typst 0.15+, Python 3.11+, Pillow, Poppler и Liberation Serif.' >&2
            return 1
        fi
    fi

    python3 -B "$skill_dir/scripts/install_packages.py" && check_dependencies
}

check_dependencies() {
    python3 "$skill_dir/scripts/report_tools.py" preflight --require modern-g7-32 gost-table tituls cetz
}

require_pacman() {
    if ! command -v pacman >/dev/null 2>&1; then
        printf 'Автоматическое удаление системных пакетов доступно через pacman.\n' >&2
        return 1
    fi
}

remove_system_dependencies() {
    require_pacman || return

    local package plan
    local -a installed=() removable=()
    for package in "${system_packages[@]}"; do
        if pacman -Qq "$package" >/dev/null 2>&1; then
            installed+=("$package")
        fi
    done
    if (( ${#installed[@]} == 0 )); then
        printf 'Системные пакеты Report-Maker уже отсутствуют.\n'
        return
    fi

    plan=$(pacman -R --unneeded --print --print-format '%n' -- "${installed[@]}") || return
    for package in "${installed[@]}"; do
        if [[ $'\n'"$plan"$'\n' == *$'\n'"$package"$'\n'* ]]; then
            removable+=("$package")
        fi
    done
    if (( ${#removable[@]} == 0 )); then
        printf 'Установленные системные пакеты требуются другим приложениям.\n'
        return
    fi

    sudo pacman -R --unneeded --confirm -- "${removable[@]}" || return
    for package in "${removable[@]}"; do
        if pacman -Qq "$package" >/dev/null 2>&1; then
            printf 'Системный пакет остаётся установлен: %s\n' "$package" >&2
            return 1
        fi
    done
}

remove_typst_dependencies() {
    python3 -B "$skill_dir/scripts/install_packages.py" --remove
}

remove_skill() {
    case "$1" in
        --remove-with-deps)
            require_pacman && remove_typst_dependencies && remove_system_dependencies || return
            ;;
        --remove-with-system-deps) remove_system_dependencies || return ;;
        --remove-with-typst-deps) remove_typst_dependencies || return ;;
    esac

    local result=0
    remove_setup_link "$skill_dir" "$agents_skills_dir" || result=1
    remove_setup_link "$skill_dir" "$claude_skills_dir" || result=1
    return "$result"
}

remove_menu() {
    local selected
    local -a options=("Только скилл" "С системными и Typst-зависимостями" "С системными зависимостями" "С Typst-зависимостями" "Назад")
    local -a actions=(--remove --remove-with-deps --remove-with-system-deps --remove-with-typst-deps)
    if selected=$(choose_setup_option "Удаление Report-Maker" "${options[@]}"); then
        [[ "$selected" != "${#actions[@]}" ]] || return 0
        remove_skill "${actions[$selected]}"
    fi
}

case "${1:-}" in
    --install) install_setup_link "$skill_dir" "$agents_skills_dir"; exit ;;
    --install-claude) install_setup_link "$skill_dir" "$claude_skills_dir"; exit ;;
    --install-deps) install_dependencies; exit ;;
    --check) check_dependencies; exit ;;
    --remove-menu) remove_menu; exit ;;
    --remove|--remove-with-deps|--remove-with-system-deps|--remove-with-typst-deps)
        remove_skill "$1"
        exit
        ;;
    "")
        options=("Установить для Codex и OpenCode" "Установить для Claude Code" "Установить зависимости" "Проверить зависимости" "Удалить скилл" "Назад")
        actions=(--install --install-claude --install-deps --check --remove-menu)
        while selected=$(choose_setup_option "Report-Maker" "${options[@]}"); do
            [[ "$selected" != "${#actions[@]}" ]] || exit 0
            bash "$skill_dir/settings.sh" "${actions[$selected]}" ||
                printf 'Не удалось выполнить «%s».\n' "${options[$selected]}" >&2
        done
        ;;
    *)
        printf 'Использование: %s [-d|--install|--install-claude|--install-deps|--check|--remove|--remove-with-deps|--remove-with-system-deps|--remove-with-typst-deps]\n' "$0" >&2
        exit 2
        ;;
esac
