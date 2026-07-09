import axiosClient from './axiosClient';

const BASE_PATH = '/admin/sessions';

export function getSessions() {
    return axiosClient.get(BASE_PATH).then((response) => response.data);
}


