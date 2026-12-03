# GeoGuide

An offline-capable location discovery mobile application built with Flutter, enabling users to explore nearby places with customizable distance-radius filtering, in-app interactive maps, and external map app redirection.

## Features
- **Distance-Radius Filtering:** Discover relevant locations within a selected radius.
- **In-App Interactive Map:** Displays places directly inside the app using `flutter_map`.
- **External Map Redirection:** Opens selected locations in an external map application for turn-by-turn navigation.
- **Offline Caching:** Saves location data locally so previously fetched places remain accessible without an internet connection.

## Tech Stack
- **Framework:** Flutter
- **Language:** Dart
- **Mapping:** `flutter_map` & external map app redirection
- **Storage:** Local device caching

## Setup & Installation
Clone the repository, install dependencies, and run the app:

```bash
git clone https://github.com/bangerashreejal-cs/geoguide.git
cd geoguide
flutter pub get
flutter run
```
