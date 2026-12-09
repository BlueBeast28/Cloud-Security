import {readFile,writeFile,rename,mkdir} from 'node:fs/promises';
import {dirname} from 'node:path';
import {randomUUID} from 'node:crypto';
const queues=new Map();
export function jsonStore(path){async function read(){try{return JSON.parse(await readFile(path,'utf8'));}catch(e){if(e.code==='ENOENT')return [];throw e;}}async function update(fn){const previous=queues.get(path)||Promise.resolve();const job=previous.catch(()=>{}).then(async()=>{const rows=await read();const result=await fn(rows);await mkdir(dirname(path),{recursive:true});const tmp=path+'.'+randomUUID();await writeFile(tmp,JSON.stringify(rows,null,2),{mode:0o600});await rename(tmp,path);return result;});queues.set(path,job);return job;}return {read,update};}
