// // import {fail} from '../utils/errors.js';
// // export async function cognitoVerifier(c){const {CognitoJwtVerifier}=await import('aws-jwt-verify');const verifier=CognitoJwtVerifier.create({userPoolId:c.pool,clientId:c.client,tokenUse:'access'});return async token=>{try{return (await verifier.verify(token)).sub;}catch{fail(401,'INVALID_TOKEN');}};}



// import { fail } from '../utils/errors.js';

// export async function cognitoVerifier(c) {

//     const issuer =
//         `https://cognito-idp.${c.region}.amazonaws.com/${c.pool}`;

//     return async (_token, event) => {

//         const claims =
//             event?.requestContext?.authorizer?.claims;

//         if (!claims) {
//             fail(401, 'AUTH_REQUIRED');
//         }

//         if (
//             claims.iss !== issuer ||
//             claims.client_id !== c.client ||
//             claims.token_use !== 'access'
//         ) {
//             fail(401, 'INVALID_TOKEN');
//         }

//         const expiry = Number(claims.exp);

//         if (
//             !Number.isFinite(expiry) ||
//             expiry <= Math.floor(Date.now() / 1000)
//         ) {
//             fail(401, 'TOKEN_EXPIRED');
//         }

//         const scopes = String(claims.scope || '')
//             .split(/\s+/);

//         if (!scopes.includes('secureclaim-api/access')) {
//             fail(403, 'INSUFFICIENT_SCOPE');
//         }

//         if (
//             typeof claims.sub !== 'string' ||
//             !claims.sub
//         ) {
//             fail(401, 'INVALID_SUBJECT');
//         }

//         return claims.sub;
//     };
// }


import { fail } from '../utils/errors.js';
import { readFileSync } from 'node:fs';

export async function cognitoVerifier(c) {

    const { CognitoJwtVerifier } =
        await import('aws-jwt-verify');

    const verifier = CognitoJwtVerifier.create({
        userPoolId: c.pool,
        clientId: c.client,
        tokenUse: 'access',
        scope: 'secureclaim-api/access'
    });

    const jwks = JSON.parse(
        readFileSync(
            new URL('./cognito-jwks.json', import.meta.url),
            'utf8'
        )
    );

    verifier.cacheJwks(jwks);

    return async (token) => {
        try {
            const claims = verifier.verifySync(token);
            return claims.sub;
        } catch {
            fail(401, 'INVALID_TOKEN');
        }
    };
}