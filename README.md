# Reflect: AI Journal

A private AI journal with mood intelligence for iOS 26+.

## What It Does

Write freely in a calming journal. On-device AI analyzes each entry to extract mood, emotions, themes, gratitude, and concerns, then generates a personalized reflection prompt. Track mood trends over time with the Insights tab.

## Features

- **Free-form journaling** — write without structure
- **AI mood analysis** — mood, emotions, themes, gratitude, concerns
- **Reflection prompts** — personalized follow-up questions
- **Mood trends** — visual mood chart and weekly summaries
- **100% private** — all AI runs on-device via Apple Intelligence
- **SwiftData** — local storage, no cloud

## Requirements

- iOS 26.0+
- Apple Intelligence (iPhone 16 or later)

## Build

```bash
xcodegen generate
xcodebuild -project Reflect.xcodeproj -scheme Reflect -sdk iphoneos build
```

## Privacy

No data collection. No network connections. No accounts. Everything stays on your device.
