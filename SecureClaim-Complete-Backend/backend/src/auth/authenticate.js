// import {fail} from '../utils/errors.js';
// export async function authenticate(req,users,verify){const match=/^Bearer ([^\s]+)$/.exec(req.headers.authorization||'');if(!match)fail(401,'AUTH_REQUIRED');const sub=await verify(match[1]);const user=await users.get(sub);if(!user||user.status!=='ACTIVE')fail(403,'ACCOUNT_DENIED');return user;}



import { fail } from '../utils/errors.js';

export async function authenticate(
    req,
    users,
    verify,
    event
) {

    const match = /^Bearer ([^\s]+)$/.exec(
        req.headers.authorization || ''
    );

    if (!match) {
        fail(401, 'AUTH_REQUIRED');
    }

    const sub = await verify(match[1], event);

    const user = await users.get(sub);

    if (!user || user.status !== 'ACTIVE') {
        fail(403, 'ACCOUNT_DENIED');
    }

    return user;
}