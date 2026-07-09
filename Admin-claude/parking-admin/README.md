# Parking Admin

Admin panel for the Smart Parking Management System. Built with React (JavaScript) + Vite + Material UI, consuming a Spring Boot REST API secured with JWT.

## Status: Step 1 — Project setup & authentication

This step includes only:

- Project scaffolding, folder structure, MUI theme
- Axios client with auth header injection and 401 handling
- `AuthContext` (login / logout / session restore from localStorage)
- `ProtectedRoute` / `PublicOnlyRoute`
- Base `DashboardLayout` (sidebar + topbar) and `AuthLayout`
- Login page wired to `POST /api/auth/login`
- A placeholder Dashboard page so the login flow has somewhere to land

Everything else (Parking Lots, Attendants, Sessions, Payments, Reports, Audit Logs, Settings) will be added in subsequent steps, one at a time.

## Getting started

```bash
npm install
cp .env.example .env   # then point VITE_API_BASE_URL at your backend
npm run dev
```

## Architecture notes

- **Token handling**: the login endpoint returns only `accessToken` / `refreshToken`, no user profile. Rather than firing a second request, the JWT payload is decoded client-side (`src/utils/jwt.js`) to derive a minimal user object (name/phone/role) for display in the topbar. If the backend later adds a `/auth/me` endpoint, only `AuthContext.jsx` needs to change.
- **Axios**: a single configured instance (`src/api/axiosClient.js`) attaches the bearer token to every request and clears the session + redirects to `/login` on any `401`, so individual API modules never repeat that logic.
- **Routing**: `ProtectedRoute` and `PublicOnlyRoute` are layout-level guards used as parent `<Route>` elements, keeping auth checks out of individual pages.
- **Design system**: theme tokens live in `src/theme/theme.js` — a navy/signal-blue palette with a single amber accent (nodding to boom-gate barrier striping), Space Grotesk for headings, Inter for body text, and JetBrains Mono reserved for plate numbers / employee codes / IDs in later steps.

## Folder structure

```
src/
  api/          axios instance + one file per resource (authApi.js so far)
  components/
    common/     shared, feature-agnostic UI (LoadingScreen, illustrations)
    layout/     Sidebar, Topbar
    forms/      shared form building blocks (added as forms are built)
  constants/    routes.js, storageKeys.js
  context/      AuthContext
  layouts/      DashboardLayout, AuthLayout
  pages/        one folder per feature area
  routes/       AppRoutes, ProtectedRoute, PublicOnlyRoute
  theme/        MUI theme + design tokens
  utils/        tokenStorage, jwt helpers
```
