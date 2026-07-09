import axiosClient from './axiosClient';

const BASE_PATH = '/admin/report/';

export function getRevenuesReport() {
    return axiosClient.get(`${BASE_PATH}/revenue`).then((response) => response.data);
}

export function getSessionsReport() {
    return axiosClient.get(`${BASE_PATH}/sessions`).then((response) => response.data);
}

export function getParkingLotsReport() {
    return axiosClient.get(`${BASE_PATH}/parking-lots`).then((response) => response.data);
}
