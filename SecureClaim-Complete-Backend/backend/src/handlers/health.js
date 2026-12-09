import {invoke} from '../app.js';
export const handler=event=>invoke('health',event);
