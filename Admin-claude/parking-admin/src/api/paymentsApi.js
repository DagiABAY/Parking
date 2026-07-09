import axiosClient from './axiosClient';

const BASE_PATH = 'admin/payments';

export function getPayments() {
    return axiosClient.get(BASE_PATH).then((response) => response.data);
}

