import { jwtDecode } from 'jwt-decode';

/**
 * The login endpoint only returns tokens, not a user profile object.
 * Rather than firing a second request on every login, we decode the JWT
 * payload to read whatever claims the backend embeds (e.g. sub, role,
 * fullName). This keeps AuthContext synchronous and avoids an extra
 * round trip. If the backend later exposes a `/auth/me` endpoint, swap
 * the call site in AuthContext without touching consumers.
 */
export function decodeToken(token) {
  if (!token) return null;
  try {
    return jwtDecode(token);
  } catch (error) {
    console.error('Failed to decode access token', error);
    return null;
  }
}

export function isTokenExpired(token) {
  const decoded = decodeToken(token);
  if (!decoded?.exp) return false;
  const nowInSeconds = Date.now() / 1000;
  return decoded.exp < nowInSeconds;
}
