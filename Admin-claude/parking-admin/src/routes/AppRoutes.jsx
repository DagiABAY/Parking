import { Routes, Route, Navigate } from "react-router-dom";
import ProtectedRoute from "./ProtectedRoute";
import PublicOnlyRoute from "./PublicOnlyRoute";
import DashboardLayout from "../layouts/DashboardLayout";
import LoginPage from "../pages/auth/LoginPage";
import DashboardPage from "../pages/dashboard/DashboardPage";
import ParkingLotsPage from "../pages/parking-lots/ParkingLotsPage";
import AttendantsPage from "../pages/attendants/AttendantsPage";
import SessionsPage from "../pages/sessions/SessionsPage";
import PaymentsPage from "../pages/payments/PaymentsPage";

import { ROUTES } from "../constants/routes";
import ReportsPage from "../pages/reports/ReportsPage";
import AuditLogsPage from "../pages/audit-logs/AuditLogsPage.";

export default function AppRoutes() {
  return (
    <Routes>
      <Route element={<PublicOnlyRoute />}>
        <Route path={ROUTES.LOGIN} element={<LoginPage />} />
      </Route>

      <Route element={<ProtectedRoute />}>
        <Route element={<DashboardLayout />}>
          <Route path={ROUTES.DASHBOARD} element={<DashboardPage />} />
          <Route path={ROUTES.PARKING_LOTS} element={<ParkingLotsPage />} />
          <Route path={ROUTES.ATTENDANTS} element={<AttendantsPage />} />
          <Route path={ROUTES.SESSIONS} element={<SessionsPage />} />
          <Route path={ROUTES.PAYMENTS} element={<PaymentsPage />} />
          <Route path={ROUTES.REPORTS} element={<ReportsPage />} />
          <Route path={ROUTES.AUDIT_LOGS} element={<AuditLogsPage />} />

          {/* Sessions, Payments, Reports, Audit Logs and Settings routes
              are added here in later steps. */}
        </Route>
      </Route>

      <Route path="*" element={<Navigate to={ROUTES.DASHBOARD} replace />} />
    </Routes>
  );
}
