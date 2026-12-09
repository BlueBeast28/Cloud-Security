import {localClaims} from './local/localClaimRepository.js';import {dynamoClaims} from './dynamodb/dynamoClaimRepository.js';
export const claimRepository=(c,db)=>c.mode==='local'?localClaims(c):dynamoClaims(c,db);
