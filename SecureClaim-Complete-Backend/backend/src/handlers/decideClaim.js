import {invoke} from '../app.js';
export const handler=event=>invoke('decide',event);
