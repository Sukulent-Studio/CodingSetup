# Команды Report-Maker

Запускай из каталога проекта. `$REPORT_TOOLS` — абсолютный путь к `scripts/report_tools.py` в установленном скилле.

```sh
python3 "$REPORT_TOOLS" preflight
python3 "$REPORT_TOOLS" packages modern-g7-32 gost-table
python3 "$REPORT_TOOLS" preflight report.typ
python3 "$REPORT_TOOLS" prepare assignment.pdf --assets assets --out .tmp/report-input
python3 "$REPORT_TOOLS" assets assets --out .tmp/assets-contact.jpg
python3 "$REPORT_TOOLS" check report.typ report.pdf
python3 "$REPORT_TOOLS" prepare report.pdf --out .tmp/report-output
```

- `preflight` проверяет инструменты, справочники, импорты `@local` и литеральные пути в `image(...)` для переданного исходника. Добавляй имена требуемых пакетов через `--require`, если исходника пока нет. Справочники берутся из `references/` рядом со скриптами. Для другого расположения можно передать `--doc-root`.
- `packages` проверяет версии, манифесты, точки входа и симлинки. `packages --source report.typ` проверяет импорты исходника. Для нестандартного каталога Typst задай `TYPST_PACKAGE_PATH` на уровне пространств имён. Например, если `@local` лежит в `/work/packages/local`, укажи `TYPST_PACKAGE_PATH=/work/packages`.
- `prepare` сохраняет метаданные PDF, текстовый слой, изображения страниц и контактные листы. Для сканов смотри изображения страниц. `assets` делает контактный лист из папки изображений.
- `check` запускает Typst, извлекает текст PDF, сообщает число страниц и проверяет литеральные пути к рисункам. Макет, подписи и продолжение таблиц проверяй по самому PDF.

Для полного набора команд нужны Python 3.11+, Pillow, Typst и Poppler (`pdfinfo`, `pdftotext`, `pdftoppm`).
