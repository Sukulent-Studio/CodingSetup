# Раздел AI

- [entrypoint.sh](entrypoint.sh) ищет дочерние разделы по `entrypoint.sh`. У [Skills](skills/entrypoint.sh) пункты берутся из `skills/<скилл>/settings.sh`, у [OpenCode](opencode/entrypoint.sh) — из `opencode/agents/<агент>/settings.sh`.
- Общие инструкции по использованию скилла и его ресурсы храни в `skills/<скилл>/`. Настройки клиента, профиль агента и его разрешения храни в каталоге клиента. Установщики используют общие функции [меню](../scripts/setup-menu.sh) и [подключения симлинками](../scripts/setup-links.sh).
- Перед изменением скилла Report-Maker или его профиля OpenCode прочитай [инструкции по сопровождению Report-Maker](skills/report-maker/AGENTS.md).
