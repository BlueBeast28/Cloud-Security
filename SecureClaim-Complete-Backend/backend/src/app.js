// import {config} from './config/env.js';import {awsClients} from './config/aws.js';import {userRepository} from './repositories/userRepository.js';import {claimRepository} from './repositories/claimRepository.js';import {documentStorage} from './storage/documentStorage.js';import {documentService} from './services/documentService.js';import {claimService} from './services/claimService.js';import {auditService} from './services/auditService.js';import {authenticate} from './auth/authenticate.js';import {authorize} from './auth/authorize.js';import {verifyToken} from './auth/mockAuth.js';import {cognitoVerifier} from './auth/cognitoAuth.js';import {request} from './utils/request.js';import {ok,response} from './utils/response.js';import {ApiError} from './utils/errors.js';
// export async function createApp(c=config()){const clients=c.mode==='aws'?await awsClients(c):{};const users=await userRepository(c,clients.db);const claims=claimService(await claimRepository(c,clients.db),documentService(await documentStorage(c,clients.s3)));const verify=c.mode==='local'?t=>verifyToken(t,c.secret):await cognitoVerifier(c);const audit=auditService(c);return async(action,event)=>{const req=request(event);let u;let result;let rule='AUTHORIZED';try{if(action==='health')return ok({status:'ok',mode:c.mode},c.origin);u=await authenticate(req,users,verify,event);authorize(u,action);if(action==='profile')result=ok(u,c.origin);else if(action==='download'){const b=await claims.download(u,req.claimId);result={statusCode:200,headers:{'Content-Type':'application/pdf','Content-Disposition':'attachment; filename="claim.pdf"','Cache-Control':'no-store','X-Content-Type-Options':'nosniff','Access-Control-Allow-Origin':c.origin},isBase64Encoded:true,body:b.toString('base64')};}else{const args=action==='submit'?[u,req.body()]:['review','decide'].includes(action)?[u,req.claimId,req.body()]:[u,req.claimId];result=ok(await claims[action](...args),c.origin,action==='submit'?201:200);}}catch(e){const status=e instanceof ApiError?e.status:500;rule=e instanceof ApiError?e.code:'INTERNAL_ERROR';result=response(status,{success:false,error:{code:rule,message:status===403?'Access denied':rule}},c.origin);}try{await audit(req,u,action,result.statusCode,rule);}catch{console.error('AUDIT_WRITE_FAILED');return response(503,{success:false,error:{code:'AUDIT_UNAVAILABLE'}},c.origin);}return result;};}
// let app;export async function invoke(action,event){app??=createApp();return (await app)(action,event);}



import { config } from './config/env.js';
import { awsClients } from './config/aws.js';

import { userRepository } from './repositories/userRepository.js';
import { claimRepository } from './repositories/claimRepository.js';

import { documentStorage } from './storage/documentStorage.js';
import { documentService } from './services/documentService.js';
import { claimService } from './services/claimService.js';
import { auditService } from './services/auditService.js';

import { authenticate } from './auth/authenticate.js';
import { authorize } from './auth/authorize.js';
import { verifyToken } from './auth/mockAuth.js';
import { cognitoVerifier } from './auth/cognitoAuth.js';

import { request } from './utils/request.js';
import { ok, response } from './utils/response.js';
import { ApiError } from './utils/errors.js';


// Initialize application
export async function createApp(c = config()) {

    // Initialize AWS clients
    const clients = c.mode === 'aws'
        ? await awsClients(c)
        : {};

    // Initialize user repository
    const users = await userRepository(c, clients.db);

    // Initialize claim and document services
    const claims = claimService(
        await claimRepository(c, clients.db),
        documentService(
            await documentStorage(c, clients.s3)
        )
    );

    // Configure authentication
    const verify = c.mode === 'local'
        ? t => verifyToken(t, c.secret)
        : await cognitoVerifier(c);

    // Initialize audit service
    const audit = auditService(c);


    // Process incoming requests
    return async (action, event) => {

        const req = request(event);

        let u;
        let result;
        let rule = 'AUTHORIZED';
        let phase = 'REQUEST_RECEIVED';

        try {

            // Public health endpoint
            if (action === 'health') {
                return ok({
                    status: 'ok',
                    mode: c.mode
                }, c.origin);
            }

            // Authenticate user
            phase = 'AUTHENTICATION';

            u = await authenticate(
                req,
                users,
                verify,
                event
            );

            // Authorize user
            phase = 'AUTHORIZATION';

            authorize(u, action);

            phase = 'ACTION_EXECUTION';

            // Return user profile
            if (action === 'profile') {

                result = ok(u, c.origin);

            }

            // Download PDF document
            else if (action === 'download') {

                const b = await claims.download(
                    u,
                    req.claimId
                );

                result = {
                    statusCode: 200,

                    headers: {
                        'Content-Type': 'application/pdf',

                        'Content-Disposition':
                            'attachment; filename="claim.pdf"',

                        'Cache-Control': 'no-store',

                        'X-Content-Type-Options': 'nosniff',

                        'Access-Control-Allow-Origin':
                            c.origin
                    },

                    isBase64Encoded: true,

                    body: b.toString('base64')
                };

            }

            // Process other claim operations
            else {

                const args = action === 'submit'
                    ? [u, req.body()]
                    : ['review', 'decide'].includes(action)
                        ? [u, req.claimId, req.body()]
                        : [u, req.claimId];

                result = ok(
                    await claims[action](...args),
                    c.origin,
                    action === 'submit' ? 201 : 200
                );

            }

        }

        // Handle application errors
        catch (e) {

            // NEW: Log unexpected runtime errors
            if (!(e instanceof ApiError)) {

                console.error(
                    'BACKEND_RUNTIME_ERROR',
                    JSON.stringify({
                        action: action,
                        phase: phase,

                        requestId:
                            event?.requestContext?.requestId,

                        errorName: e?.name,

                        errorCode: e?.code,

                        httpStatus:
                            e?.$metadata?.httpStatusCode,

                        awsRequestId:
                            e?.$metadata?.requestId,

                        attempts:
                            e?.$metadata?.attempts,

                        syscall: e?.syscall
                    })
                );

            }

            const status = e instanceof ApiError
                ? e.status
                : 500;

            rule = e instanceof ApiError
                ? e.code
                : 'INTERNAL_ERROR';

            result = response(
                status,
                {
                    success: false,
                    error: {
                        code: rule,

                        message: status === 403
                            ? 'Access denied'
                            : rule
                    }
                },
                c.origin
            );

        }


        // Record authorization and security audit logs
        try {

            await audit(
                req,
                u,
                action,
                result.statusCode,
                rule
            );

        }

        catch {

            console.error('AUDIT_WRITE_FAILED');

            return response(
                503,
                {
                    success: false,
                    error: {
                        code: 'AUDIT_UNAVAILABLE'
                    }
                },
                c.origin
            );

        }

        return result;

    };

}


// Reuse application across Lambda invocations
let app;

export async function invoke(action, event) {

    app ??= createApp();

    return (await app)(action, event);

}
