# Kallisto Database Schema

This document provides the exact technical specification for the Kallisto backend. All field names match the variable names and JSON keys used in the Flutter application.

---

## 1. `users` (Core Registry)
*Source: `lib/core/models/user_model.dart`*

| Field Name | Type | Description |
| :--- | :--- | :--- |
| `id` | `String` | Unique User ID (Primary Key) |
| `email` | `String` | Primary contact email |
| `fullName` | `String?` | Display name |
| `role` | `String` | `FIRM`, `INDIVIDUAL`, or `LABOUR_CONTRACTOR` |
| `isProfileComplete`| `bool` | Flag for onboarding status |
| `avatarUrl` | `String?` | Optional profile image link |

---

## 2. `profiles` (Extended Data)
*Source: `lib/features/auth/screens/.../basic_details_screen.dart` & `lib/features/profile/screens/edit_profile_screen.dart`*

### A. FIRM (sp_organisation)
| Field Name | Type | Key in App |
| :--- | :--- | :--- |
| `orgName` | `String` | Organization Name |
| `orgType` | `String` | Organization Type |
| `regNo` | `String` | Registration Number |
| `gstNo` | `String` | GST Number |
| `panNumber` | `String` | Business PAN |
| `officePhone` | `String` | Secondary/Office Contact |
| `address` | `String` | Physical Office Address |
| `radius` | `String` | Service Radius (e.g. "20 KM") |
| `establishedIn` | `int` | Year of Establishment |

### B. INDIVIDUAL (sp_professional)
| Field Name | Type | Key in App |
| :--- | :--- | :--- |
| `designation` | `String` | Professional Title |
| `experience` | `int` | Total Years of Experience |
| `panNumber` | `String` | Individual PAN |
| `aadhaarNumber`| `String` | Identity Number |
| `organisation` | `String` | Current Workplace |
| `address` | `String` | Base Address |
| `city` | `String` | Current City |
| `state` | `String` | Current State |
| `radius` | `String` | Service Radius |

### C. LABOUR_CONTRACTOR
| Field Name | Type | Key in App |
| :--- | :--- | :--- |
| `contractorName`| `String` | |
| `workers` | `int` | Number of Workers Available |
| `experience` | `int` | Total Years in Trade |
| `since` | `int` | Working Since (Year) |
| `projects` | `int` | Total Projects Completed |
| `location` | `String` | Primary Base City |
| `radius` | `String` | Service Radius |
| `accNo` | `String` | Bank Account Number |

---

## 3. `projects` (Active Management)
*Source: `lib/core/models/project_model.dart`*

| Field Name | Type | Description |
| :--- | :--- | :--- |
| `id` | `String` | |
| `title` | `String` | Project Name |
| `description` | `String` | Detailed Summary |
| `budget` | `double` | Total Project Value |
| `status` | `String` | `planning`, `active`, `completed` |
| `startDate` | `String` | ISO8601 Timestamp |
| `ownerId` | `String` | Reference to `users.id` |
| `createdAt` | `String` | ISO8601 Timestamp |
| `updatedAt` | `String` | ISO8601 Timestamp |

---

## 4. `labors` (Workforce Inventory)
*Source: `lib/features/home/screens/labors_screen.dart`*

| Field Name | Type | Description |
| :--- | :--- | :--- |
| `id` | `String` | e.g. "S5001" |
| `name` | `String` | |
| `phone` | `String` | |
| `altPhone` | `String` | Secondary Contact |
| `location` | `String` | Base Location |
| `radius` | `String` | Service Coverage |
| `skills` | `List<String>` | Array of Skill Sets |
| `rate` | `String` | String (to support "₹800/day") |
| `joinedYear` | `String` | |
| `imageUrl` | `String` | Link to Worker Photo |
| `isActive` | `bool` | Availability Status |

---

## 5. `suppliers` (Vendor Registry)
*Source: `lib/core/models/supplier_model.dart`*

- `supplierType`: `String` ("Distributor" or "Shop")
- `brandName`: `String`
- `contactNumber`: `String`
- `email`: `String`
- `registrationNumber`: `String`
- `tradeLicense`: `String`
- `representativeName`: `String`
- `officeAddress`: `String`
- `mainZone`: `String`
- `subZones`: `List<String>`
- `account`: `Map` (`bankName`: `String`, `branch`: `String`, `accountNumber`: `String`, `ifscCode`: `String`, `accountHolderName`: `String`)
- `products`: `List<Map>` (`type`: `String`, `grade`: `String?`, `subType`: `String`, `price`: `double`)

---

## 6. `portfolio_projects` (Showcase)
*Source: `lib/features/portfolio/models/portfolio_project_model.dart`*

- `id`: `String`
- `title`: `String`
- `description`: `String`
- `type`: `String`
- `location`: `String`
- `client`: `String`
- `budget`: `String`
- `completionYear`: `String`
- `tags`: `List<String>`
- `imageUrl`: `String`
- `isPremium`: `bool`
- `startDate`: `String?`
- `endDate`: `String?`

---

## 7. `kallisto_hub` (Marketplace)
*Source: `lib/features/kallisto_hub/providers/hub_provider.dart` & `boq_detail_screen.dart`*

### Products
- `id`: `String`, 
`title`: `String`, 
`subtitle`: `String`, 
`price`: `String`, 
`delivery`: `String`, 
`unit`: `String`, 
`image`: `String`.

### Orders
- `id`: `String`,
 `projectName`: `String`, 
 `orderDate`: `String`, 
 `expectedDate`: `String`, 
 `totalAmount`: `String`, 
 `itemCount`: `int`, 
 `status`: `String`, 
 `isManualBooking`: `bool`.

### Cart Items (User Session)
- `product`: `Map` (Reference to Product above)
- `quantity`: `int`
- `isSelected`: `bool`

### BOQs
- `id`: `String`, 
`project`: `String`,
 `location`: `String`,
  `total`: `String` `items`: `List<Map>` (`material`: `String`, `quantity`: `String`, `price`: `String`).
