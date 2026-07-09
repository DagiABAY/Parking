import axiosClient from './axiosClient';

const BASE_PATH = '/admin/parking-lots';

export function getParkingLots() {
  return axiosClient.get(BASE_PATH).then((response) => response.data);
}

export function createParkingLot(payload) {
  return axiosClient.post(BASE_PATH, payload).then((response) => response.data);
}

export function updateParkingLot(id, payload) {
  return axiosClient.put(`${BASE_PATH}/${id}`, payload).then((response) => response.data);
}

export function deleteParkingLot(id) {
  return axiosClient.delete(`${BASE_PATH}/${id}`).then((response) => response.data);
}
