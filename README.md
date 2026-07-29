# 🚗 Rudra Automobiles – Garage Management App

[![Flutter](https://img.shields.io/badge/Flutter-3.27.0-blue?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Cloud-orange?logo=firebase)](https://firebase.google.com)
[![Riverpod](https://img.shields.io/badge/State-Riverpod-9D4AFF)](https://riverpod.dev)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

> **Production‑ready Garage Management App** built with Flutter and Firebase – manage vehicles, services, customers, invoices, and user access, all in one place.

![Dashboard Preview](assets/screenshots/dashboard.png)

---

## 📱 Overview

**Rudra Automobiles** is a full‑featured garage management solution designed for small to medium‑sized workshops and automobile service centres. It replaces paper‑based records with a digital, real‑time system that improves efficiency, reduces errors, and provides valuable business insights.

### Why Rudra Automobiles?

- **Streamlined Operations** – From vehicle check‑in to service completion and invoicing, everything is digital and traceable.
- **Real‑time Sync** – All data is stored in Firestore, so your team stays in sync across multiple devices.
- **Professional Invoicing** – Generate branded PDF invoices instantly, with GST support and customisable templates.
- **Role‑Based Access** – Super Admins have full control; regular users have restricted permissions, ensuring security.
- **Offline Support** – Firestore’s offline persistence allows you to work even without an internet connection.
- **Modern UI** – Built with Material 3, adapts to light/dark themes, and works on phones, tablets, and desktop.

---

## ✨ Feature Overview

| Module | Key Features |
|--------|--------------|
| **Authentication** | • Email/password login and sign‑up <br> • Forgot password with reset email <br> • Profile management (edit name, mobile, address) <br> • Logout with confirmation |
| **Dashboard** | • List all vehicles with real‑time updates <br> • Global search by car number or owner name <br> • Floating action button to add a new vehicle <br> • Navigation drawer with Profile, Access Manager (super admin), About, and Logout |
| **Vehicles** | • Add, edit, delete vehicles <br> • Store car number, owner name, phone, make, model, year <br> • Customer details saved separately (name, phone, address) <br> • Vehicle detail screen shows full customer info <br> • Delete confirmation dialog |
| **Service Records** | • Add service record with arrival/departure dates (departure optional) <br> • Work done description, parts list (name, qty, price) <br> • Labour charges, total calculation <br> • Remarks (optional) <br> • Up to 4 images – automatically compressed (≤512KB each) and uploaded to Cloudinary <br> • Edit existing services (update all fields + add/remove images) <br> • Delete service records <br> • Service list ordered by arrival date (descending) |
| **Invoices** | • Generate PDF invoice for any service <br> • Includes garage logo, name, address, phone <br> • Customer details (name, phone, address) and vehicle details <br> • Service details with parts table, labour charges, and total <br> • GST support (customise in PDF service) <br> • Auto‑generated invoice number (e.g., INV‑2024‑1234) <br> • Share via email / other apps (PDF) or open in default PDF viewer |
| **User Management** | • Super Admin can view all users <br> • Revoke/restore access (disable/enable login) <br> • Permanently delete user accounts <br> • Protected routes: non‑admins are redirected to access‑denied screen <br> • Search users by name, email, or phone |
| **Profile** | • Display user details (name, email, mobile, address, joined date) <br> • Edit profile (name, mobile, address) <br> • Reset password (sends reset email) <br> • Logout with confirmation |
| **About** | • Garage name, address, phone <br> • Dynamic open/closed status based on business hours <br> • Full weekly schedule with special hours (Tue/Thu till 6:26 PM) <br> • Owner details with Instagram handle and phone (tap to call) <br> • Garage Instagram link <br> • Google Maps photo gallery (tap to view) <br> • View more photos link |
| **Theme** | • Material 3 with custom colour scheme <br> • Light and dark mode (respects system preference) <br> • Glass‑morphism cards and gradients <br> • Consistent typography and spacing |

---

## 🛠️ Tech Stack (Detailed)

| Technology | Purpose |
|------------|---------|
| **Flutter (Dart)** | Cross‑platform UI framework – builds apps for Android, iOS, web, desktop from a single codebase. |
| **Firebase Authentication** | Handles user sign‑in, sign‑up, password reset, and session management. |
| **Cloud Firestore** | NoSQL real‑time database for storing vehicles, services, customers, and users. Provides offline support and live updates. |
| **Cloudinary** | Image hosting service – stores service images with automatic optimisation, responsive delivery, and a CDN. |
| **Riverpod** | State management and dependency injection – provides a clean, testable architecture with providers. |
| **GoRouter** | Declarative routing with nested routes, guards (authentication and role‑based access), and navigation. |
| **pdf / printing** | Generate PDF documents (invoices) and print them. |
| **share_plus** | Share files (PDF invoices) via native share sheet (email, WhatsApp, etc.). |
| **open_file** | Open PDF files with the default system viewer. |
| **image_picker** | Pick images from the device gallery or camera. |
| **image** | Pure‑Dart image processing library – used for compressing images to reduce file size before upload. |
| **url_launcher** | Launch URLs (Instagram, Google Maps, phone calls, etc.). |
| **flutter_dotenv** | Load environment variables from `.env` file (Cloudinary credentials, etc.). |
| **intl** | Internationalisation and date formatting. |

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** – version 3.12.2 or later ([installation guide](https://docs.flutter.dev/get-started/install))
- **Android Studio** or **VS Code** with Flutter/Dart plugins
- **Firebase Account** – free tier ([Firebase Console](https://console.firebase.google.com))
- **Cloudinary Account** – free tier ([Cloudinary Console](https://console.cloudinary.com))
- **Git** (optional, for cloning)

### Step‑by‑Step Setup

#### 1. Clone the Repository
```bash
git clone https://github.com/your-username/rudra-automobiles.git
cd rudra-automobiles
