import {localDocuments} from './localDocumentStorage.js';import {s3Documents} from './s3DocumentStorage.js';export const documentStorage=(c,s3)=>c.mode==='local'?localDocuments(c):s3Documents(c,s3);
