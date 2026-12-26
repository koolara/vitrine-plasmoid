# Vitrine

**Тихий стеклянный монитор для рабочего стола KDE Plasma.** Нагрузка NVIDIA GPU и Intel iGPU, видеопамять, температура, потребление, частоты и оперативная память — в одной спокойной карточке, которая подстраивается под отведённое ей место.

[English](README.md) · **Русский** · [Дизайн-система](DESIGN.md) · [Последний релиз](https://github.com/koolara/vitrine-plasmoid/releases/latest)

[![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6.x-1d99f3?logo=kde&logoColor=white)](#требования)
[![Qt 6](https://img.shields.io/badge/Qt-6-41cd52?logo=qt&logoColor=white)](#требования)
[![Wayland tested](https://img.shields.io/badge/Wayland-tested-ffbc00?logo=wayland&logoColor=black)](#требования)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Latest release](https://img.shields.io/github/v/release/koolara/vitrine-plasmoid?display_name=tag)](https://github.com/koolara/vitrine-plasmoid/releases/latest)

![Vitrine — форматы Compact, Standard и Extended](screenshots/preview.png)

Нативный виджет KDE Plasma 6 на QML/Qt 6. Без Electron, фоновых демонов, root и дополнительных пакетов. Все показания берутся из `ksystemstats` — того же источника, что использует KDE System Monitor.

На реальном рабочем столе (CachyOS, Plasma 6.8.4, Wayland):

![Vitrine на рабочем столе](screenshots/desktop.png)

В панели виджет превращается в стеклянную капсулу `● GPU 34%  ● VRAM 31%` (в паре, фиолетовым NVIDIA), `● iGPU 12%`, `● RAM 25%`; по клику открывается полная карточка:

![Vitrine в панели](screenshots/panel.png)

## Чем выделяется

- **Один герой, ясная иерархия.** В Standard и Extended главный — NVIDIA GPU: самая крупная цифра, единственный график в Standard и собственная строка VRAM. Intel iGPU и память — поддерживающие строки той же анатомии; детали вынесены в тихие мета-строки 13 px.
- **Цвет = ресурс, а не декор.** NVIDIA всегда фиолетовая, Intel iGPU всегда синяя, память всегда зелёная. Янтарный и красный — только состояния давления памяти. Палитр и перекрашивания между размерами нет.
- **Три формата, одна система.** Compact, Standard и Extended собраны из одних компонентов (`MetricBlock`, `Meter`, `Sparkline`), плюс капсула для панели. Токены, типографика, отступы и правила — в [`DESIGN.md`](DESIGN.md).
- **Честные числа.** Показывается ровно то, что отдаёт ksystemstats; чего железо не сообщает — скрывается или показывается прочерком, а не нулём. Подписи `частота`, `память`, `VRAM`, `Кэш`, `Подкачка` делают каждую цифру понятной.
- **Спокойствие по умолчанию.** Один графитовый (или белый) стеклянный лист, тонкие полосы, графики за 60 секунд без осей; подписи интерфейса — на русском или английском, по языку системы.

## Форматы

| Формат | Размер (с тенью) | Что внутри |
| --- | --- | --- |
| **Compact** | 280 × 190 | только главное: NVIDIA GPU, Intel iGPU, память — подпись, значение и полоса |
| **Standard** (по умолчанию) | 504 × 384 | NVIDIA-герой (40 px) с метой `54 °C · 55 W · частота 1.46 GHz`, полоса загрузки, строка `VRAM 4.3 / 8 GB` и график за 60 с; Intel iGPU и память — строки 26 px с метой (`частота`, `Кэш · Подкачка`), состоянием памяти (`Норма` / `Повышено` / `Критично`) и полосой `used + кэш` |
| **Extended** | 656 × 444 | тот же стек крупнее (44 / 30 px), графики у всех трёх блоков, в мете NVIDIA добавляется частота памяти |
| **Pill** | по высоте панели | `● GPU 34%  ● VRAM 31%   ● iGPU 12%   ● RAM 25%` в стеклянной капсуле — загрузка и заполнение VRAM дискретной видеокарты стоят рядом фиолетовым, остальные ресурсы сохраняют свои цвета; клик открывает Standard в popup |

Формат выбирается автоматически по размеру карточки; внутри формата все размеры умножаются на `s` (0.60–1.80), поэтому при растягивании карточка сохраняет пропорции. Точные правила — в [DESIGN.md](DESIGN.md).

## Требования

| | |
| --- | --- |
| **Рабочий стол** | KDE Plasma 6. Проверено на Plasma 6.8.4, KWin, Wayland. На X11, скорее всего, заработает, но не проверялось. |
| **Qt** | Qt 6.8+ (проверено на 6.12.1): Qt Quick, Qt Quick Effects (`MultiEffect`), QML-модуль `org.kde.ksysguard.sensors`. |
| **Компоненты Plasma** (уже в составе Plasma) | `plasma-workspace`, `libksysguard` (модуль сенсоров), `ksystemstats` (`plasma-ksystemstats.service`, запускается по D-Bus при первом обращении), `kpackagetool6` из `kpackage` для установки. |
| **Видеокарты** | Дискретная NVIDIA на проприетарном драйвере (GPU-плагин ksystemstats; проверено на GeForce RTX 3070 Laptop) и вторая видеокарта — Intel iGPU (i915; проверено на Iris Xe, Alder Lake-P) или AMD, с подписью по имени. Без второй видеокарты строка iGPU просто скрывается. |
| **Права** | Не нужны. Ни root, ни sudo, ни вспомогательных скриптов. |
| **Пакеты в Arch / CachyOS** | `libksysguard`, `ksystemstats`, `kpackage` (репозиторий `extra`). В других дистрибутивах — эквиваленты, дающие `org.kde.ksysguard.sensors` и `kpackagetool6`. |

## Установка

### Из релиза

Скачай `vitrine-1.0.0.plasmoid` из [последнего релиза](https://github.com/koolara/vitrine-plasmoid/releases/latest) и установи:

```bash
kpackagetool6 --type Plasma/Applet --install ~/Downloads/vitrine-1.0.0.plasmoid
```

### Из исходников

```bash
git clone https://github.com/koolara/vitrine-plasmoid.git
cd vitrine-plasmoid
make install            # kpackagetool6 --type Plasma/Applet --install package
```

### Добавить на рабочий стол или в панель

- **Рабочий стол:** ПКМ по рабочему столу → **Войти в режим редактирования** → **Добавить виджеты…** → найти **Vitrine** → перетащить на рабочий стол.
- **Панель:** так же перетащить **Vitrine** на панель. Там он становится капсулой; клик открывает полную карточку в popup. Толщина панели меняется в **Настройках панели** — капсула масштабируется под неё.
- **Размер на рабочем столе:** в режиме редактирования навести на виджет и тянуть за ручки по краям/углам. Около 280 × 190 — Compact; на 504 × 384 — Standard; от 656 × 444 — Extended.
- **Обновление после `git pull`:** `make upgrade`, затем перезапустить plasmashell, чтобы он перечитал QML: `systemctl --user restart plasma-plasmashell.service`.
- **Удаление:** `make uninstall` (или `kpackagetool6 --type Plasma/Applet --remove io.github.koolara.vitrine`).

## Настройки

ПКМ по виджету → **Настройка виджета…**:

| Настройка | Значения | По умолчанию |
| --- | --- | --- |
| **Glass** | Тёмное / Светлое | Тёмное |
| **Refresh** | Каждую секунду / 2 секунды / 5 секунд | 1 с |
| **Show the Intel iGPU row** | вкл / выкл | вкл |
| **Animate readings** | вкл / выкл | вкл |

Подписи интерфейса следуют языку системы (русский или английский). Названия сенсоров ksystemstats уже локализованы самой Plasma.

## Как это устроено

```
ksystemstats  ──D-Bus──▶  org.kde.ksysguard.sensors (Sensor)  ──▶  SensorHub.qml  ──▶  раскладки
(опрашивает железо)       один Sensor на показатель                производные величины,   VitrineCard:
                                                                     история 60 сэмплов      Compact / Standard / Extended
```

- **Источники данных.** Никаких вспомогательных бинарников и скриптов. `SensorHub.qml` объявляет объекты `Sensors.Sensor`; ksystemstats запускается по D-Bus при первом обращении.

| Показатель | ID сенсора |
| --- | --- |
| Загрузка GPU, VRAM занято, VRAM всего | `gpu/gpuN/usage`, `gpu/gpuN/usedVram`, `gpu/gpuN/totalVram` |
| Температура, частота ядра, частота памяти, мощность | `gpu/gpuN/temperature`, `gpu/gpuN/coreFrequency`, `gpu/gpuN/memoryFrequency`, `gpu/gpuN/power` |
| Имена GPU (для определения) | `gpu/gpuN/name` |
| Загрузка и частота iGPU / второй видеокарты | `gpu/gpuN/usage`, `gpu/gpuN/coreFrequency` |
| Память: занято, всего, кэш | `memory/physical/used`, `memory/physical/total`, `memory/physical/cache` |
| Подкачка: занято, всего | `memory/swap/used`, `memory/swap/total` |
| Давление памяти (PSI, some 10 s) | `pressure/memory/some10Sec` |

- **Определение GPU.** Читаются имена `gpu0…gpu3` (`gpu/gpuN/name`): имя, подходящее под `nvidia|geforce|rtx|gtx|quadro|tesla`, становится героем NVIDIA; первая оставшаяся видеокарта под `intel|iris|xe|arc|uhd|alder|radeon|amd` — поддерживающей строкой с подписью *Intel iGPU* или *AMD GPU*. Если имена не пришли, используется фолбэк: `gpu0` — дискретная, `gpu1` — встроенная.
- **Память.** Занятая память — `memory/physical/used`; кэш рисуется более светлым вторым сегментом после неё (`fade(color, 0.32)`) и не выходит за трек. Давление: PSI ≥ 10 % → «Повышено», ≥ 40 % → «Критично»; если PSI недоступен — 78 % / 92 % занятой памяти.
- **Графики.** `SensorHub.qml` хранит кольцевой буфер из 60 сэмплов на ресурс, по одному на тик обновления. Простаивающий GPU рисует ровную линию, а не пустой график.
- **Недоступные данные.** Если сенсор не отдаёт положительного значения (например, температура или мощность встроенной графики), пункт меты просто исчезает; блок без данных показывает `—`. Нули не выдумываются.

## Структура проекта

```
vitrine-plasmoid/
├── DESIGN.md                     # дизайн-система: токены, типографика, компоненты, форматы, состояния
├── package/                      # плазмоид (ставится в ~/.local/share/plasma/plasmoids/io.github.koolara.vitrine)
│   ├── metadata.json
│   └── contents/
│       ├── config/{main.xml,config.qml}
│       └── ui/
│           ├── main.qml          # PlasmoidItem: compact + full представления
│           ├── FullRepresentation.qml, CompactRepresentation.qml
│           ├── VitrineCard.qml   # стеклянная карточка, выбор Compact / Standard / Extended
│           ├── StackedLayout.qml # Standard и Extended: NVIDIA → iGPU → память
│           ├── CompactLayout.qml # Compact: три строки «подпись — значение — полоса»
│           ├── MetricBlock.qml   # блок ресурса: подпись+мета, цифра+состояние+график, полоса, строка VRAM
│           ├── Meter.qml, Sparkline.qml, GlassBackground.qml
│           ├── VitrinePill.qml   # капсула для панели
│           ├── VitrineTheme.qml  # цветовые токены и слова интерфейса (ru / en)
│           ├── SensorHub.qml     # Sensors.Sensor, производные величины, история 60 сэмплов
│           ├── format.js         # форматирование чисел
│           └── configGeneral.qml
├── dev/
│   ├── preview.qml               # стенд: Extended, Standard (тёмный/светлый), Compact, капсулы
│   ├── MockHub.qml               # правдоподобные данные и история для скриншотов
│   └── shoot.sh                  # рендерит лист в окне и снимает его через spectacle
├── screenshots/
├── Makefile
├── LICENSE
├── README.md · README.ru.md
```

## Разработка

Для правок дизайна перезапускать Plasma не нужно:

```bash
# Дизайн-лист с тестовыми данными в настоящем окне (со стеклом), скриншот через spectacle:
./dev/shoot.sh screenshots/preview.png 4.2

# Живые данные из ksystemstats, офскрин-рендер в PNG (без стекла, но с реальными цифрами):
QT_QPA_PLATFORM=offscreen qml6 dev/preview.qml -- /tmp/vitrine-live.png 6000

# Собрать архив .plasmoid для релиза:
make package            # -> dist/vitrine-1.0.0.plasmoid
```

`./dev/shoot.sh` обращается к KWin по D-Bus, чтобы сфокусировать окно превью, и вызывает `spectacle`; это только удобство для разработки.

## Если что-то не так

- **Карточка пустая или с прочерками сразу после добавления.** ksystemstats запускается по D-Bus при первом запросе и отдаёт первые показания через секунду. Если пусто дольше — проверь `systemctl --user status plasma-ksystemstats.service` и `journalctl --user -u plasma-ksystemstats.service -n 30`.
- **Нет строки iGPU.** Либо выключена настройка *Show the Intel iGPU row*, либо ksystemstats не видит эту видеокарту. Проверь, что он отдаёт: `gdbus call --session --dest org.kde.ksystemstats1 --object-path /org/kde/ksystemstats1 --method org.kde.ksystemstats1.allSensors | grep -o "gpu/gpu[0-9]*/[a-zA-Z]*" | sort -u`.
- **Правки QML не видны после `make upgrade`.** plasmashell кэширует загруженный QML до конца жизни процесса; перезапусти его: `systemctl --user restart plasma-plasmashell.service`.
- **Капсула в панели слишком мелкая или крупная.** Её высота равна толщине панели; меняется в режиме редактирования панели → «Настройки панели».
- **Сессия X11.** Виджет использует только кроссплатформенные элементы Qt Quick, но проверялся он только на Wayland.

## Благодарности и лицензия

- Визуальное направление и исходная идея стеклянной панели — [ftop](https://github.com/Nongfsq/ftop) от Nongfsq (MIT). Vitrine начинался как перенос его облика на Plasma, а затем получил собственную дизайн-систему ([`DESIGN.md`](DESIGN.md)), фиксированные цвета ресурсов и структуру из трёх форматов.
- Всё в этом репозитории — оригинальный QML, распространяется по [лицензии MIT](LICENSE).
