import axios from 'axios';
import { tokenStorage } from '../utils/tokenStorage';
import { ROUTES } from '../constants/routes';

const baseURL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8080/api';

const axiosClient = axios.create({
  baseURL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Attach the bearer token to every outgoing request.
axiosClient.interceptors.request.use((config) => {
  const token = tokenStorage.getAccessToken();
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Centralized 401 handling: clear session and bounce to /login.
// A full page redirect (rather than react-router navigate) is used here
// deliberately - this file sits outside React's render tree and this
// keeps it framework-agnostic while guaranteeing a clean state reset.
axiosClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      tokenStorage.clearTokens();
      if (window.location.pathname !== ROUTES.LOGIN) {
        window.location.assign(ROUTES.LOGIN);
      }
    }
    return Promise.reject(error);
  }
);

export default axiosClient;
