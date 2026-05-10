# CEB Power Tracker

A Flutter app for checking Sri Lanka CEB power cut schedules by district and area. It uses a public backend to fetch schedule data, stores the selected location locally, caches the latest schedule for offline fallback, and schedules local notifications for upcoming cuts.

## Overview

CEB Power Tracker is a lightweight schedule companion built for quick access to the current and next day power cut plan. After choosing a district and area, the app will:

- fetch the latest schedule from the backend
- show today's and tomorrow's cuts
- highlight an active power cut when one is in progress
- keep the last selected location on the device
- fall back to cached data when the API is unavailable
- send local alerts before upcoming cuts

## Backend

- API repository: [https://github.com/RCHKaushalya/ceb_api](https://github.com/RCHKaushalya/ceb_api)
- Hosted API: [https://ceb-api.onrender.com](https://ceb-api.onrender.com)

The app currently calls these endpoints:

- `GET /districts` - list available districts
- `GET /areas?district=...` - list areas for a district
- `GET /schedule?district=...&area=...` - power cut schedule for a selected area

## Features

- District and area selection screen
- Live schedule view for today and tomorrow
- Active cut banner when power is currently out
- Pull-to-refresh support
- Offline cache fallback
- Local notifications 15 minutes before upcoming cuts
- Material 3 UI with light and dark themes

## Tech Stack

- Flutter
- Provider for state management
- HTTP for API requests
- Shared Preferences for local storage
- Flutter Local Notifications for alerts
- Timezone for notification scheduling

## Project Structure

- `lib/main.dart` - app bootstrap and theme setup
- `lib/providers/` - schedule state and business logic
- `lib/screens/` - home and settings screens
- `lib/services/` - API, cache, and notification services
- `lib/models/` - schedule data model
- `lib/widgets/` - reusable UI components

## Getting Started

### Prerequisites

- Flutter SDK 3.0+ recommended
- Android Studio, Xcode, or VS Code with Flutter tooling
- A device or emulator/simulator

### Install Dependencies

```bash
flutter pub get
```

### Run the App

```bash
flutter run
```

If you want to build a release APK:

```bash
flutter build apk --release
```

## How It Works

1. The app starts by loading your saved district and area from local storage.
2. If a location is already saved, it fetches the latest schedule from the backend.
3. If the request fails, the app shows cached data when available.
4. Upcoming cuts are scheduled as local notifications 15 minutes in advance.

## Notes

- The backend URL is configured in `lib/services/api_service.dart`.
- The app is designed to work best with the hosted API at `https://ceb-api.onrender.com`.
- If you change the backend, update the base URL in the API service.
