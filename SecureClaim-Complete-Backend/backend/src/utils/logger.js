import {appendFile,mkdir} from 'node:fs/promises';
import {join} from 'node:path';
export function logger(c){return async event=>{const line=JSON.stringify({timestamp:new Date().toISOString(),...event});if(c.mode==='local'){await mkdir(join(c.data,'logs'),{recursive:true});await appendFile(join(c.data,'logs','audit.jsonl'),line+'\n',{mode:0o600});}else console.log(line);};}
