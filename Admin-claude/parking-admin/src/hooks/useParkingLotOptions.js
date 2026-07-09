import { useEffect, useState } from 'react';
import { getParkingLots } from '../api/parkingLotsApi';

/**
 * Read-only list of parking lots for use in <select>/autocomplete fields
 * (e.g. assigning an attendant to a lot). Deliberately separate from
 * useParkingLots, which also carries create/update/delete - components
 * that only need options to populate a dropdown shouldn't pull in CRUD
 * concerns they don't use.
 */
export function useParkingLotOptions() {
  const [options, setOptions] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    let cancelled = false;
    setIsLoading(true);
    getParkingLots()
      .then((data) => {
        if (!cancelled) setOptions(Array.isArray(data) ? data : []);
      })
      .catch((err) => {
        if (!cancelled) setError(err.response?.data?.message || 'Failed to load parking lots.');
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, []);

  return { options, isLoading, error };
}
