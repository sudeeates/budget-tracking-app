# Budget Tracking App

A full-stack personal budget and expense tracking application designed to help users manage their income, track daily expenses, monitor spending limits with dynamic alerts, and reach savings goals. Built with **Flutter** for the cross-platform frontend and **C# (.NET) WebSharp API** for the backend.

---

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Project Structure](#project-structure)
- [Tech Stack](#tech-stack)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
  - [1. Running the Backend (.NET API)](#1-running-the-backend-net-api)
  - [2. Running the Flutter Frontend](#2-running-the-flutter-frontend)
  - [3. Quick Start Scripts (Windows)](#3-quick-start-scripts-windows)
- [Usage & Core Workflows](#usage--core-workflows)
- [Author](#author)
- [License](#license)

---

## Overview

**Budget Tracking App** provides an intuitive and visually engaging way to take control of personal finances. Unlike generic templates that come cluttered with mock data, newly registered users start with a clean slate (`0` records), allowing them to build their budget, customize spending categories, and monitor real-time financial health from day one.

---

## Key Features

### 🔐 Authentication & Clean Onboarding
- User registration and login flow powered by the backend API.
- New accounts start with **zero pre-loaded dummy transactions**, ensuring an accurate and clutter-free experience.

### 📊 Visual Budget Summary & Dynamic Alerts
- Real-time calculation of total income, expenses, and remaining balance.
- Automated threshold alert system with visual badges, progress bars, and warning messages:
  - **Under 80%:** Healthy budget status.
  - **80% – 99% (Yellow Warning):** Approaching budget limit alert.
  - **100%+ (Red Alert):** Budget exceeded warning.

### 🗂️ Overview Dashboard (Planned vs. Actual)
- Category-based breakdown comparing planned budgets against actual spending.
- Clean pastel category cards with custom icons and individual progress bars for quick visual scanning.

### 💸 Transactions & Custom Categories
- Easily add and manage income and expense records.
- **Horizontal Category Selector:** Interactive category cards featuring a selection checkmark badge (`✓`).
- **Custom Category Creation:** Add new personalized categories on the fly using the `+ Add Category` button.
- **Quick Delete:** Remove any transaction directly from the list via the inline delete (trash) button, automatically recalculating balances and charts.

### 🐷 Savings (Piggy Bank)
- Dedicated Savings tab to set financial targets and add contributions over time.
- Live progress bar tracking how close you are to reaching your savings goal.

---

## Project Structure

```text
budget-tracking-app/
├── harcama_takip/             # Root workspace & shared configuration
├── flutter_application_1/     # Flutter cross-platform frontend
│   ├── lib/                   # Application source code (screens, widgets, state, models)
│   ├── android/               # Android native project files
│   ├── ios/                   # iOS native project files
│   ├── web/                   # Web support files
│   └── pubspec.yaml           # Flutter dependencies and assets
├── backend/                   # C# (.NET) WebSharp API backend
├── 1-Backend-Baslat.bat       # Windows quick-start script for the backend
├── 2-Flutter-Baslat.bat       # Windows quick-start script for the frontend
├── .gitignore                 # Excludes build/, .vs/, bin/, obj/, .dart_tool/, etc.
└── README.md                  # Project documentation
