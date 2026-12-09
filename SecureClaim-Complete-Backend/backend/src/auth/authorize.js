import {tenants} from '../config/constants.js';
import {permissions} from './permissions.js';
import {fail} from '../utils/errors.js';
export function authorize(user,action,claim){if(!user||user.status!=='ACTIVE'||!Object.hasOwn(tenants,user.tenantId)||!Object.hasOwn(permissions,user.role)||!permissions[user.role].includes(action))fail(403,'ROLE_DENIED');if(claim&&(claim.tenantId!==user.tenantId||(user.role==='CLAIMANT'&&claim.claimantId!==user.userId)))fail(403,'RESOURCE_DENIED');}
