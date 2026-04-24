# Project Architecture & Map Usage

Based on the codebase analysis, here is the architectural structure of the project as well as the details about where map UI features are used.

## 🏗️ Project Structure

The project is a Flutter application. It uses `provider` for state management, `dio` (and `http`) for network requests, and `go_router` for app navigation. The codebase is organized inside the `lib/` folder using a **feature-based architecture**, supported by a `core/` module that handles shared functionality.

```text
lib/
├── core/                       # Shared functionalities across the app
│   ├── models/                 # Data classes (e.g., project_model.dart, user_model.dart)
│   ├── network/                # Dio client config and API endpoint definitions 
│   ├── providers/              # Global state management providers (Auth, Labor, Project)
│   ├── repositories/           # Data access layers (e.g., supplier_repository.dart)
│   ├── services/               # API wrappers & business logic (AuthService, ProjectService)
│   └── widgets/                # Reusable UI components (AppTopBar, ResponsiveLayout)
│
├── features/                   # Independent feature modules
│   ├── auth/                   # Authentication flows (Login, Forgot Password, Signups for Firm/Individual/Labour Contractor)
│   ├── hive_services/          # Hive services listing and categorization (hive_service_card.dart)
│   ├── home/                   # Dashboards specific to user roles (Firm, Individual, Labour Contractor), sidebars, and banners
│   ├── kallisto_hub/           # Kallisto Hub marketplace module (Cart, Orders, BOQ details, Product details)
│   ├── portfolio/              # Screens for managing and adding portfolio projects
│   ├── profile/                # User profile viewing and editing screens
│   └── projects/               # Project creation, editing, logging, and listing screens
│
└── main.dart                   # Application entry point, GoRouter configuration, App wiring
```

### Other Top-Level Directories:
- **`assets/images/` & `assets/images/icons/`**: Contains local SVGs, PNGs, and visual assets used throughout the app.
- **`android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/`**: Platform-specific builder definitions and configurations.

---

## 🗺️ Pages Using Maps

An audit of the feature screens reveals that the application uses mocked user interface elements to represent "Service Area Maps". Currently, there are no live map SDK implementations (such as `google_maps_flutter` or `flutter_map`) present in the `pubspec.yaml` dependencies.

The UI components utilizing these visual map interfaces are located here:

### 1. User Profile Setup / View
**Path Engine:** `lib/features/profile/screens/profile_screen.dart`
* **Details:** This screen leverages a private `_buildMapPreview()` widget. It provides an "Interactive map visualization" placeholder used to visually exhibit:
  1. The user's **Business Location** (for visitors checking firm profiles).
  2. The user's **Address Details** (allowing one to preview the geographical areas they service).

### 2. User Profile Edit Mode
**Path Engine:** `lib/features/profile/screens/edit_profile_screen.dart`
* **Details:** This screen leverages a private `_buildMapPlaceholder()` widget. It displays a "Service Area Map Preview", acting as the interaction point for the user to select and refine their target coverage footprint to be saved on their account.

> **Note to Developers:** Once live maps are to be integrated, you will need to add a respective map SDK to `pubspec.yaml`, wrap the application in necessary API keys (for iOS/Android), and replace the currently mocked `_buildMapPreview()` and `_buildMapPlaceholder()` widgets with actual interactive map instances that feed on coordinate state parameters.
