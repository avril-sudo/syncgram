# Syncgram — Telegram-клиент в стиле Syncthekey

Две сборки одного бренда **Syncgram** + интерактивное превью и генератор иконок:

1. **Форк Telegram-iOS** (`../Nicegram-iOS-master`) — реальный MTProto-клиент. В нём переименован бренд, заменены bundle id, URL-схема, иконки, тема перекрашена в палитру Syncthekey с именем **Syncgram Night**.
2. **Автономное SwiftUI-приложение** (`SyncgramApp/`) — витрина дизайна без сетевого слоя: чаты, переписка с авто-ответом, дашборд синхронизации, настройки, тосты. Собирается в `Syncgram.ipa` на macOS / GitHub Actions.
3. **Превью** (`preview/index.html`) — интерактивный прототип того же приложения в браузере: работает без сборки, все клики, анимации, поиск, папки, акценты и тосты живые.

Дизайн-источник: Qt-приложение **Syncthekey** (`C:\Users\Professional\Desktop\CONCRETNO\ZilchKeyHunter\qt`), файлы `Theme.qml`, `Btn.qml`, `Switch.qml`, `Field.qml`, `Toast.qml`, `Dashboard.qml`, `AccountCard.qml`.

---

## Скриншоты

| Чаты | Переписка |
|---|---|
| ![Чаты](screenshots/desktop-chats.png) | ![Переписка](screenshots/desktop-chat.png) |

| Sync-дашборд | Тост |
|---|---|
| ![Sync](screenshots/desktop-sync.png) | ![Тост](screenshots/desktop-toast.png) |

| Настройки | Мобильная ширина |
|---|---|
| ![Настройки](screenshots/desktop-settings.png) | ![Мобильная](screenshots/mobile-chats.png) |

---

## Дизайн-токены Syncthekey

### Палитра (`Theme.qml`)

| Токен | Hex | Где используется |
|---|---|---|
| `bg` | `#090B10` | фон экранов, LaunchScreen |
| `surface` | `#12151C` | карточки, шапки, таб-бар, входящие пузыри |
| `surfaceHover` | `#171B23` | hover, непрочитанные чаты |
| `input` | `#0C0F14` | поля ввода, вторичные кнопки |
| `border` | `#1F252F` | рамки карточек, полей, тумблеров |
| `hairline` | `#191E27` | разделители строк |
| `accent` | `#4E6CEC` | акцент по умолчанию, активные вкладки, включённые тумблеры |
| `accentHover` | `#6480F8` | hover/нажатие акцентных кнопок и активных элементов |
| `accentSoft` | `#1E284A` | нажатое состояние вторичной кнопки |
| `text` | `#F2F4F8` | основной текст |
| `textSoft` | `#D8DEE9` | текст вторичных кнопок |
| `muted` | `#878F9E` | подписи, превью сообщений |
| `dim` | `#5C6472` | плейсхолдеры, заголовки секций |
| `warn` | `#E4585B` | ошибки, тост error, «выйти» |
| `ok` | `#55C98A` | успех, онлайн-точки |

Исходящие пузыри (для белого текста берутся затемнённые оттенки): periwinkle `#3D56C4`, mint `#2C8A5E`, coral `#A63D40`, amber `#9C7430`. Дополнительно: трек выключенного тумблера `#232933`, тона тостов `#1B2547` (info) / `#163026` (success) / `#3A1D22` (error).

### Движение

| Элемент | Спека | Где в SwiftUI |
|---|---|---|
| `SGButtonStyle` | высота 32 pt, радиус 5, нажатие 0.96, 90 ms OutCubic, цвет 160 ms | `SyncgramApp/Sources/Components.swift` |
| `SGSwitch` | 40×22, бегунок 18×18, сдвиг 18 pt за 220 ms OutCubic, цвет 180 ms | `Components.swift` (`SGSwitch`) |
| `SGField` | высота 42, фон `input`, фокус — рамка accent 1.4 px | `Components.swift` (`SGField`) |
| `SGToastView` | высота 48, чип 28×28, въезд справа 26 pt → 0 за 260 ms, автоскрытие 3000 ms, максимум 3 | `Components.swift` (`SGToastView`), `RootView.swift` (`ToastOverlay`) |
| Смена вкладки | появление 240 ms + сдвиг 14 px | `RootView.swift` |
| Пейджер Sync | каскад 240 ms, счётчики 0 → N за 480 ms OutCubic | `SyncView.swift` (`CountUpText`) |
| Пульс статуса | точка 8 pt + ореол, период ~1.4 с | `Components.swift` (`PulseDot`) |
| Тумблер «In-app animations» | отключает анимации тостов и переходов | `SettingsView.swift` → `AppState.animationsEnabled` |

---

## Что изменено в форке `Nicegram-iOS-master`

Скрипт `tools/rebrand.py` (идемпотентный, каждый изменённый файл сохраняется в `syncgram/backup/<timestamp>/`):

- **Локализация**: значения `Nicegram` → `Syncgram` во всех `Telegram/Telegram-iOS/*.lproj/*.strings` (335 значений; ключи не тронуты).
- **Отображаемое имя**: `Telegram/BUILD` — `CFBundleDisplayName` и `NSUbiquitousContainerName` → `Syncgram`, расширения/usage-строки с брендом переименованы.
- **Bundle ID**: добавлен `app.syncgram` в `nicegram_bundle_ids` и `store_bundle_ids` (`Telegram/BUILD`), `Config-Fork.xcconfig` (`APP_NAME=Syncgram`, `APP_BUNDLE_ID=app.syncgram`, `APP_SPECIFIC_URL_SCHEME=syncgram`), `GoogleService-Info.plist`, `ci/fastlane/Fastfile`, `.github/workflows/{beta,master}.yml`.
- **URL-схема**: добавлена `syncgram` рядом с `nicegram` в `Telegram/BUILD`.
- **Хардкод-литералы**: `PresentationData.swift`, `PresentationTheme.swift`, `TelegramRootController.swift`, `StringUtils.swift`, `ThemeSettingsAppIconItem.swift`, `DebugController.swift`, watch `QrLoginView.swift`.
- **Watch-таргет**: `prebuilt_watchos.bzl`, `prebuilt_watchos_patch.sh`, `WatchApp/project.yml`, `tgwatch.xcodeproj/project.pbxproj`, `Info.plist` → `app.syncgram` / `Syncgram`.
- **Иконки**: `tools/make_syncgram_icons.py --install-assets` заменил `PrimaryIcon.appiconset`, `AppIcon.png` в watch-наборе и все PNG в `InAppIcons/*` (оригиналы — в `backup/original-appicons-xcassets`).
- **Тема**: `Telegram/Telegram-iOS/Resources/Nicegram/nicegram-theme.txt` переписан `tools/theme_syncgram.py` из оригинала (`original-nicegram-theme.txt`): `name: Syncgram`, `basedOn: classic`, `dark: true`, цвета сведены к палитре выше, исходящие пузыри затемнены до `3d56c4` / `3046a8`, accent `4e6cec`, поля ввода `0c0f14`/`1f252f`. Парсер темы (`makePresentationTheme(data:)`) не трогался.
- **LaunchScreen.xib**: фон → `#090B10`.

Внутренние имена модулей (`Nicegram`, `NicegramAssistant`, технические ключи) намеренно оставлены — меняется только пользовательская часть.

---

## Автономное приложение `SyncgramApp`

```
SyncgramApp/
├── Sources/
│   ├── Theme.swift          палитра SG, Color(hex:), Font.sg, анимации
│   ├── Components.swift     SGButtonStyle, SGIconButton, SGSwitch, SGField, SGCard,
│   │                        SGCaption, PulseDot, SGAvatar, SGToastView, SGWaveform,
│   │                        SGWaveText, SGHaptic
│   ├── AppState.swift       состояние, чаты, отправка + авто-ответ, тосты, тикер
│   ├── SeedData.swift       6 демо-чатов
│   ├── SyncgramApp.swift    @main
│   ├── RootView.swift       таб-бар, переходы, оверлей чата, тосты
│   ├── ChatsView.swift      шапка, статус-полоса с waveform, поиск, папки, список
│   ├── ChatView.swift       переписка, индикатор печати, композер
│   ├── SyncView.swift       дашборд: статус, счётчики, быстрые действия, устройства
│   └── SettingsView.swift   акцент, поведение, «Toast lab», о приложении
├── Resources/               Rubik-Regular/SemiBold.ttf
└── Assets.xcassets/         AppIcon, AccentColor, LaunchBackground
```

- **Язык/таргет**: Swift 5, iOS 16.0+, только iPhone, портрет, тёмный стиль, бандл `app.syncgram`, схема `syncgram://`.
- **Шрифт**: Rubik (OFL), подключён через `UIAppFonts`.
- **Акценты**: Periwinkle / Mint / Coral / Amber; перекрашивают вкладки, кнопки, тумблеры, пузыри, waveform и точки. Исходящие пузыри используют затемнённую пару к акценту, чтобы белый текст оставался читаемым.
- **Что умеет витрина**: поиск и папки (All / Unread / Groups / Personal), открытие чата, отправка сообщения с индикатором печати и авто-ответом, счётчики с count-up, живой пинг/аптайм (секундный тикер), переключение акцента, тумблеры, три вида тостов с автоскрытием, «Ping all», «Speed test», «Terminate sessions», лог-аут-демо.
- **Чего не умеет**: это локальная демонстрация без MTProto. Полноценный Telegram-клиент — форк из первого раздела.

---

## Сборка

### 1. SwiftUI-витрина → `Syncgram.ipa`

Нужен macOS с Xcode (15+, iOS 16 SDK) и [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
brew install xcodegen
bash scripts/build-ipa.sh
# → Syncgram.ipa (unsigned, Payload/Syncgram.app)
```

Вручную:

```bash
xcodegen generate
open Syncgram.xcodeproj
```

`project.yml` — единственный источник истины: `Info.plist` генерируется XcodeGen (`SyncgramApp/Info.plist` создаётся при генерации, руками не править).

CI: `.github/workflows/build-ipa.yml` — на `macos-latest` ставит XcodeGen, собирает Release под `iphoneos` без подписи (`CODE_SIGNING_ALLOWED=NO`) и выкладывает артефакт **`Syncgram-unsigned-ipa`** (`Syncgram.ipa`).

> IPA без подписи не ставится на обычный iPhone напрямую. Подпишите его своим Apple ID через Sideloadly / AltStore, либо пересоберите из Xcode с Team. Для установки нужен профиль разработчика (бесплатный — 7 дней).

### 2. Форк Telegram-iOS (полноценный клиент)

Требования из `../Nicegram-iOS-master/versions.json`:

- macOS **27**, Xcode **27.1**, Bazel **9.2.0**
- приватные секреты сборки (`TELEGRAM_CODESIGNING_GIT_PASSWORD` и др.)
- сабмодуль `packages/nicegram-assistant-ios` (приватный Bitbucket; в текущей копии пуст) и остальные сабмодули (`git submodule update --init`)

Штатные точки входа репозитория (см. `Nicegram-iOS-master/CLAUDE.md` и `ci/`):

```bash
ci/generate-project.sh --no-open   # генерация Telegram/Telegram.xcodeproj без открытия Xcode
ci/verify-build.sh                 # сборка/проверка через Bazel
```

Штатный CI форка (`.github/workflows/beta.yml`, `master.yml`) рассчитан на их self-hosted/Bazel-инфраструктуру и приватные секреты — в публичном `macos-latest` форк целиком не соберётся.

### 3. Превью в браузере

Откройте `preview/index.html` (двойной клик или `python -m http.server 8765 --directory preview`). Никаких зависимостей: только `styles.css`, `app.js`, шрифты и иконки из `preview/assets/`.

Deep-links для QA-скриншотов:

```
index.html?tab=sync|settings|chats
         &accent=0..3        # periwinkle / mint / coral / amber
         &folder=0..3        # all / unread / groups / personal
         &chat=1..6          # открыть чат сразу
         &toast=info|success|error
```

---

## Инструменты (`tools/`)

| Файл | Назначение |
|---|---|
| `rebrand.py [--dry-run]` | переименование форка и конфигов, бэкапы в `backup/` |
| `theme_syncgram.py` | пересборка `nicegram-theme.txt` из `original-nicegram-theme.txt` в палитру Syncthekey |
| `make_syncgram_icons.py [--install-assets]` | генерация иконки 1024×1024 (4× суперсэмплинг, PIL) и раскладка по наборам форка |

Иконка: перламутрово-синий градиент `#7089FA → #566FEF`, белый бумажный самолётик, две синхро-стрелки по кольцу, мягкая тень. Копии: `brand/syncgram-icon-{1024,180,120}.png`, `assets/syncgram-icon-1024.png`, `preview/assets/icon-*.png`, `SyncgramApp/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`.

---

## Проверено / не проверено

- ✅ `rebrand.py` и `theme_syncgram.py` прогнаны по форку; проверено: в значениях строк не осталось `Nicegram`, в теме нет старых цветов (`cfab73`, `e96058`, `Nicegram`).
- ✅ Иконка сгенерирована и установлена во все наборы форка и витрины.
- ✅ Превью проверено в headless Chrome: `node --check` чистый, сценарии (поиск, папки, чат, отправка + авто-ответ, тосты с автоскрытием и лимитом 3, смена акцента, тумблеры, `Ping all`, count-up) прогнаны через CDP, скриншоты в `screenshots/` сняты с реального рендера.
- ✅ **`Syncgram.ipa` собран** в GitHub Actions на `macos-latest` (run [`50901643625`](https://github.com/avril-sudo/syncgram/actions/runs/50901643625), все шаги зелёные): XcodeGen → Xcode Release `iphoneos` (unsigned) → артефакт `Syncgram-unsigned-ipa`. Готовая сборка — в разделе [Releases](https://github.com/avril-sudo/syncgram/releases) и локально в `syncgram/Syncgram.ipa`.
- ⚠️ Форк Telegram-iOS **не компилировался**: нужны macOS 27 / Xcode 27.1 / Bazel 9.2.0, приватные секреты и сабмодуль `packages/nicegram-assistant-ios` (приватный Bitbucket, в этой копии пуст). Изменения в нём — текстовые (бренд, конфиги, тема, иконки), не проверенные сборкой.

## Структура

```
syncgram/
├── SyncgramApp/            SwiftUI-витрина (XcodeGen)
├── project.yml             проект XcodeGen
├── scripts/build-ipa.sh    сборка Syncgram.ipa на macOS
├── .github/workflows/      CI: build-ipa.yml
├── preview/                интерактивный HTML-прототип
├── screenshots/            QA-кадры превью
├── brand/                  иконки 1024/180/120
├── assets/                 иконка-мастер
├── tools/                  rebrand / theme / icons
├── backup/                 бэкапы оригиналов форка и иконок
└── original-nicegram-theme.txt
```
