#!/usr/bin/env bash

case "${1:-}" in
    -d|--description) printf '%s\n' "Report-Maker"; exit ;;
esac

agent_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
root_dir=$(cd -- "$agent_dir/../../../.." && pwd) || exit 1
source "$root_dir/scripts/setup-menu.sh"
source "$root_dir/scripts/setup-links.sh"

install_agent() {
    local config_dir=${XDG_CONFIG_HOME:-$HOME/.config}/opencode
    local profile="$agent_dir/Report-Maker.md"
    local legacy="$config_dir/agent/Report-Maker.md"
    local destination="$config_dir/agents"

    # Keep one profile when updating an existing checkout installed under agent/.
    if [[ -e "$legacy" || -L "$legacy" ]]; then
        destination="$config_dir/agent"
    fi

    bash "$root_dir/ai/skills/report-maker/settings.sh" --install &&
        install_setup_link "$profile" "$destination"
}

case "${1:-}" in
    --install) install_agent; exit ;;
    "")
        while selected=$(choose_setup_option "OpenCode / Report-Maker" "Установить профиль" "Назад"); do
            [[ "$selected" == 0 ]] || exit 0
            install_agent || printf '%s\n' 'Не удалось установить профиль.' >&2
        done
        ;;
    *) printf 'Использование: %s [-d|--install]\n' "$0" >&2; exit 2 ;;
esac
