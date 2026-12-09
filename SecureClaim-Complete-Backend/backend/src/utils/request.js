import {randomUUID} from 'node:crypto';
import {fail} from './errors.js';
import {MAX_BODY} from '../config/constants.js';
export function request(event){const headers=Object.fromEntries(Object.entries(event.headers||{}).map(([k,v])=>[k.toLowerCase(),v]));return {headers,id:event.requestContext?.requestId||randomUUID(),claimId:event.pathParameters?.id,query:event.queryStringParameters||{},body:()=>{if(event.body==null)return {};const raw=event.isBase64Encoded?Buffer.from(event.body,'base64'):Buffer.from(event.body);if(raw.length>MAX_BODY)fail(413,'BODY_TOO_LARGE');try{return JSON.parse(raw.toString());}catch{fail(400,'INVALID_JSON');}}};}
