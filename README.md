# Maps Application - Neuro App Internship Week 12 Task

## Overview
A production-ready, open-source Maps application built with Flutter using the **MVVM (Model-View-ViewModel)** architecture. This project was developed as part of the Neuro App Internship (Week 12).

## Features
- **Real-time User Location**: Visualized with a custom blue dot and shadow, tracking the user's movement.
- **Search & Places**: Integration with Nominatim API for searching locations and finding nearby amenities like restaurants, cafes, and ATMs.
- **Directions & Routing**: Dynamic route calculation using OSRM (Open Source Routing Machine).
- **Geofencing**: Ability to define geofence limits and receive notifications/alerts upon entry or exit.
- **Interactive Map**: Built using `flutter_map` with OpenStreetMap tiles.

## Project Structure (MVVM)
- **Models**: Data structures for Places, Geofences, and Routes.
- **Views**: UI components for Map, Places, Directions, and Geofencing.
- **ViewModels**: Business logic and state management using `Provider`.
- **Services**: API integrations for Nominatim, OSRM, and Geofencing.

## Technologies Used
- **Flutter & Dart**
- **flutter_map**: Map rendering.
- **Geolocator**: Real-time location tracking.
- **Nominatim API**: Geocoding and Place search.
- **OSRM API**: Routing services.
- **Provider**: State management.

## Getting Started
1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Run the app using `flutter run`.

---
*Developed for Neuro App Internship - Week 12*
