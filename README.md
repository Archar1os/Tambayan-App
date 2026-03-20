# ☕ Tambayan — Your Next Study Spot, One Tap Away

Flutter app for Holy Angel University students to find study spots near campus.

## 🚀 Quick Setup

```bash
# 1. Move project to same drive as Flutter/pub cache (IMPORTANT on Windows!)
#    Put it somewhere like C:\Projects\tambayan — NOT on a different drive

# 2. Clean any old build artifacts first
flutter clean

# 3. Get packages
flutter pub get

# 4. Run
flutter run
```

## ⚠️ Windows Users — Drive Mismatch Fix

If you see this error:
  "this and base files have different roots ... MessagesAsync.g.kt"

It means your project is on D:\ but Flutter/pub cache is on C:\.
**Solution:** Move your project folder to C:\

```bash
# Quick fix if you can't move the project:
flutter clean
rd /s /q build
flutter pub get
flutter run
```

## 🔑 Admin Account
- Email: `admin@tambayan.app`  
- Password: `Admin@2024!`

## 📱 App Flow
1. Splash → Onboarding (first time only)
2. Guest Welcome Screen → explains temp name, offers Sign Up/In
3. Continue as Guest → Home screen
4. Explore spots near HAU, bookmark, review
5. Submit new spots → admin must approve before going live

## 📦 Dependencies (minimal, no Firebase)
- sqflite — local SQLite database
- shared_preferences — session persistence  
- google_fonts — Poppins typography
- flutter_rating_bar — star ratings
- shimmer — loading skeleton
- uuid — unique IDs
