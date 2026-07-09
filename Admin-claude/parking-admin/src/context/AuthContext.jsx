import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { login as loginRequest } from '../api/authApi';
import { tokenStorage } from '../utils/tokenStorage';
import { decodeToken, isTokenExpired } from '../utils/jwt';

const AuthContext = createContext(undefined);

/**
 * Builds a lightweight user object from whatever claims the JWT carries.
 * Falls back gracefully if the backend's claim names differ - update the
 * key lookups here in one place if the token shape changes.
 */
function userFromToken(token) {
  const claims = decodeToken(token);
  if (!claims) return null;
  return {
    phoneNumber: claims.phoneNumber || claims.sub || null,
    fullName: claims.fullName || claims.name || null,
    role: claims.role || (Array.isArray(claims.roles) ? claims.roles[0] : null),
  };
}

export function AuthProvider({ children }) {
  const [accessToken, setAccessToken] = useState(null);
  const [user, setUser] = useState(null);
  // Guards the initial render while we check for a persisted session,
  // so ProtectedRoute doesn't redirect to /login before we've had a
  // chance to read localStorage.
  const [isInitializing, setIsInitializing] = useState(true);

  useEffect(() => {
    const storedToken = tokenStorage.getAccessToken();
    if (storedToken && !isTokenExpired(storedToken)) {
      setAccessToken(storedToken);
      setUser(userFromToken(storedToken));
    } else if (storedToken) {
      // Expired token left over from a previous session - discard it.
      tokenStorage.clearTokens();
    }
    setIsInitializing(false);
  }, []);

  const login = useCallback(async ({ phoneNumber, password }) => {
    const { accessToken: newAccessToken, refreshToken } = await loginRequest({
      phoneNumber,
      password,
    });
    tokenStorage.setTokens({ accessToken: newAccessToken, refreshToken });
    setAccessToken(newAccessToken);
    setUser(userFromToken(newAccessToken));
    return userFromToken(newAccessToken);
  }, []);

  const logout = useCallback(() => {
    tokenStorage.clearTokens();
    setAccessToken(null);
    setUser(null);
  }, []);

  const value = useMemo(
    () => ({
      user,
      accessToken,
      isAuthenticated: Boolean(accessToken),
      isInitializing,
      login,
      logout,
    }),
    [user, accessToken, isInitializing, login, logout]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}
