import {api} from './axiosClient.js';export const getProfile=async()=>(await api.get('/users/me')).data.data;
