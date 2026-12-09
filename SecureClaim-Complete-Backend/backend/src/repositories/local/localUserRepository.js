import {join} from 'node:path';import {jsonStore} from './jsonStore.js';
export function localUsers(c){const store=jsonStore(join(c.data,'users.json'));return {get:async id=>(await store.read()).find(u=>u.userId===id)};}
