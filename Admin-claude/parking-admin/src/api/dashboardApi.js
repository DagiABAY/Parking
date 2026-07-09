import axiosClient from './axiosClient';

/**
 * GET /api/admin/dashboard
 * Returns aggregate counts, today's activity and revenue/occupancy stats.
 */
export function getDashboardStats() {
  return axiosClient.get('/admin/dashboard').then((response) => response.data);
}
