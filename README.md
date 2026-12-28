# GeoGuide

An offline-capable location discovery application built with Flutter, enabling users to explore nearby places with customizable distance-radius filtering, in-app interactive maps, and external map app redirection.

> **Live Web Demo:** https://bangerashreejal-cs.github.io/geoguide-web/

## Features
* **Distance-Radius Filtering:** Discover nearby locations within a customizable radius.
* **In-App Interactive Map:** Displays places directly inside the app using `flutter_map`.
* **Saved Favorites:** Bookmark places for quick access and persistent local storage.
* **External Map Redirection:** Opens selected locations in an external map application for turn-by-turn navigation.
* **Offline Caching:** Saves location data locally so previously fetched places remain accessible without an internet connection.
* **User Recommendations (For You)** Recommends places based on the user's navigation history. Category preferences are determined by the frequency of navigation clicks, with a 0.65 weight assigned to category relevance and 0.35 to geographical proximity within the user's selected location radius.

## Dataset Coverage
* Currently populated with places across Mumbai suburban areas (so local GPS queries from outside this region will return no nearby results).

## Tech Stack
* **Framework:** Flutter
* **Language:** Dart
* **Mapping:** `flutter_map` & external map app redirection
* **Storage:** Local device caching

## Setup & Installation
Clone the repository, install dependencies, and run the app:

```bash
git clone https://github.com/bangerashreejal-cs/geoguide.git
cd geoguide
flutter pub get
flutter run
