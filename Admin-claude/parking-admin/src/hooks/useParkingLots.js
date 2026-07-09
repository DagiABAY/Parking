import { useCallback, useEffect, useState } from 'react';
import {
  createParkingLot,
  deleteParkingLot,
  getParkingLots,
  updateParkingLot,
} from '../api/parkingLotsApi';

/**
 * Owns the parking lots list plus create/update/delete mutations. Every
 * mutation re-fetches the list afterwards rather than patching local
 * state by hand - simpler to reason about and safe given this table
 * isn't expected to hold thousands of rows. Errors are re-thrown so the
 * calling component (dialog) can show inline/toast feedback and decide
 * whether to close itself.
 */
export function useParkingLots() {
  const [lots, setLots] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchLots = useCallback(async () => {
    setIsLoading(true);
    setError(null);
    try {
      const data = await getParkingLots();
      setLots(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to load parking lots.');
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchLots();
  }, [fetchLots]);

  const addLot = useCallback(
    async (payload) => {
      const created = await createParkingLot(payload);
      await fetchLots();
      return created;
    },
    [fetchLots]
  );

  const editLot = useCallback(
    async (id, payload) => {
      const updated = await updateParkingLot(id, payload);
      await fetchLots();
      return updated;
    },
    [fetchLots]
  );

  const removeLot = useCallback(
    async (id) => {
      await deleteParkingLot(id);
      await fetchLots();
    },
    [fetchLots]
  );

  return { lots, isLoading, error, refetch: fetchLots, addLot, editLot, removeLot };
}
