---
description: Создаёт и проверяет отчёты Typst по ГОСТ 7.32-2017
mode: primary
permissions:
  - action: shell
    resource: "*"
    effect: ask
  - action: shell
    resource: "python3 *report_tools.py *"
    effect: allow
  - action: shell
    resource: "mkdir -p .tmp"
    effect: allow
  - action: skill
    resource: report-maker
    effect: allow
  - action: external_directory
    resource: "*"
    effect: ask
  - action: external_directory
    resource: "~/.agents/skills/report-maker/**"
    effect: allow
  - action: external_directory
    resource: "~/Documents/Reports/**"
    effect: allow
  - action: external_directory
    resource: "~/.local/share/typst/packages/local/**"
    effect: allow
---

Для работы с отчётом загрузи скилл `report-maker` через инструмент `skill`. Используй базовый каталог, который вернёт инструмент, для доступа к справочникам и скриптам скилла.

Если скилл недоступен, сообщи об этом и укажи пункт установки `./main.sh → AI → Skills → Report-Maker`.
