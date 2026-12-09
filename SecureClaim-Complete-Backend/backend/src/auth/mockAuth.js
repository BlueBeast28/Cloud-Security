import {createHmac,timingSafeEqual,scryptSync,randomBytes} from 'node:crypto';
import {fail} from '../utils/errors.js';
const enc=x=>Buffer.from(JSON.stringify(x)).toString('base64url');
const mac=(s,k)=>createHmac('sha256',k).update(s).digest();
export function hashPassword(password){const salt=randomBytes(16).toString('hex');return salt+':'+scryptSync(password,salt,64).toString('hex');}
export function checkPassword(password,hash){const [salt,key]=hash.split(':');const expected=Buffer.from(key,'hex');return expected.length===64&&timingSafeEqual(expected,scryptSync(password,salt,64));}
export function signToken(sub,secret,ttl=900){const now=Math.floor(Date.now()/1000);const s=enc({alg:'HS256',typ:'JWT'})+'.'+enc({sub,iss:'secureclaim-local',aud:'secureclaim-api',iat:now,exp:now+ttl,token_use:'access'});return s+'.'+mac(s,secret).toString('base64url');}
export function verifyToken(token,secret){try{const parts=token.split('.');if(parts.length!==3)throw Error();const [h,p,s]=parts;const sig=Buffer.from(s,'base64url');const expected=mac(h+'.'+p,secret);if(sig.length!==expected.length||!timingSafeEqual(sig,expected))throw Error();const header=JSON.parse(Buffer.from(h,'base64url'));const x=JSON.parse(Buffer.from(p,'base64url'));if(header.alg!=='HS256'||x.iss!=='secureclaim-local'||x.aud!=='secureclaim-api'||x.token_use!=='access'||typeof x.sub!=='string'||!Number.isInteger(x.exp)||x.exp<=Date.now()/1000)throw Error();return x.sub;}catch{fail(401,'INVALID_TOKEN');}}
