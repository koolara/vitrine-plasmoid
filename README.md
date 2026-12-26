# ftop для KDE Plasma 6

Тихий «стеклянный» виджет рабочего стола: нагрузка дискретной **NVIDIA** и встроенной **Intel iGPU**, видеопамять, температура, потребление, частоты и оперативная память. Визуально повторяет [ftop](https://github.com/Nongfsq/ftop) (MIT, © 2026 Nongfsq) — тёмное стекло, бейджи-кольца, капсульные колонки, полоса памяти.

![Превью всех размеров](screenshots/preview.png)

На реальном рабочем столе (CachyOS, KDE Plasma 6.8, Wayland):

![Виджет на рабочем столе](screenshots/desktop.png)

В панели виджет сворачивается в стеклянную «пилюлю» (`GPU% · iGPU% · RAM%`), по клику открывается полная карточка:

![Виджет в панели](screenshots/panel.png)

## Что показывает

| Блок | Данные |
| --- | --- |
| **NVIDIA** (сиреневая колонка) | загрузка GPU (кольцо + колонка + число), текущая частота (белая риска в колонке и подпись внизу), VRAM `использовано / всего`, температура, потребление, частота памяти |
| **Intel iGPU** (синяя колонка) | загрузка, текущая частота |
| **Память** (зелёный бейдж) | `использовано / всего GB`, уровень давления («Норма» / «Повышено» / «Критично», по PSI памяти), полоса `использовано + кэш` (кэш — полупрозрачный сегмент), отдельная капсула подкачки, легенда «Кэш … GB / Подкачка … GB» |

Карточка сама выбирает раскладку под размер (как ftop):

- **Full** (по умолчанию 496×240) — колонки GPU, память, легенда, 4 ячейки статистики;
- **Medium** — компактнее: колонки, память, 2×2 ячейки без легенды;
- **Small** — только фигуры: NVIDIA, iGPU, память и полоса памяти.

## Как это устроено

- **Нативный плазмоид Plasma 6** (Qt 6 / QML), без Electron, без фоновых демонов и без root.
- **Данные** берутся из `ksystemstats` через штатный QML-модуль `org.kde.ksysguard.sensors` (`Sensors.Sensor`) — тот же источник, что у KDE System Monitor. Служба `plasma-ksystemstats.service` активируется по D-Bus сама при первом обращении.
- **Определение GPU** — по имени (`gpu/gpuN/name`): NVIDIA ищется по `nvidia|geforce|rtx|gtx|quadro|tesla`, iGPU — по `intel|iris|xe|arc|uhd|alder|radeon|amd`, поэтому порядок `gpu0/gpu1` не важен (если имена ещё не пришли — фолбэк `gpu0` = дискретная, `gpu1` = встроенная).
- **Используемые сенсоры**: `gpu/gpuN/usage`, `usedVram`, `totalVram`, `temperature`, `coreFrequency`, `memoryFrequency`, `power`; `memory/physical/used`, `total`, `cache`; `memory/swap/used`, `total`; `pressure/memory/some10Sec`.
- Недоступное железом показывается прочерком, а не нулём. Занятая память = `used` из ksystemstats, кэш — `memory/physical/cache` (рисуется после used и не вылезает за трек).
- **Анимации**: колонки, дуги колец и полосы плавно «догоняют» новые значения (`SmoothedAnimation`), как в ftop.

## Установка

Требуется KDE Plasma 6 (проверено на 6.8.4, Wayland, Qt 6.12) и `libksysguard` (уже в составе Plasma).

```bash
make install        # kpackagetool6 --type Plasma/Applet --install package
```

Затем на рабочем столе: **ПКМ → Войти в режим редактирования → Добавить виджеты → ftop**, либо перетащить из списка. Размер меняется ручками в режиме редактирования. В панель добавляется так же — там он превращается в пилюлю.

Обновление после правок: `make upgrade`, после чего перезапустить plasmashell (`systemctl --user restart plasma-plasmashell.service`), чтобы он перечитал QML. Удаление: `make uninstall`.

## Настройки виджета

ПКМ по виджету → **Настройка виджета…**:

- **Palette** — `Sea` (синий/сиреневый/зелёный), `Graphite` (графит/бежевый), `Warm` (коралл/жёлтый/розовый);
- **Glass** — тёмное или светлое стекло;
- **Refresh** — 1 / 2 / 5 секунд;
- **Show the Intel iGPU column** — скрыть встроенную графику;
- **Show VRAM, temperature, power and clock** — скрыть блок статистики;
- **Animate readings** — выключить анимации.

## Структура

```
ftop-plasmoid/
├── package/                        # сам плазмоид (ставится в ~/.local/share/plasma/plasmoids/com.ivan.ftop)
│   ├── metadata.json
│   └── contents/
│       ├── config/{main.xml,config.qml}
│       └── ui/
│           ├── main.qml            # PlasmoidItem: compact + full представления
│           ├── FullRepresentation.qml, CompactRepresentation.qml
│           ├── FtopCard.qml        # стеклянная карточка, выбор тира Full/Medium/Small
│           ├── FullLayout.qml, MediumLayout.qml, SmallLayout.qml
│           ├── ColumnBlock.qml     # колонки NVIDIA + iGPU с бейджами и часами
│           ├── MemoryModule.qml, MemoryBar.qml
│           ├── StatGrid.qml        # VRAM, температура, мощность, частота памяти
│           ├── FtopPill.qml        # пилюля для панели
│           ├── Figure.qml, Badge.qml, CapsuleColumn.qml, GlassBackground.qml, Glyph.qml
│           ├── FtopTheme.qml       # токены дизайна из ftop Theme.swift
│           ├── SensorHub.qml       # все Sensors.Sensor + производные величины
│           ├── format.js           # форматирование чисел как в ftop
│           └── configGeneral.qml
├── dev/
│   ├── preview.qml                 # стенд: все тиры, палитры и пилюли
│   ├── MockHub.qml                 # правдоподобные данные для скриншотов
│   └── shoot.sh                    # окно превью → скриншот через spectacle
├── screenshots/
├── Makefile
└── LICENSE
```

## Разработка и превью без Plasma

```bash
# Дизайн-лист с «живыми» тестовыми данными и настоящим стеклом (окно + spectacle):
./dev/shoot.sh screenshots/preview.png 4.8

# Живые данные из ksystemstats, офскрин-рендер в PNG (без эффектов стекла, но с реальными цифрами):
QT_QPA_PLATFORM=offscreen qml6 dev/preview.qml -- /tmp/ftop-live.png 6000
```

## Благодарности

Дизайн, палитры, типографика и правила форматирования вдохновлены [ftop](https://github.com/Nongfsq/ftop) (© 2026 Nongfsq, MIT). Код плазмоида написан с нуля на QML и распространяется по лицензии MIT (см. `LICENSE`).
