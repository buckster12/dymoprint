# DymoPrint

Простая печать на **DYMO LabelManager 500TS** через CUPS (родной DYMO Connect принтер не видит).

- Текст (можно несколько строк), лента 6/9/12/19/24 мм, шрифт, жирный, авторазмер под ширину ленты
- Поля, фиксированная длина, переворот на 180°, копии
- Рендерит PDF размером ровно с печатную область ленты и шлёт `lp -o MediaType=… -o PageSize=Custom.WxH`

## Запуск

    swift run                # из исходников
    ./build-app.sh           # собрать DymoPrint.app

Иконка: `swift icon/make-icon.swift icon/icon-1024.png`, затем .icns генерируется из PNG (см. icon/).

Отладка без печати: `.build/debug/DymoPrint --pdf out.pdf 12 "текст"`.

Размеры взяты из `/etc/cups/ppd/DYMO_LabelManager_500TS.ppd`: ширина custom-страницы = печатная полоса
(14.4 / 20 / 25.6 / 40 / 51.2 pt), длина до 12800 pt. Принтер сам добавляет ~10 мм ракорда по краям.
