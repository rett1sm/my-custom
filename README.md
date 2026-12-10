# MyCustom

Личное iPhone-приложение для расписания, домашних заданий, оценок и заметок.

## Сборка

Проект написан на SwiftUI и генерируется через XcodeGen.

```sh
brew install xcodegen
xcodegen generate
open MyCustom.xcodeproj
```

GitHub Actions собирает unsigned IPA для физического iPhone при push в `main` или вручную через вкладку Actions. Готовый файл находится в Artifacts под именем `MyCustom-unsigned-IPA`.

IPA не подписан сертификатом Apple. Для установки используй совместимый sideloading-инструмент, например LiveContainer. Сборка и установка зависят от версии iOS и возможностей выбранного инструмента.
