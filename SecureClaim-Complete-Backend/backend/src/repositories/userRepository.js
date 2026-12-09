import {localUsers} from './local/localUserRepository.js';import {dynamoUsers} from './dynamodb/dynamoUserRepository.js';
export const userRepository=(c,db)=>c.mode==='local'?localUsers(c):dynamoUsers(c,db);
