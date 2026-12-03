<p align="center"><img src="icon/icon-1024.png" width="128" alt="DymoPrint icon"></p>

# DymoPrint

[Русская версия](README.ru.md)

A tiny macOS app for printing labels on a **DYMO LabelManager 500TS** through CUPS.

Why: the official DYMO Connect app doesn't see the printer, but printing through the system CUPS queue works.
DymoPrint just renders a correctly sized label and sends it to `lp` — no DYMO Connect, no DYMO web service.

![Screenshot](docs/screenshot.png)

## Features

- Single- or multi-line text
- D1 tapes: 6 / 9 / 12 / 19 / 24 mm
- Font, bold, auto size to fit the tape width (or manual size)
- Alignment, end margins, fixed or automatic length
- Rotate 180°, number of copies, CUPS printer selection
- Live preview, print with ⌘P
- Settings are remembered between launches
- English and Russian UI (English by default)

## Requirements

- macOS 14+
- Printer added in System Settings → Printers & Scanners (queue `DYMO_LabelManager_500TS`), DYMO driver installed (`/Library/Printers/DYMO`)
- Xcode / Swift 6 to build

## Build and run

    ./build-app.sh                       # builds DymoPrint.app
    cp -R DymoPrint.app /Applications/   # install

    swift run                            # or run from source

## How it works

The label is rendered into a PDF whose page width is the printable band of the tape and whose height
is the label length, then printed with

    lp -d DYMO_LabelManager_500TS -o MediaType=12mm -o PageSize=Custom.25.6x164.0 label.pdf

Sizes come from `/etc/cups/ppd/DYMO_LabelManager_500TS.ppd`: the custom page width equals the printable
band (14.4 / 20 / 25.6 / 40 / 51.2 pt for 6–24 mm tape), length up to 12800 pt. The printer adds
about 10 mm of leader at each end.

Debug without printing:

    .build/debug/DymoPrint --pdf out.pdf 12 "text"

The icon is drawn by a script: `swift icon/make-icon.swift icon/icon-1024.png`; `icon/AppIcon.icns` is built from that PNG.

## License

MIT — see [LICENSE](LICENSE).
