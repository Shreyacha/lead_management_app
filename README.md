# Mini Lead Manager

## Overview
A small CRM-style lead manager built with Flutter. Supports adding leads, viewing list, filtering by status, editing, deleting, and persistent local storage via SQLite (sqflite). Uses Provider for state management.

## Features
- Add / Edit / Delete leads
- Status lifecycle: New → Contacted → Converted / Lost
- Filter by status
- Search by name or contact
- Local persistence using sqflite
- Light/Dark theme toggle

## Architecture
- models/: data classes
- services/: database helper (SQLite)
- providers/: state management (Provider)
- screens/: UI screens
- widgets/: reusable UI components

## Packages
- provider
- sqflite
- path_provider
- path
- intl

## How to run
1. Ensure Flutter SDK installed.
2. `git clone <repo>`
3. `cd mini_lead_manager`
4. `flutter pub get`
5. `flutter run` (or build APK: `flutter build apk`)

## Notes
- This project uses sqflite for local persistence with a simple CRUD API provided by DatabaseHelper.
- The app is intentionally simple to be readable and easy to extend.

echo "# lead_management_app" >> README.md
git init
git add README.md
git commit -m "first commit"
git branch -M main
git remote add origin https://github.com/Shreyacha/lead_management_app.git
git push -u origin main