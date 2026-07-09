import { Navigate, Outlet, useLocation } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import LoadingScreen from '../components/common/LoadingScreen';
import { ROUTES } from '../constants/routes';

/**
 * Inverse of ProtectedRoute: keeps a logged-in user from landing back on
 * the login screen (e.g. typing /login into the address bar manually).
 */
export default function PublicOnlyRoute() {
  const { isAuthenticated, isInitializing } = useAuth();
  const location = useLocation();

  if (isInitializing) {
    return <LoadingScreen />;
  }

  if (isAuthenticated) {
    const redirectTo = location.state?.from?.pathname || ROUTES.DASHBOARD;
    return <Navigate to={redirectTo} replace />;
  }

  return <Outlet />;
}
