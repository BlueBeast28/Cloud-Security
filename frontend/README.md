# SecureClaim frontend

React/Vite insurance workspace for Claimants, Reviewers and Officers. The existing Node Lambda-compatible backend enforces all access decisions. The frontend never supplies tenant, owner or role when submitting a claim. Use synthetic data only.

## Local setup (macOS)

Requires Node 22+, npm and the existing SecureClaim backend. From the project root, start the backend in a separate terminal:

```sh
cd backend
npm run dev
```

Configure and seed the backend first using its README if not already done. Then in another terminal, from the project root:

```sh
cd frontend
cp .env.example .env
npm install
npm run dev
```

Open http://localhost:5173. Backend URL is http://localhost:3001/api/v1. The backend CORS origin must be http://localhost:5173. Use the password configured in backend DEMO_PASSWORD when seeding. Accounts: claimant-a1, claimant-a2, claimant-b1, reviewer-a, reviewer-b, officer-a, officer-b (each with @example.test). No passwords are bundled.

## Structure

- public/logo.svg: brand icon.
- src/api: Axios client, login, profile and six claim operations.
- src/auth: local login and Cognito OIDC adapter.
- src/context and hooks: in-memory session, expiry and claim retrieval.
- src/components: layout, navigation, tables, filters, guards and feedback.
- src/pages: login, callback, dashboard, submit, list, review, approval, detail, profile and error pages.
- src/styles: variables, global, layout, components, authentication, dashboard, claims and responsive CSS.
- src/utils: roles, formatting and validation.
- App.jsx: route definitions; main.jsx: React entry point.

## API contract

POST /auth/login returns data.accessToken and data.expiresIn. GET /users/me retrieves trusted profile. GET /claims returns an array. POST /claims accepts insuranceType HEALTH or VEHICLE, numeric claimAmount, description and optional document {filename,base64}. PDF maximum 2 MiB. GET /claims/:id retrieves a record; GET /claims/:id/document downloads binary PDF. POST /claims/:id/review accepts {}; POST /claims/:id/decision accepts {outcome,notes}, outcome APPROVED or REJECTED. All protected calls use Bearer access tokens. No multipart upload.

## Cognito (future AWS configuration)

Set VITE_AUTH_MODE=cognito, VITE_API_URL to the deployed REST API base including stage and /api/v1, VITE_COGNITO_AUTHORITY to the HTTPS user pool issuer, VITE_COGNITO_DOMAIN to the HTTPS managed login domain, VITE_COGNITO_CLIENT_ID to the public app client ID. Set VITE_COGNITO_SCOPE to the configured scopes including any API resource scope required by API Gateway. Configure a public app client without secret, authorization code with PKCE, callback origin/auth/callback and logout origin/login (replace origin with actual scheme and host). Provision users in Cognito and matching AppUsers records keyed by sub. Configure API Gateway CORS, binary PDF responses, access-token authorization and backend AWS mode. Configure static hosting SPA fallback. Cognito has not been live-tested. Tokens remain in memory; refresh requires sign-in again. OAuth transaction state uses sessionStorage. Logout clears local state and redirects to Cognito logout; already issued access tokens may remain valid until expiry. Never put secrets in VITE_ variables.

## Build and manual verification

```sh
npm run build
npm run preview
```

Preview uses a different origin by default; configure backend CORS for it if testing preview. No automated browser tests are bundled. Test login with each role, logout, direct protected route, submit with and without PDF, list, detail, download, reviewer transition, officer decision, invalid file and expired session. Verify cross-tenant and ownership denial directly against backend. Review and approval queues link to detail pages for actions. Check mobile layout with browser developer tools.

## Troubleshooting

Network error: check backend health and CORS. 401: sign in again; verify seeded password. 403: backend denied access. 409: claim changed; refresh. 429: wait for rate limit. Port 5173 busy: stop the other server. npm DNS errors: check network and registry then retry npm install. Missing Cognito config: remain in local mode until cloud configuration is ready.
