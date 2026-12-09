// import {api} from './axiosClient.js';const path=id=>`/claims/${encodeURIComponent(id)}`;export const listClaims=async()=>(await api.get('/claims')).data.data;export const getClaim=async id=>(await api.get(path(id))).data.data;export const submitClaim=async body=>(await api.post('/claims',body)).data.data;export const reviewClaim=async id=>(await api.post(path(id)+'/review',{})).data.data;export const decideClaim=async(id,outcome,notes)=>(await api.post(path(id)+'/decision',{outcome,notes})).data.data;export async function downloadDocument(id){const {data}=await api.get(path(id)+'/document',{responseType:'blob'});const url=URL.createObjectURL(data);const a=document.createElement('a');a.href=url;a.download=`claim-${id}.pdf`;a.click();setTimeout(()=>URL.revokeObjectURL(url),1000);}



import { api } from './axiosClient.js';

const path = id => `/claims/${encodeURIComponent(id)}`;

export const listClaims = async () =>
    (await api.get('/claims')).data.data;

export const getClaim = async id =>
    (await api.get(path(id))).data.data;

export const submitClaim = async body =>
    (await api.post('/claims', body)).data.data;

export const reviewClaim = async id =>
    (await api.post(path(id) + '/review', {})).data.data;

export const decideClaim = async (id, outcome, notes) =>
    (await api.post(path(id) + '/decision', {
        outcome,
        notes
    })).data.data;

export async function downloadDocument(id) {

    const { data } = await api.get(
        path(id) + '/document',
        {
            responseType: 'blob',
            headers: {
                Accept: 'application/pdf'
            }
        }
    );

    const url = URL.createObjectURL(data);

    const a = document.createElement('a');

    a.href = url;
    a.download = `claim-${id}.pdf`;

    a.click();

    setTimeout(() => URL.revokeObjectURL(url), 1000);
}