import {fail} from '../utils/errors.js';
export function fields(x,allowed){if(!x||typeof x!=='object'||Array.isArray(x)||Object.keys(x).some(k=>!allowed.includes(k)))fail(400,'INVALID_FIELDS');return x;}
export function text(x,min,max){if(typeof x!=='string'||x.trim().length<min||x.length>max)fail(400,'INVALID_TEXT');return x.trim();}
export function id(x){if(typeof x!=='string'||!/^[A-Za-z0-9_-]{1,100}$/.test(x))fail(400,'INVALID_ID');return x;}
