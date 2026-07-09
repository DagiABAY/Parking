import axiosClient from './axiosClient';

/**
 * POST /api/auth/login
 * Request:  { phoneNumber, password }
 * Response: { accessToken, refreshToken }
 */
export function login({ phoneNumber, password }) {
  return axiosClient
    .post('/auth/login', { phoneNumber, password })
    .then((response) => response.data);
}
