import { Navigate, Outlet, useLocation } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import LoadingScreen from '../components/common/LoadingScreen';
import { ROUTES } from '../constants/routes';

/**
 * Wraps protected routes. While the auth state is still being resolved
 * from localStorage we show a loading screen instead of redirecting, to
 * avoid a flash-of-login-page on hard refresh. Unauthenticated users are
 * sent to /login with the original destination preserved in state so
 * LoginPage can return them there after a successful sign-in.
 */
export default function ProtectedRoute() {
  const { isAuthenticated, isInitializing } = useAuth();
  const location = useLocation();

  if (isInitializing) {
    return <LoadingScreen />;
  }

  if (!isAuthenticated) {
    return <Navigate to={ROUTES.LOGIN} state={{ from: location }} replace />;
  }

  return <Outlet />;
}
