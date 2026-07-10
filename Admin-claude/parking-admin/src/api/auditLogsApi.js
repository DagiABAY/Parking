import axiosClient from './axiosClient';

const BASE_PATH = '/admin/audit-logs';

export function getAuditLogs() {
    return axiosClient.get(BASE_PATH).then((response) => response.data);
}