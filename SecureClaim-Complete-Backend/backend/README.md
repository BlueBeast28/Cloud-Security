# SecureClaim backend

Node.js 22+ ES modules; API Gateway REST proxy events, Lambda handlers, DynamoDB, Cognito, S3 SSE-KMS. Local mode uses JSON files, filesystem PDFs, HS256 tokens and scrypt password hashes (Node built-ins). No cloud resources are created. Local storage is single-process only; stop the server before seeding/resetting.

## macOS setup
From the project root:
```sh
cd backend
cp .env.example .env
openssl rand -hex 32
openssl rand -hex 16
```
Put the first generated value in JWT_SECRET and the second in DEMO_PASSWORD in `.env` using your editor. Never commit this file. Local mode needs no external packages. For AWS adapters install dependencies with `npm install` from the project root (or backend if standalone); npm generates the lockfile. The delivery environment could not resolve registry.npmjs.org, so no fabricated lockfile is included.
```sh
npm run seed
npm run dev
```
In a separate terminal:
```sh
curl http://127.0.0.1:3001/api/v1/health
npm test --prefix backend
```
The second command assumes the project root. From backend use `npm test`. To reset, stop the server and run `npm run reset -- --confirm`, then `npm run seed`.

## Accounts
All use your DEMO_PASSWORD. Emails end in `@example.test`: claimant-a1, claimant-a2, claimant-b1, reviewer-a, reviewer-b, officer-a, officer-b. A is T001 ABC Technologies; B is T002 XYZ Technologies. Provisioning is controlled; no public registration or role assignment API.

## API
Base: http://127.0.0.1:3001/api/v1. JSON requests; protected routes require Authorization: Bearer TOKEN. Login is local only.
```sh
BASE=http://127.0.0.1:3001/api/v1
read -s 'PW?Demo password: '; echo
TOKEN=$(node -e 'console.log(JSON.stringify({email:"claimant-a1@example.test",password:process.argv[1]}))' "$PW" | curl -fsS "$BASE/auth/login" -H 'Content-Type: application/json' -d @- | node -pe 'JSON.parse(require("fs").readFileSync(0,"utf8")).data.accessToken')
unset PW
curl "$BASE/users/me" -H "Authorization: Bearer $TOKEN"
curl "$BASE/claims" -H "Authorization: Bearer $TOKEN"
curl "$BASE/claims/CLM-001" -H "Authorization: Bearer $TOKEN"
curl "$BASE/claims" -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d '{"insuranceType":"VEHICLE","claimAmount":75000,"description":"Synthetic repair"}'
```
For a PDF, use a synthetic PDF named sample.pdf in the current directory:
```sh
node -e 'console.log(JSON.stringify({insuranceType:"HEALTH",claimAmount:500,description:"Synthetic expense",document:{filename:"sample.pdf",base64:require("fs").readFileSync("sample.pdf").toString("base64")}}))' | curl "$BASE/claims" -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d @-
```
Set CLAIM_ID to the returned claimId. Download: `curl -f "$BASE/claims/$CLAIM_ID/document" -H "Authorization: Bearer $TOKEN" -o claim.pdf`. Obtain a reviewer token using the login command with reviewer-a email; set REVIEWER_TOKEN. Obtain officer-a token similarly and set OFFICER_TOKEN.
```sh
curl "$BASE/claims/$CLAIM_ID/review" -H "Authorization: Bearer $REVIEWER_TOKEN" -H 'Content-Type: application/json' -d '{}'
curl "$BASE/claims/$CLAIM_ID/decision" -H "Authorization: Bearer $OFFICER_TOKEN" -H 'Content-Type: application/json' -d '{"outcome":"APPROVED","notes":"Synthetic evidence reviewed"}'
```
Use REJECTED for rejection. GET /health is public; POST /auth/login local only; GET /users/me and all six claim routes protected. Successful JSON: `{"success":true,"data":{...}}`; errors: `{"success":false,"error":{"code":"RESOURCE_DENIED","message":"Access denied"}}`. Statuses 200,201,400,401,403,404,409,413,415,429,500,503. PDF download returns binary over HTTP, base64 proxy response from Lambda.

## File map
config: environment, constants, SDK clients. auth: token verification, trusted identity, policy. repositories: local JSON and DynamoDB adapters. storage: local files and S3. services: claims, documents, audit. validators: strict fields, PDF, claim input. handlers: eight Lambda entry points. utils: errors, requests, responses, logs. local: HTTP simulator, routing, login and rate limiter. app.js composes adapters and security pipeline. scripts seed/reset; tests exercise application and HTTP behavior; data generated locally.

## AWS later (not deployed)
AppUsers PK userId (Cognito sub), tenantId, email, role, status, createdAt. Claims PK claimId, tenantId, claimantId, insuranceType, claimAmount, description, documentKey, status, reviewerId, officerId, decision, createdAt, updatedAt. TenantIndex PK tenantId SK createdAt; ClaimantIndex PK claimantId SK createdAt; project ALL. Query indexes, never Scan. Conditional updates check tenant and prior status. Enable KMS, PITR and deletion protection. Provision Cognito users with MFA, 15-minute access tokens, map sub to trusted AppUsers records. Disable open registration. REST API Lambda proxy integration: map routes to corresponding src/handlers/*.handler; configure application/pdf binary media type and CORS OPTIONS; use Cognito authorizer with appropriate access-token scopes. Set APP_MODE=aws, AWS_REGION, APP_USERS_TABLE, CLAIMS_TABLE, DOCUMENT_BUCKET, KMS_KEY_ARN, COGNITO_USER_POOL_ID, COGNITO_CLIENT_ID, FRONTEND_ORIGIN. Never deploy local server/login/seed. Cognito verifier requires JWKS access on cold start/key rotation: use a reviewed key-distribution design or API Gateway trusted authorizer integration before isolated VPC deployment; no default internet route is assumed. This is an unresolved deployment prerequisite.
IAM: AppUsers GetItem; Claims GetItem, Query on named indexes, PutItem for submit, UpdateItem for review/decision; S3 PutObject/DeleteObject for submit cleanup, GetObject for download on document prefix; KMS GenerateDataKey for uploads and Decrypt for downloads, scoped key and via-service conditions; CloudWatch Logs permissions; VPC ENI permissions if attached. Scope roles by handler. Bucket block public access, TLS-only, SSE-KMS, versioning; gateway endpoints for S3 and DynamoDB. Configure API throttling and protected CloudTrail/audit monitoring separately. No AWS controls are verified here.

## Limitations and troubleshooting
PDF checks are signature/trailer and size checks, not malware scanning or full PDF parsing. Local rate limiting is per-process/IP, not distributed. Local audit files are mutable; a write failure can occur after a successful state change. S3 and DynamoDB writes are not atomic; ambiguous failures may require reconciliation. GSI listings are eventually consistent and currently unpaginated at API level; suitable only for small demo datasets. Local JWTs cannot be revoked individually. Health checks process readiness only. If port 3001 is busy use `lsof -iTCP:3001 -sTCP:LISTEN` or change PORT. If login fails reseed after checking DEMO_PASSWORD. If npm DNS fails, check network and retry; local tests require no npm dependencies. AWS errors require checking IAM, key policy, table/index names and endpoint routing. Do not expose secrets in logs.
