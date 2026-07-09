import axiosClient from './axiosClient';

const BASE_PATH = '/admin/attendants';

export function getAttendants() {
  return axiosClient.get(BASE_PATH).then((response) => response.data);
}

export function createAttendant(payload) {
  return axiosClient.post(BASE_PATH, payload).then((response) => response.data);
}

export function updateAttendant(id, payload) {
  return axiosClient.put(`${BASE_PATH}/${id}`, payload).then((response) => response.data);
}

export function deleteAttendant(id) {
  return axiosClient.delete(`${BASE_PATH}/${id}`).then((response) => response.data);
}
