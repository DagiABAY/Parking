import { useCallback, useEffect, useState } from 'react';
import {
    getPayments,

} from '../api/paymentsApi';

/**
 * Owns the sessions list plus create/update/delete mutations. Every
 * mutation re-fetches the list afterwards rather than patching local
 * state by hand - simpler to reason about and safe given this table
 * isn't expected to hold thousands of rows. Errors are re-thrown so the
 * calling component (dialog) can show inline/toast feedback and decide
 * whether to close itself.
 */
export function usePayments() {
    const [payments, setPayments] = useState([]);
    const [isLoading, setIsLoading] = useState(true);
    const [error, setError] = useState(null);

    const fetchPayments = useCallback(async () => {
        setIsLoading(true);
        setError(null);
        try {
            const data = await getPayments();
             console.log("Payemnts " ,data)
            setPayments(Array.isArray(data) ? data : []);
        } catch (err) {
            setError(err.response?.data?.message || 'Failed to load Payments.');
        } finally {
            setIsLoading(false);
        }
    }, []);

    useEffect(() => {
        fetchPayments();
    }, [fetchPayments]);



    return { payments, isLoading, error, refetch: fetchPayments };
}
