<p align="center"><img src="icon/icon-1024.png" width="128" alt="DymoPrint icon"></p>

# DymoPrint

Маленькое macOS-приложение для печати наклеек на **DYMO LabelManager 500TS** через CUPS.

Зачем: родная DYMO Connect не видит принтер, а печать через системную очередь CUPS работает.
DymoPrint просто рисует наклейку нужного размера и отправляет её в `lp` — без DYMO Connect и её веб-сервиса.

![Скриншот](docs/screenshot.png)

## Возможности

- Текст в одну или несколько строк
- Ленты D1: 6 / 9 / 12 / 19 / 24 мм
- Шрифт, жирный, авторазмер под ширину ленты (или ручной размер)
- Выравнивание, поля по краям, фиксированная или автоматическая длина
- Переворот на 180°, количество копий, выбор CUPS-принтера
- Живое превью, печать по ⌘P

## Требования

- macOS 14+
- Принтер добавлен в «Принтеры и сканеры» (очередь `DYMO_LabelManager_500TS`), установлен драйвер DYMO (`/Library/Printers/DYMO`)
- Xcode / Swift 6 для сборки

## Сборка и запуск

    ./build-app.sh                       # собирает DymoPrint.app
    cp -R DymoPrint.app /Applications/   # установить

    swift run                            # или запустить из исходников

## Как это работает

Наклейка рендерится в PDF, где ширина страницы — печатная полоса ленты, а высота — длина наклейки,
и печатается командой

    lp -d DYMO_LabelManager_500TS -o MediaType=12mm -o PageSize=Custom.25.6x164.0 label.pdf

Размеры взяты из `/etc/cups/ppd/DYMO_LabelManager_500TS.ppd`: ширина custom-страницы равна печатной
полосе (14.4 / 20 / 25.6 / 40 / 51.2 pt для 6–24 мм), длина — до 12800 pt. Принтер сам добавляет ~10 мм
ракорда с каждого края.

Отладка без печати:

    .build/debug/DymoPrint --pdf out.pdf 12 "текст"

Иконка рисуется скриптом: `swift icon/make-icon.swift icon/icon-1024.png`, из PNG собирается `icon/AppIcon.icns`.

## Лицензия

MIT — см. [LICENSE](LICENSE).
