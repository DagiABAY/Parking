# ParkEase Driver — Step 1: Authentication

Incremental build of the Smart Parking Management System driver app.
This step delivers project structure, theming, and the full authentication flow only.

## Setup

1. Copy this project into a fresh Flutter app, or unzip it as your project root.
2. Run:
   ```
   flutter pub get
   ```
3. Set your backend URL in `lib/core/constants/app_constants.dart`
   (`ApiConstants.baseUrl`). Use `10.0.2.2` instead of `localhost` on the Android emulator,
   and your machine's LAN IP on a physical device.
4. Run the app:
   ```
   flutter run
   ```

## What's included

- **Clean architecture folders**: `core/`, `models/`, `providers/`, `services/`, `screens/`, `widgets/`, `routes/`
- **Theme**: Material 3, blue palette, Google Fonts (Inter), rounded inputs/buttons/cards
- **Networking**: `ApiClient` (Dio) with base URL, timeouts, and an interceptor that
  auto-attaches the JWT to every request except `/auth/login` and `/auth/register`
- **Token storage**: `TokenStorage` (flutter_secure_storage) with `saveTokens`, `getAccessToken`,
  `getRefreshToken`, `clearTokens`, `hasValidSession`
- **State management**: `AuthProvider` (Provider/ChangeNotifier) — login, register, logout,
  loading state, error state, current user, auth status
- **Screens**: Splash (checks JWT and routes), Login, Register
- **Routing**: named routes via `AppRouter.onGenerateRoute`, `AppRoutes` constants
- **Reusable widgets**: `PrimaryButton`, `AppTextField`, `LoadingIndicator`, `EmptyStateWidget`,
  `ErrorStateWidget`, `InlineErrorBanner`
- **Validators**: full name, phone number, password, confirm password

`HomeScreen` is a placeholder empty state with a logout action — parking lots, sessions,
payments, history, and profile are intentionally not built yet.

## Next steps

Driver Dashboard → Parking Lots → Parking Sessions → Payments → History → Profile.
