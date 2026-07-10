import { useCallback, useEffect, useState } from 'react';
import {
    getRevenuesReport,
    getSessionsReport,
    getParkingLotsReport,
} from '../api/reportsApi';

/**
 * Loads all reports data for the reports page and exposes a shared
 * loading/error state with a single refetch helper.
 */
export function useReports() {
    const [revenues, setRevenues] = useState(null);
    const [sessions, setSessions] = useState(null);
    const [lots, setLots] = useState([]);
    const [isLoading, setIsLoading] = useState(true);
    const [error, setError] = useState(null);

    const fetchReports = useCallback(async () => {
        setIsLoading(true);
        setError(null);

        try {
            const [revenuesData, sessionsData, lotsData] = await Promise.all([
                getRevenuesReport(),
                getSessionsReport(),
                getParkingLotsReport(),
            ]);

            setRevenues(revenuesData ?? null);
            setSessions(sessionsData ?? null);
            setLots(Array.isArray(lotsData) ? lotsData : []);
        } catch (err) {
            setError(err.response?.data?.message || 'Failed to load report data.');
        } finally {
            setIsLoading(false);
        }
    }, []);

    useEffect(() => {
        fetchReports();
    }, [fetchReports]);

    return { revenues, sessions, lots, isLoading, error, refetch: fetchReports };
}
