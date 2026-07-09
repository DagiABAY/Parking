// Centralized route path constants. Import these instead of hardcoding
// path strings so future refactors only touch one file.
export const ROUTES = {
  LOGIN: '/login',
  DASHBOARD: '/',
  // Placeholders for upcoming steps - added here so links/menus can be
  // wired up incrementally without hunting through multiple files later.
  PARKING_LOTS: '/parking-lots',
  ATTENDANTS: '/attendants',
  SESSIONS: '/sessions',
  PAYMENTS: '/payments',
  REPORTS: '/reports',
  AUDIT_LOGS: '/audit-logs',
  SETTINGS: '/settings',
};
