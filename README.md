# Мой Кастом

Личное iPhone-приложение для расписания, домашних заданий, оценок и заметок.

## Сборка
Проект использует SwiftUI и XcodeGen. GitHub Actions автоматически собирает приложение для iOS Simulator при push в `main`.

1. Установи XcodeGen: `brew install xcodegen`
2. Выполни: `xcodegen generate`
3. Открой `MoiCustom.xcodeproj` в Xcode и запусти на симуляторе.

> Сборка в GitHub Actions создаёт артефакт для симулятора. Для установки на iPhone потребуется подпись приложения сертификатом Apple Developer и provisioning profile.
