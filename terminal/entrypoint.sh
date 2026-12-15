#!/usr/bin/env bash

case "${1:-}" in
    -d|--description) printf '%s\n' "Terminal" ;;
    *) printf '%s\n' "Настройка Zsh и приглашения командной строки пока в разработке." ;;
esac
