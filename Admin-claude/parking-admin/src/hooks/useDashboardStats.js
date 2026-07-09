import { useCallback, useEffect, useState } from 'react';
import { getDashboardStats } from '../api/dashboardApi';

/**
 * Encapsulates fetch/loading/error state for the dashboard so the page
 * component stays focused on layout. `refetch` is exposed for a manual
 * refresh action and can later be wired to polling if the backend
 * supports it.
 */
export function useDashboardStats() {
  const [data, setData] = useState(null);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchStats = useCallback(async () => {
    setIsLoading(true);
    setError(null);
    try {
      const stats = await getDashboardStats();
      setData(stats);
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to load dashboard statistics.');
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchStats();
  }, [fetchStats]);

  return { data, isLoading, error, refetch: fetchStats };
}
