import { useCallback, useEffect, useState } from 'react';
import {
  createAttendant,
  deleteAttendant,
  getAttendants,
  updateAttendant,
} from '../api/attendantsApi';

/**
 * Same shape as useParkingLots: owns the list plus create/update/delete,
 * re-fetching after every mutation for simplicity and correctness.
 */
export function useAttendants() {
  const [attendants, setAttendants] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchAttendants = useCallback(async () => {
    setIsLoading(true);
    setError(null);
    try {
      const data = await getAttendants();
      setAttendants(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to load attendants.');
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchAttendants();
  }, [fetchAttendants]);

  const addAttendant = useCallback(
    async (payload) => {
      const created = await createAttendant(payload);
      await fetchAttendants();
      return created;
    },
    [fetchAttendants]
  );

  const editAttendant = useCallback(
    async (id, payload) => {
      const updated = await updateAttendant(id, payload);
      await fetchAttendants();
      return updated;
    },
    [fetchAttendants]
  );

  const removeAttendant = useCallback(
    async (id) => {
      await deleteAttendant(id);
      await fetchAttendants();
    },
    [fetchAttendants]
  );

  return {
    attendants,
    isLoading,
    error,
    refetch: fetchAttendants,
    addAttendant,
    editAttendant,
    removeAttendant,
  };
}
