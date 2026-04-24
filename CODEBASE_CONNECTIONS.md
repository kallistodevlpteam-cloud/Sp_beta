# Kallisto — Codebase Connection Map

> **Purpose**: This file maps every inter-file connection in the project — imports, provider watches, button/tap navigations, API calls, and route bindings. Use this as the single source of truth when tracing how any screen, widget, or service links to another.

---

## Table of Contents

1. [Route Map (GoRouter)](#1-route-map-gorouter)
2. [Provider / State Management](#2-provider--state-management)
3. [Service & Repository Layer](#3-service--repository-layer)
4. [Screen-by-Screen Connections](#4-screen-by-screen-connections)
   - [Auth Screens](#auth-screens)
   - [Home Screens](#home-screens)
   - [Projects](#projects)
   - [Portfolio](#portfolio)
   - [Profile](#profile)
   - [Kallisto Hub](#kallisto-hub)
   - [Hive Services](#hive-services)
   - [Admin](#admin)
   - [Labors (Contractor)](#labors-contractor)
   - [Placeholder Screens](#placeholder-screens)
5. [Widget Dependency Tree](#5-widget-dependency-tree)
6. [Firebase Data Layer](#6-firebase-data-layer)
7. [Navigation Flow Diagrams](#7-navigation-flow-diagrams)
8. [Data Passing Between Routes](#8-data-passing-between-routes)
9. [Known Issues & Bugs](#9-known-issues--bugs)

---

## 1. Route Map (GoRouter)

**Defined in**: `lib/main.dart`

| Route Path | Screen File | Entry Trigger |
|---|---|---|
| `/` | `lib/features/auth/screens/auth_wrapper_screen.dart` | App launch — auto-detects Firebase Auth session |
| `/login` | `lib/features/auth/screens/login_screen.dart` | App launch (no session) / logout |
| `/signup` | `lib/features/auth/screens/signup_screen.dart` | "Sign up" link on LoginScreen |
| `/signup-selection` | `lib/features/auth/screens/signup_selection_screen.dart` | Continue button on SignupScreen |
| `/individual-basic-details` | `lib/features/auth/screens/individual_signup/basic_details_screen.dart` | Individual card tap on SignupSelectionScreen |
| `/firm-basic-details` | `lib/features/auth/screens/firm_signup/basic_details_screen.dart` | Firm card tap on SignupSelectionScreen |
| `/labour-contractor-basic-details` | `lib/features/auth/screens/labour_contractor_signup/basic_details_screen.dart` | Contractor card tap on SignupSelectionScreen |
| `/forgot-password` | `lib/features/auth/screens/forgot_password_screen.dart` | "Forgot Password?" link on LoginScreen |
| `/reset-password` | `lib/features/auth/screens/set_new_password_screen.dart` | Submit on ForgotPasswordScreen |
| `/individual-home` | `lib/features/home/screens/individual_home_screen.dart` | Login/signup success (role=INDIVIDUAL) |
| `/firm-home` | `lib/features/home/screens/firm_home_screen.dart` | Login/signup success (role=FIRM) |
| `/labour-contractor-home` | `lib/features/home/screens/labour_contractor_home_screen.dart` | Login/signup success (role=LABOUR_CONTRACTOR) |
| `/hive-services` | `lib/features/hive_services/screens/hive_services_screen.dart` | "See all" on HiveServicesSection |
| `/hands` | `lib/features/home/screens/hands_screen.dart` | AppDrawer / LabourContractorDrawer "Hands" item |
| `/finance` | `lib/features/home/screens/finance_screen.dart` | AppDrawer / LabourContractorDrawer "Finance" item |
| `/notifications` | `lib/features/home/screens/notifications_screen.dart` | AppTopBar notification bell tap |
| `/profile` | `lib/features/profile/screens/profile_screen.dart` | AppTopBar profile menu → "My Profile" |
| `/edit-profile` | `lib/features/profile/screens/edit_profile_screen.dart` | Edit button on ProfileScreen |
| `/projects` | `lib/features/projects/screens/projects_screen.dart` | AppDrawer "Projects" item |
| `/project-details/:id` | `lib/features/projects/screens/project_details_screen.dart` | ProjectCard tap (passes `extra: project`) |
| `/project-details` | `lib/features/projects/screens/project_details_screen.dart` | Legacy route (no id) |
| `/create-project` | `lib/features/projects/screens/create_project_screen.dart` | Create button on ProjectsScreen / PortfolioScreen |
| `/edit-project/:id` | `lib/features/projects/screens/edit_project_screen.dart` | Edit button on ProjectDetailsScreen (passes `extra: project`) |
| `/edit-project` | `lib/features/projects/screens/edit_project_screen.dart` | Legacy route (no id) |
| `/labors` | `lib/features/home/screens/labors_screen.dart` | LabourContractorDrawer "Labors" item |
| `/labor-detail` | `lib/features/home/screens/labor_detail_screen.dart` | LaborCard tap (passes `extra: labor.toMap()`) |
| `/portfolio` | `lib/features/portfolio/screens/portfolio_screen.dart` | AppDrawer "Portfolio" item |
| `/portfolio-detail` | `lib/features/portfolio/screens/portfolio_project_detail_screen.dart` | PortfolioProjectCard tap (passes `extra: project`) |
| `/create-portfolio-project` | `lib/features/portfolio/screens/add_portfolio_project_screen.dart` | FAB on PortfolioScreen (currently **unused** — PortfolioScreen navigates to `/create-project` instead) |
| `/edit-portfolio-project` | `lib/features/portfolio/screens/edit_portfolio_project_screen.dart` | Edit button (passes `extra: PortfolioProject`) — currently **unused** |
| `/kallisto-hub` | `lib/features/kallisto_hub/screens/kallisto_hub_screen.dart` | AppDrawer "Kallisto Hub" item |
| `/admin-hub` | `lib/features/kallisto_hub/screens/admin_kallisto_hub_screen.dart` | Admin navigation |
| `/cart` | `lib/features/kallisto_hub/screens/cart_screen.dart` | Cart icon on KallistoHubScreen |
| `/product-detail` | `lib/features/kallisto_hub/screens/product_detail_screen.dart` | ProductCard tap (passes `extra: product`) |
| `/order-placement` | `lib/features/kallisto_hub/screens/order_placement_screen.dart` | Order button on ProductDetailScreen |
| `/boq-detail` | `lib/features/kallisto_hub/screens/boq_detail_screen.dart` | BOQCard tap (passes `extra: boq`) |

---

## 2. Provider / State Management

**Registered in**: `lib/main.dart` (MultiProvider block)

All stream-based providers use **Firebase Firestore** streams (no REST API). Streams are started/stopped via `FirebaseAuth.authStateChanges()` in `_KallistoAppState.initState()`.

### AuthProvider
- **File**: `lib/core/providers/auth_provider.dart`
- **Backend**: Firebase Auth + Firestore (via `FirestoreService`)
- **Watched by**:
  - `lib/features/auth/screens/login_screen.dart` — calls `login()`, reads role for routing
  - `lib/features/auth/screens/auth_wrapper_screen.dart` — calls `fetchProfile()`, reads role for routing
  - `lib/features/home/screens/individual_home_screen.dart` — reads `user.fullName`, `profileData`
  - `lib/features/home/screens/firm_home_screen.dart` — reads user data
  - `lib/features/portfolio/screens/portfolio_screen.dart` — reads `user.role`, `user.fullName`, `user.email`, `user.avatarUrl`
  - `lib/features/profile/screens/profile_screen.dart` — reads full profile data, calls `fetchProfile()`
  - `lib/features/profile/screens/edit_profile_screen.dart` — calls `updateProfile()`
  - `lib/core/widgets/app_top_bar.dart` — reads `user`, `profileData`, calls `logout()`

### ProjectProvider
- **File**: `lib/core/providers/project_provider.dart`
- **Backend**: Firestore (via `FirestoreService.projectsStream()`)
- **Watched by**:
  - `lib/features/projects/screens/projects_screen.dart` — reads `projects` list
  - `lib/features/portfolio/screens/portfolio_screen.dart` — reads `projects` list (**see Bug #1**)
  - `lib/features/home/screens/individual_home_screen.dart` — reads `projects` for dashboard cards
  - `lib/features/home/screens/firm_home_screen.dart` — reads `projects` for dashboard cards
  - `lib/features/projects/widgets/add_project_form.dart` — calls `addProject()` / `updateProject()`

### LaborProvider
- **File**: `lib/core/providers/labor_provider.dart`
- **Backend**: Firestore (via `FirestoreService.laborsStream()`)
- **Watched by**:
  - `lib/features/home/screens/labors_screen.dart` — reads `labors` list
  - `lib/features/home/screens/labour_contractor_home_screen.dart` — reads `labors` for dashboard

### PortfolioProvider
- **File**: `lib/features/portfolio/providers/portfolio_provider.dart`
- **Backend**: Firestore (via `FirestoreService.portfolioStream()`)
- **Watched by**:
  - `lib/features/portfolio/screens/add_portfolio_project_screen.dart` — calls `addProject()`
  - `lib/features/portfolio/screens/edit_portfolio_project_screen.dart` — calls `updateProject()`
- **Note**: **NOT currently watched by PortfolioScreen** — see Bug #1

### HubProvider
- **File**: `lib/features/kallisto_hub/providers/hub_provider.dart`
- **Backend**: Firestore (via `FirestoreService.ordersStream()`)
- **Watched by**:
  - `lib/features/kallisto_hub/screens/kallisto_hub_screen.dart` — cart count, orders
  - `lib/features/kallisto_hub/screens/cart_screen.dart` — cart items
  - `lib/features/kallisto_hub/screens/order_placement_screen.dart` — calls `addOrder()`

### SupplierProvider
- **File**: `lib/features/kallisto_hub/providers/supplier_provider.dart`
- **Backend**: Firestore (via `FirestoreService.suppliersStream()`)
- **Watched by**:
  - `lib/features/kallisto_hub/screens/admin_kallisto_hub_screen.dart` — reads `suppliers` list

---

## 3. Service & Repository Layer

**Architecture has migrated from REST API → direct Firestore.**

```
Screen / Provider
    │
    ▼
Provider (e.g. ProjectProvider)
    │
    ▼
FirestoreService (static methods)   ← lib/core/firebase/firestore_service.dart
    │
    ▼
Cloud Firestore (kallisto-db)       ← Firebase project
    │
StorageService                      ← lib/core/firebase/storage_service.dart
    │
    ▼
Firebase Storage (avatars, project images, labor photos)
```

### `lib/core/firebase/firestore_service.dart`
- **Imports**: `cloud_firestore`, `firebase_auth`, `Labor`, `PortfolioProject`, `Supplier`, `Project`, `HubOrder`
- **Collections**:
  - `users/{uid}` — top-level user registry
  - `users/{uid}/profiles/{role}` — extended role-specific profile data
  - `users/{uid}/labors/{laborId}` — workforce inventory
  - `users/{uid}/projects/{projectId}` — project records
  - `users/{uid}/portfolio_projects/{projectId}` — portfolio projects
  - `users/{uid}/orders/{orderId}` — marketplace orders
  - `suppliers/{supplierId}` — admin-managed vendor registry (top-level)
- **Used by**: All providers (ProjectProvider, LaborProvider, PortfolioProvider, HubProvider, SupplierProvider, AuthProvider)

### `lib/core/firebase/storage_service.dart`
- **Imports**: `firebase_storage`, `firebase_auth`, `image_picker`
- **Upload Paths**:
  - `profiles/{uid}/avatar.jpg` — user profile photo
  - `labors/{uid}/{laborId}/photo.jpg` — labor worker photo
  - `projects/{uid}/{projectId}/images/{filename}` — project images
- **Used by**: `edit_profile_screen.dart`, `add_labor_screen.dart`, `add_project_form.dart`

### Legacy Network Layer (still present but **unused**)
- `lib/core/network/api_client.dart` — Dio-based REST client
- `lib/core/network/api_endpoints.dart` — endpoint constants
- `lib/core/services/auth_service.dart` — REST auth calls
- `lib/core/services/project_service.dart` — REST project calls
- `lib/core/repositories/supplier_repository.dart` — REST supplier calls

---

## 4. Screen-by-Screen Connections

---

### Auth Screens

#### `lib/features/auth/screens/auth_wrapper_screen.dart`
> **Entry point** — route `/`. Checks Firebase Auth session and redirects.

| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `firebase_auth`, `lib/core/providers/auth_provider.dart` | — |
| **provider call** | `AuthProvider.fetchProfile()` | After auth session confirmed |
| **navigate** → `/login` | `login_screen.dart` | No active Firebase session |
| **navigate** → `/firm-home` | `firm_home_screen.dart` | Session exists + role == `FIRM` or `sp_organisation` |
| **navigate** → `/labour-contractor-home` | `labour_contractor_home_screen.dart` | Session exists + role == `LABOUR_CONTRACTOR` or `sp_contractor` |
| **navigate** → `/individual-home` | `individual_home_screen.dart` | Session exists + any other role |

---

#### `lib/features/auth/screens/login_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **import** | `lib/features/auth/widgets/auth_text_field.dart` | — |
| **import** | `lib/features/auth/widgets/social_login_buttons.dart` | — |
| **import** | `lib/features/auth/widgets/auth_right_panel.dart` | — |
| **import** | `lib/features/auth/widgets/login_loading_overlay.dart` | — |
| **navigate** → `/forgot-password` | `forgot_password_screen.dart` | "Forgot Password?" link tap |
| **navigate** → `/signup` | `signup_screen.dart` | "Sign up" link tap |
| **navigate** → `/firm-home` | `firm_home_screen.dart` | Login success + role == `FIRM` or `sp_organisation` |
| **navigate** → `/labour-contractor-home` | `labour_contractor_home_screen.dart` | Login success + role == `LABOUR_CONTRACTOR` or `sp_contractor` |
| **navigate** → `/individual-home` | `individual_home_screen.dart` | Login success + any other role |
| **provider call** | `AuthProvider.login()` | Login button tap |

---

#### `lib/features/auth/screens/signup_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/auth/widgets/auth_text_field.dart` | — |
| **import** | `lib/features/auth/widgets/auth_right_panel.dart` | — |
| **navigate** → `/signup-selection` | `signup_selection_screen.dart` | Continue button tap (passes `extra: {email, password, fullName, contactNumber}`) |
| **navigate** ← back | `login_screen.dart` | "Log in" link → `context.pop()` |

---

#### `lib/features/auth/screens/signup_selection_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/widgets/animated_action_button.dart` | — |
| **navigate** → `/individual-basic-details` | `individual_signup/basic_details_screen.dart` | Individual card tap (passes `extra: data + role='INDIVIDUAL'`) |
| **navigate** → `/firm-basic-details` | `firm_signup/basic_details_screen.dart` | Firm card tap (passes `extra: data + role='FIRM'`) |
| **navigate** → `/labour-contractor-basic-details` | `labour_contractor_signup/basic_details_screen.dart` | Contractor card tap (passes `extra: data + role='LABOUR_CONTRACTOR'`) |
| **navigate** ← back | `signup_screen.dart` | Back button → `context.pop()` |

---

#### `lib/features/auth/screens/firm_signup/basic_details_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **import** | `lib/features/auth/widgets/auth_text_field.dart` | — |
| **provider call** | `AuthProvider.registerAndOnboard()` | Submit button tap |
| **navigate** → `/firm-home` | `firm_home_screen.dart` | Registration success |
| **navigate** ← back | `signup_selection_screen.dart` | Back button → `context.pop()` |

---

#### `lib/features/auth/screens/individual_signup/basic_details_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **provider call** | `AuthProvider.registerAndOnboard()` | Submit button tap |
| **navigate** → `/individual-home` | `individual_home_screen.dart` | Registration success |

---

#### `lib/features/auth/screens/labour_contractor_signup/basic_details_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **provider call** | `AuthProvider.registerAndOnboard()` | Submit button tap |
| **navigate** → `/labour-contractor-home` | `labour_contractor_home_screen.dart` | Registration success |

---

#### `lib/features/auth/screens/forgot_password_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **navigate** → `/login` | `login_screen.dart` | Back button / "Back to Login" link |
| **navigate** → `/reset-password` | `set_new_password_screen.dart` | Submit button |

---

#### `lib/features/auth/screens/set_new_password_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **navigate** → `/login` | `login_screen.dart` | Success or "Back to Login" link |

---

### Home Screens

#### `lib/features/home/screens/individual_home_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **import** | `lib/core/providers/project_provider.dart` | — |
| **import** | `lib/core/widgets/responsive_layout.dart` | — |
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **import** | `lib/features/home/widgets/home_header.dart` | — |
| **import** | `lib/features/home/widgets/search_bar.dart` | — |
| **import** | `lib/features/home/widgets/hive_services.dart` | — |
| **import** | `lib/features/home/widgets/project_card.dart` | — |
| **import** | `lib/features/home/widgets/action_required_card.dart` | — |
| **import** | `lib/features/home/widgets/recent_activity_item.dart` | — |
| **provider watch** | `AuthProvider` (user.fullName) | — |
| **provider watch** | `ProjectProvider` (projects list for dashboard) | — |
| **navigate** → `/projects` | `projects_screen.dart` | "See all Projects" link |
| **navigate** → dynamic links | Various routes | Quick-action link taps (e.g. `/projects`, `/portfolio`) |
| **navigate** (via drawer) | See `RoleDrawer` / `AppDrawer` connections | Drawer item tap |

---

#### `lib/features/home/screens/firm_home_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **import** | `lib/core/providers/project_provider.dart` | — |
| **import** | `lib/core/widgets/responsive_layout.dart` | — |
| **provider watch** | `AuthProvider`, `ProjectProvider` | — |
| **navigate** → `/projects` | `projects_screen.dart` | "See all" link |
| **navigate** → dynamic links | Various routes | Quick-action link taps |
| **navigate** (via drawer) | See `RoleDrawer` / `AppDrawer` connections | Drawer item tap |

---

#### `lib/features/home/screens/labour_contractor_home_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **import** | `lib/core/providers/labor_provider.dart` | — |
| **import** | `lib/core/widgets/responsive_layout.dart` | — |
| **provider watch** | `LaborProvider` (labors list for dashboard) | — |
| **navigate** → `/labors` | `labors_screen.dart` | "Manage Labors" / quick link taps |
| **navigate** → `/labor-detail` | `labor_detail_screen.dart` | LaborCard tap (passes `extra: labor.toMap()`) |
| **navigate** → dynamic links | Various routes (e.g. `/hands`, `/finance`) | Quick-action link taps |
| **navigate** (via drawer) | See `RoleDrawer` / `LabourContractorDrawer` connections | Drawer item tap |

---

### Drawer Widgets (Navigation Hubs)

#### `lib/features/home/widgets/role_drawer.dart`
> **Abstraction layer** — returns the correct drawer based on the user's role.
> **Used by**: IndividualHomeScreen, FirmHomeScreen, LabourContractorHomeScreen, ProjectsScreen, PortfolioScreen, HandsScreen, FinanceScreen, NotificationsScreen

| Method | Behavior |
|---|---|
| `RoleDrawer.of(context, activeItem: 'X')` | Returns `LabourContractorDrawer` for contractor roles, `AppDrawer` for everyone else |
| `RoleDrawer.sidebar(context, activeItem: 'X')` | Same as above but in sidebar mode for desktop |

**Imports**: `AuthProvider`, `AppDrawer`, `LabourContractorDrawer`

---

#### `lib/features/home/widgets/app_drawer.dart`
> Used by: Individual, Firm roles (via RoleDrawer)

| Drawer Item | Route | Target Screen File | Status |
|---|---|---|---|
| Home | `homeRoute` (dynamic) | `individual_home_screen.dart` or `firm_home_screen.dart` | ✅ Wired |
| Hands | `/hands` | `hands_screen.dart` | ✅ Wired |
| Kallisto Hub | `/kallisto-hub` | `kallisto_hub_screen.dart` | ✅ Wired |
| Projects | `/projects` | `projects_screen.dart` | ✅ Wired |
| Finance | `/finance` | `finance_screen.dart` | ✅ Wired |
| Portfolio | `/portfolio` | `portfolio_screen.dart` | ✅ Wired |
| Tech Support | — | — | ❌ Placeholder — no route wired |
| Settings | — | — | ❌ Placeholder — no route wired |

---

#### `lib/features/home/widgets/labour_contractor_drawer.dart`
> Used by: LabourContractor role (via RoleDrawer)

| Drawer Item | Route | Target Screen File | Status |
|---|---|---|---|
| Home | `homeRoute` (dynamic) | `labour_contractor_home_screen.dart` | ✅ Wired |
| Hands | `/hands` | `hands_screen.dart` | ✅ Wired |
| Finance | `/finance` | `finance_screen.dart` | ✅ Wired |
| Labors | `/labors` | `labors_screen.dart` | ✅ Wired |
| Support | — | — | ❌ Placeholder — no route wired |
| Settings | — | — | ❌ Placeholder — no route wired |

> **Note**: `Kallisto Hub` (`/contractor-hub`), `Projects`, and `Portfolio` items have been **removed** from the contractor drawer.

---

### Projects

#### `lib/features/projects/screens/projects_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/project_provider.dart` | — |
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **import** | `lib/core/widgets/app_top_bar.dart` | — |
| **import** | `lib/features/projects/widgets/add_project_dialog.dart` | — |
| **provider watch** | `ProjectProvider` (projects list) | — |
| **navigate** → `/create-project` | `create_project_screen.dart` | Create Project button (mobile) |
| **dialog open** | `AddProjectDialog` | Create Project button (desktop) |
| **navigate** → `/project-details/${project.id}` | `project_details_screen.dart` | ProjectCard tap (passes `extra: project`) |
| **navigate** (via drawer) | RoleDrawer items | Drawer item tap |

---

#### `lib/features/projects/screens/project_details_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/project_provider.dart` | — |
| **import** | `lib/features/projects/widgets/edit_project_dialog.dart` | — |
| **receives** | `Project?` object | From route `extra` |
| **navigate** → `/edit-project/${project.id}` | `edit_project_screen.dart` | Edit menu item (mobile) — passes `extra: project` |
| **dialog open** | `EditProjectDialog(project: project)` | Edit menu item (desktop) — passes `project` |
| **navigate** ← back | previous screen | Back button |

---

#### `lib/features/projects/screens/create_project_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/projects/widgets/add_project_form.dart` | — |
| **widget** | `AddProjectForm(isEdit: false)` | Form submission calls `ProjectProvider.addProject()` |
| **navigate** ← back | `projects_screen.dart` | Success / Back button |

---

#### `lib/features/projects/screens/edit_project_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/projects/widgets/add_project_form.dart` | — |
| **receives** | `Project?` object | From route `extra` or constructor |
| **widget** | `AddProjectForm(isEdit: true, project: project)` | Form submission calls `ProjectProvider.updateProject()` |
| **navigate** ← back | previous screen | Success / Back button |

---

#### `lib/features/projects/widgets/add_project_form.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/project_provider.dart` | — |
| **import** | `lib/core/models/project_model.dart` | — |
| **accepts** | `Project? project`, `bool isEdit`, `bool isDialog` | Constructor params |
| **provider call** | `ProjectProvider.addProject()` | Submit when `isEdit == false` |
| **provider call** | `ProjectProvider.updateProject(id, data)` | Submit when `isEdit == true` |

---

#### `lib/features/projects/widgets/add_project_dialog.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/projects/widgets/add_project_form.dart` | — |
| **widget** | `AddProjectForm(isDialog: true)` | Displays creation form in dialog |

---

#### `lib/features/projects/widgets/edit_project_dialog.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/projects/widgets/add_project_form.dart` | — |
| **import** | `lib/core/models/project_model.dart` | — |
| **accepts** | `Project? project` | Constructor param |
| **widget** | `AddProjectForm(isDialog: true, isEdit: true, project: project)` | Displays edit form in dialog with pre-populated data |

---

### Portfolio

#### `lib/features/portfolio/screens/portfolio_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **import** | `lib/core/providers/project_provider.dart` | — |
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **import** | `lib/core/widgets/animated_action_button.dart` | — |
| **provider watch** | `ProjectProvider` (projects list) | ⚠️ Uses ProjectProvider — see Known Issues |
| **provider watch** | `AuthProvider` (user.role, user.fullName, user.email) | — |
| **navigate** → `/create-project` | `create_project_screen.dart` | FAB / Add Project button |
| **navigate** → `/project-details/${project.id}` | `project_details_screen.dart` | ProjectCard tap |
| **navigate** → `/edit-project/${project.id}` | `edit_project_screen.dart` | Edit button (passes `extra: project`) |
| **navigate** (via drawer) | RoleDrawer items | Drawer item tap |

---

#### `lib/features/portfolio/screens/portfolio_project_detail_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **receives** | `PortfolioProject` object | From route extra |
| **navigate** → `/portfolio-detail` | self (another project) | Related project tap (passes `extra: project`) |

---

#### `lib/features/portfolio/screens/add_portfolio_project_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/portfolio/providers/portfolio_provider.dart` | — |
| **provider call** | `PortfolioProvider.addProject()` | Submit button tap |
| **navigate** ← back | `portfolio_screen.dart` | Success / Back |

---

#### `lib/features/portfolio/screens/edit_portfolio_project_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/portfolio/providers/portfolio_provider.dart` | — |
| **receives** | `PortfolioProject` object | From route extra (required) |
| **provider call** | `PortfolioProvider.updateProject()` | Save button tap |
| **navigate** ← back | previous screen | Success / Back → `context.pop()` |

---

### Profile

#### `lib/features/profile/screens/profile_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **provider watch** | `AuthProvider` (user + profile data) | — |
| **provider call** | `AuthProvider.fetchProfile()` | `initState` (on screen load) |
| **navigate** → `/edit-profile` | `edit_profile_screen.dart` | Edit button tap |
| **navigate** ← back | previous screen | `Navigator.pop(context)` (back button) |

---

#### `lib/features/profile/screens/edit_profile_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/auth_provider.dart` | — |
| **import** | `lib/core/firebase/storage_service.dart` | — |
| **provider call** | `AuthProvider.updateProfile()` | Save button tap |
| **navigate** ← back | `profile_screen.dart` | Success / Back |

---

### Kallisto Hub

#### `lib/features/kallisto_hub/screens/kallisto_hub_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/kallisto_hub/providers/hub_provider.dart` | — |
| **import** | `lib/features/home/widgets/app_drawer.dart` | — |
| **import** | `lib/features/kallisto_hub/widgets/boq_list_view.dart` | — |
| **import** | `lib/features/kallisto_hub/widgets/orders_list_view.dart` | — |
| **provider watch** | `HubProvider` (cart count, orders) | — |
| **query param** | `tab` | URL e.g. `/kallisto-hub?tab=My Orders` |
| **navigate** → `/product-detail` | `product_detail_screen.dart` | ProductCard tap (passes `extra: product`) |
| **navigate** → `/boq-detail` | `boq_detail_screen.dart` | BOQCard tap (passes `extra: boq`) |
| **navigate** → `/cart` | `cart_screen.dart` | Cart icon tap |

---

#### `lib/features/kallisto_hub/screens/product_detail_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **receives** | product data (Map) | From route extra |
| **navigate** → `/order-placement` | `order_placement_screen.dart` | Order button tap (passes `extra: product`) |

---

#### `lib/features/kallisto_hub/screens/order_placement_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/kallisto_hub/providers/hub_provider.dart` | — |
| **receives** | product data (Map) | From route extra |
| **provider call** | `HubProvider.addOrder()` | Confirm order button |
| **navigate** → `/kallisto-hub?tab=My Orders` | `kallisto_hub_screen.dart` | "View Order" button |
| **navigate** → `/kallisto-hub` | `kallisto_hub_screen.dart` | "Go Home" button |

---

#### `lib/features/kallisto_hub/screens/cart_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/kallisto_hub/providers/hub_provider.dart` | — |
| **provider watch** | `HubProvider` (cartItems) | — |
| **navigate** → `/kallisto-hub` | `kallisto_hub_screen.dart` | "Continue Shopping" button |

---

#### `lib/features/kallisto_hub/screens/boq_detail_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **receives** | boq data (Map) | From route extra |
| **navigate** → `/kallisto-hub?tab=My Orders` | `kallisto_hub_screen.dart` | "View Order" button |
| **navigate** → `/kallisto-hub` | `kallisto_hub_screen.dart` | "Go Home" button |

---

#### `lib/features/kallisto_hub/widgets/boq_list_view.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **navigate** → `/boq-detail` | `boq_detail_screen.dart` | BOQ card tap (passes `extra: boq`) |

---

### Hive Services

#### `lib/features/hive_services/screens/hive_services_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/hive_services/widgets/category_chips.dart` | — |
| **import** | `lib/features/hive_services/widgets/hive_service_card.dart` | — |

#### `lib/features/home/widgets/hive_services.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **navigate** → `/hive-services` | `hive_services_screen.dart` | "See all" TextButton tap |

---

### Admin

#### `lib/features/kallisto_hub/screens/admin_kallisto_hub_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/kallisto_hub/providers/supplier_provider.dart` | — |
| **import** | `lib/features/home/widgets/admin_sidebar.dart` | — |
| **import** | `lib/features/kallisto_hub/widgets/add_supplier_dialog.dart` | — |
| **provider watch** | `SupplierProvider` (suppliers, status) | — |
| **provider call** | `SupplierProvider.fetchSuppliers()` | `initState` (on screen load) |
| **navigate** → supplier detail | `admin_supplier_detail_screen.dart` | Supplier row tap |

#### `lib/features/kallisto_hub/widgets/add_supplier_dialog.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/kallisto_hub/providers/supplier_provider.dart` | — |
| **provider call** | `SupplierProvider.addSupplier()` | Submit button inside dialog |

---

### Labors (Contractor)

#### `lib/features/home/screens/labors_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/labor_provider.dart` | — |
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **import** | `lib/features/home/screens/add_labor_screen.dart` | — |
| **provider watch** | `LaborProvider` (labors list) | — |
| **navigate** → `/labor-detail` | `labor_detail_screen.dart` | LaborCard tap (passes `extra: labor.toMap()`) |
| **dialog open** | `add_labor_screen.dart` | Add (+) button tap |

#### `lib/features/home/screens/labor_detail_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **receives** | labor data (Map) | From route extra |

#### `lib/features/home/screens/add_labor_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/core/providers/labor_provider.dart` | — |
| **import** | `lib/core/firebase/storage_service.dart` | — |
| **provider call** | `LaborProvider.addLabor()` | Submit button in dialog |

---

### Placeholder Screens

#### `lib/features/home/screens/hands_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **status** | Work-in-progress placeholder | Animated "WORK IN PROGRESS" UI |

#### `lib/features/home/screens/finance_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **status** | Coming-soon placeholder | Animated "COMING SOON" UI |

#### `lib/features/home/screens/notifications_screen.dart`
| Connection Type | Target | Trigger |
|---|---|---|
| **import** | `lib/features/home/widgets/role_drawer.dart` | — |
| **status** | Empty state with shimmer skeleton UI | Tabbed filter (All, Unread, Projects, System) |

---

## 5. Widget Dependency Tree

```
lib/main.dart
├── Firebase.initializeApp()
├── MultiProvider
│   ├── AuthProvider          ← lib/core/providers/auth_provider.dart
│   ├── LaborProvider         ← lib/core/providers/labor_provider.dart
│   ├── ProjectProvider       ← lib/core/providers/project_provider.dart
│   ├── PortfolioProvider     ← lib/features/portfolio/providers/portfolio_provider.dart
│   ├── HubProvider           ← lib/features/kallisto_hub/providers/hub_provider.dart
│   └── SupplierProvider      ← lib/features/kallisto_hub/providers/supplier_provider.dart
│
└── MaterialApp.router (GoRouter)
    │
    ├── / → AuthWrapperScreen (session check → redirect)
    │
    ├── /login → LoginScreen
    │   ├── AuthTextField
    │   ├── AuthRightPanel
    │   ├── SocialLoginButtons
    │   └── LoginLoadingOverlay
    │
    ├── /signup → SignupScreen
    │   ├── AuthTextField
    │   └── AuthRightPanel
    │
    ├── /signup-selection → SignupSelectionScreen
    │   ├── AnimatedActionButton
    │   └── SelectionCard ×3
    │
    ├── /individual-home → IndividualHomeScreen
    │   ├── ResponsiveLayout
    │   ├── RoleDrawer → AppDrawer
    │   ├── AppTopBar ← AnimatedNotificationBell, AnimatedAvatar
    │   ├── HomeHeader
    │   ├── HomeSearchBar
    │   ├── HiveServicesSection
    │   │   └── HiveServiceCard ×N
    │   ├── ProjectCard ×N (live from ProjectProvider)
    │   ├── ActionRequiredCard
    │   └── RecentActivityItem
    │
    ├── /firm-home → FirmHomeScreen
    │   ├── RoleDrawer → AppDrawer
    │   ├── FirmHomeHeader
    │   └── ProjectCard ×N (live from ProjectProvider)
    │
    ├── /labour-contractor-home → LabourContractorHomeScreen
    │   ├── RoleDrawer → LabourContractorDrawer
    │   └── LaborCard ×N (live from LaborProvider)
    │
    ├── /hands → HandsScreen (WIP placeholder)
    │   └── RoleDrawer
    │
    ├── /finance → FinanceScreen (Coming Soon placeholder)
    │   └── RoleDrawer
    │
    ├── /notifications → NotificationsScreen
    │   └── RoleDrawer
    │
    ├── /projects → ProjectsScreen
    │   ├── RoleDrawer → AppDrawer or LabourContractorDrawer
    │   ├── AppTopBar
    │   ├── AddProjectDialog (desktop)
    │   └── ProjectCard ×N
    │
    ├── /project-details/:id → ProjectDetailsScreen
    │   └── EditProjectDialog (desktop edit)
    │
    ├── /create-project → CreateProjectScreen
    │   └── AddProjectForm
    │
    ├── /edit-project/:id → EditProjectScreen
    │   └── AddProjectForm (isEdit=true, project=project)
    │
    ├── /portfolio → PortfolioScreen
    │   ├── RoleDrawer
    │   ├── AnimatedActionButton (FAB)
    │   └── ProjectCard ×N (live from ProjectProvider)
    │
    ├── /portfolio-detail → PortfolioProjectDetailScreen
    │
    ├── /create-portfolio-project → AddPortfolioProjectScreen
    │
    ├── /edit-portfolio-project → EditPortfolioProjectScreen
    │
    ├── /kallisto-hub → KallistoHubScreen
    │   ├── AppDrawer
    │   ├── TabView [Products | BOQ Manager | My Orders]
    │   ├── ProductCard ×N
    │   ├── BOQListView → BOQCard ×N
    │   └── OrdersListView → OrderCard ×N
    │
    ├── /labors → LaborsScreen
    │   ├── RoleDrawer → LabourContractorDrawer
    │   └── LaborCard ×N
    │
    └── /admin-hub → AdminKallistoHubScreen
        ├── AdminSidebar
        └── SupplierTable (paginated)
```

---

## 6. Firebase Data Layer

**Project**: `kallisto-db`

### Firestore Collections

| Collection Path | Used By | CRUD |
|---|---|---|
| `users/{uid}` | AuthProvider, FirestoreService | Read / Upsert |
| `users/{uid}/profiles/{role}` | AuthProvider (fetchProfile, saveProfile) | Read / Upsert |
| `users/{uid}/projects/{id}` | ProjectProvider → FirestoreService | Stream / Add / Update / Delete |
| `users/{uid}/portfolio_projects/{id}` | PortfolioProvider → FirestoreService | Stream / Add / Update / Delete |
| `users/{uid}/labors/{id}` | LaborProvider → FirestoreService | Stream / Add / Update / Delete |
| `users/{uid}/orders/{id}` | HubProvider → FirestoreService | Stream / Add / Update Status |
| `suppliers/{id}` | SupplierProvider → FirestoreService | Stream / Add / Update / Delete |

### Firebase Storage Paths

| Path | Purpose | Service Method |
|---|---|---|
| `profiles/{uid}/avatar.jpg` | User avatar | `StorageService.uploadAvatar()` |
| `labors/{uid}/{laborId}/photo.jpg` | Labor worker photo | `StorageService.uploadLaborPhoto()` |
| `projects/{uid}/{projectId}/images/{name}` | Project image | `StorageService.uploadProjectImage()` |

---

## 7. Navigation Flow Diagrams

### Full Auth Flow
```
App Launch
    │
    ▼
/ (AuthWrapperScreen)
    │
    ├── Firebase Auth session exists?
    │   ├── YES → fetchProfile() → route by role
    │   │         ├── FIRM / sp_organisation     ──────► /firm-home
    │   │         ├── LABOUR_CONTRACTOR / sp_contractor ► /labour-contractor-home
    │   │         └── INDIVIDUAL / other         ──────► /individual-home
    │   │
    │   └── NO ──────────────────────────────────────► /login
    │
/login (LoginScreen)
    ├── "Forgot Password?" button ──────────► /forgot-password
    │                                               │
    │                                               ▼
    │                                        /reset-password ──► /login
    │
    ├── "Sign up" link ──────────────────────► /signup
    │                                               │
    │                                        Continue button
    │                                               │
    │                                               ▼
    │                                        /signup-selection
    │                                         │    │    │
    │                               Individual│    │Firm │Contractor
    │                                         ▼    ▼    ▼
    │                              /individual-  /firm-  /labour-contractor-
    │                              basic-details basic-  basic-details
    │                                         │    │    │
    │                                 Submit + registerAndOnboard()
    │                                         │    │    │
    │                                         ▼    ▼    ▼
    │                              /individual- /firm- /labour-contractor-
    │                              home         home   home
    │
    └── Login button (AuthProvider.login())
            │
            ├── role == 'FIRM' || 'sp_organisation' ───────► /firm-home
            ├── role == 'LABOUR_CONTRACTOR' || 'sp_contractor' ► /labour-contractor-home
            └── anything else (INDIVIDUAL) ────────────────► /individual-home
```

### Individual / Firm Post-Login Flow
```
/individual-home or /firm-home
    │
    ├── RoleDrawer → AppDrawer
    │   ├── "Home" ───────────────────► /individual-home (or /firm-home)
    │   ├── "Hands" ──────────────────► /hands        (WIP placeholder)
    │   ├── "Kallisto Hub" ───────────► /kallisto-hub
    │   ├── "Projects" ───────────────► /projects
    │   ├── "Finance" ────────────────► /finance      (Coming Soon placeholder)
    │   └── "Portfolio" ──────────────► /portfolio
    │
    ├── AppTopBar
    │   ├── Notification bell ────────► /notifications
    │   ├── Profile menu → "My Profile" → /profile
    │   │                                     └── Edit button ──► /edit-profile
    │   └── Profile menu → "Logout"  ──► /login
    │
    ├── ProjectCard tap ──────────────► /project-details/:id
    │                                       └── Edit button ──► /edit-project/:id (mobile)
    │                                       └── Edit button ──► EditProjectDialog (desktop)
    │
    └── HiveServices "See all" ───────► /hive-services

/projects
    ├── Create button (mobile) ────────► /create-project
    ├── Create button (desktop) ───────► AddProjectDialog
    └── ProjectCard tap ──────────────► /project-details/:id

/portfolio
    ├── FAB / Add button ─────────────► /create-project  (⚠️ Bug #1)
    ├── ProjectCard tap ──────────────► /project-details/:id
    └── Edit button ──────────────────► /edit-project/:id

/kallisto-hub
    ├── Cart icon ────────────────────► /cart
    │                                       └── "Continue Shopping" ──► /kallisto-hub
    ├── ProductCard tap ──────────────► /product-detail
    │                                       └── Order button ──► /order-placement
    │                                               ├── "View Order" ──► /kallisto-hub?tab=My Orders
    │                                               └── "Go Home" ──────► /kallisto-hub
    └── BOQCard tap ──────────────────► /boq-detail
                                            ├── "View Order" ──► /kallisto-hub?tab=My Orders
                                            └── "Go Home" ──────► /kallisto-hub
```

### Labour Contractor Post-Login Flow
```
/labour-contractor-home
    │
    ├── RoleDrawer → LabourContractorDrawer
    │   ├── "Home" ───────────────────► /labour-contractor-home
    │   ├── "Hands" ──────────────────► /hands        (WIP placeholder)
    │   ├── "Finance" ────────────────► /finance      (Coming Soon placeholder)
    │   └── "Labors" ─────────────────► /labors
    │
    ├── LaborCard tap ────────────────► /labor-detail
    ├── "Manage Labors" button ───────► /labors
    │                                       ├── LaborCard tap ──► /labor-detail
    │                                       └── Add (+) button ──► AddLaborScreen (dialog)
    │
    └── Quick-action links ──────────► /hands, /finance, /labors
```

---

## 8. Data Passing Between Routes

GoRouter uses the `extra` parameter to pass complex objects between screens.

| From Screen | To Screen | Route | Data Passed via `extra` |
|---|---|---|---|
| `auth_wrapper_screen.dart` | home screens | `/individual-home` etc. | — (role from AuthProvider) |
| `signup_screen.dart` | `signup_selection_screen.dart` | `/signup-selection` | `Map {email, password, fullName, contactNumber}` |
| `signup_selection_screen.dart` | `basic_details_screen.dart` (any) | `/individual-basic-details` etc. | `Map {email, password, fullName, contactNumber, role}` |
| `projects_screen.dart` | `project_details_screen.dart` | `/project-details/:id` | `Project` object |
| `project_details_screen.dart` | `edit_project_screen.dart` | `/edit-project/:id` | `Project` object |
| `project_details_screen.dart` | `EditProjectDialog` | dialog | `Project` object |
| `portfolio_screen.dart` | `project_details_screen.dart` | `/project-details/:id` | — (no extra) |
| `portfolio_screen.dart` | `edit_project_screen.dart` | `/edit-project/:id` | `Project` object |
| `labour_contractor_home_screen.dart` | `labor_detail_screen.dart` | `/labor-detail` | `Map labor.toMap()` |
| `labors_screen.dart` | `labor_detail_screen.dart` | `/labor-detail` | `Map labor.toMap()` |
| `portfolio_project_detail_screen.dart` | self | `/portfolio-detail` | `PortfolioProject` object |
| main.dart (router) | `edit_portfolio_project_screen.dart` | `/edit-portfolio-project` | `PortfolioProject` object |
| `kallisto_hub_screen.dart` | `product_detail_screen.dart` | `/product-detail` | `Map product` |
| `product_detail_screen.dart` | `order_placement_screen.dart` | `/order-placement` | `Map product` |
| `kallisto_hub_screen.dart` | `boq_detail_screen.dart` | `/boq-detail` | `Map boq` |

---

## Key Shared Widgets

| Widget | File | Used By |
|---|---|---|
| `RoleDrawer` | `lib/features/home/widgets/role_drawer.dart` | IndividualHomeScreen, FirmHomeScreen, LabourContractorHomeScreen, ProjectsScreen, PortfolioScreen, HandsScreen, FinanceScreen, NotificationsScreen |
| `AppDrawer` | `lib/features/home/widgets/app_drawer.dart` | Via RoleDrawer for INDIVIDUAL / FIRM roles |
| `LabourContractorDrawer` | `lib/features/home/widgets/labour_contractor_drawer.dart` | Via RoleDrawer for LABOUR_CONTRACTOR role |
| `AppTopBar` | `lib/core/widgets/app_top_bar.dart` | ProjectsScreen, IndividualHomeScreen, FirmHomeScreen |
| `AnimatedActionButton` / `AnimatedFAB` / `AnimatedListItem` | `lib/core/widgets/animated_action_button.dart` | PortfolioScreen, SignupSelectionScreen, ProjectsScreen |
| `ResponsiveLayout` | `lib/core/widgets/responsive_layout.dart` | IndividualHomeScreen, FirmHomeScreen, LabourContractorHomeScreen |
| `AuthTextField` | `lib/features/auth/widgets/auth_text_field.dart` | LoginScreen, SignupScreen, BasicDetailsScreens |
| `AuthRightPanel` | `lib/features/auth/widgets/auth_right_panel.dart` | LoginScreen, SignupScreen |
| `SocialLoginButtons` | `lib/features/auth/widgets/social_login_buttons.dart` | LoginScreen |
| `LoginLoadingOverlay` | `lib/features/auth/widgets/login_loading_overlay.dart` | LoginScreen |
| `SuccessDialog` | `lib/core/widgets/success_dialog.dart` | Various screens |
| `ServiceAreaBanner` | `lib/features/home/widgets/service_area_banner.dart` | LabourContractorHomeScreen |
| `AddProjectForm` | `lib/features/projects/widgets/add_project_form.dart` | CreateProjectScreen, EditProjectScreen, AddProjectDialog, EditProjectDialog |

---

## 9. Known Issues & Resolved Bugs

### ⚠️ Open — PortfolioScreen uses ProjectProvider instead of PortfolioProvider

**File**: `lib/features/portfolio/screens/portfolio_screen.dart`

**Details**: The Portfolio screen imports and watches `ProjectProvider` (projects from `users/{uid}/projects`) instead of `PortfolioProvider` (portfolio_projects from `users/{uid}/portfolio_projects`). This means:
- The portfolio screen shows regular **projects** data, not portfolio-specific data.
- The "Add Project" buttons navigate to `/create-project` instead of `/create-portfolio-project`.
- The `/create-portfolio-project` and `/edit-portfolio-project` routes exist in the router but are not currently navigated to.

---

### ~~Bug #2~~ — ✅ FIXED: ProjectCard now navigates with project ID

**File**: `lib/features/home/widgets/project_card.dart`

**What was fixed**:
- Added optional `projectId` parameter to `ProjectCard` widget
- Updated `onTap` to navigate to `/project-details/$projectId` when available
- Updated `individual_home_screen.dart` and `firm_home_screen.dart` to pass `projectId: p.id`

---

### ~~Bug #3~~ — ✅ FIXED: `/contractor-hub` route removed

**File**: `lib/main.dart`

**What was fixed**:
- Removed the dead `/contractor-hub` GoRoute entry from the router config
- Removed the unused `ContractorHubScreen` import

---

*Generated: 2026-04-13 | Project: Kallisto Flutter App*
