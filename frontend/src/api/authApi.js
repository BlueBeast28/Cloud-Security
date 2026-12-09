import {api} from './axiosClient.js';export const login=async(email,password)=>(await api.post('/auth/login',{email,password})).data.data;
