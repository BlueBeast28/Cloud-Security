# SecureClaim

Secure multi-tenant insurance claims system for an M.Tech cloud security project. React/Vite frontend (existing, not included in this backend delivery) calls API Gateway-compatible Node.js handlers. Local development uses JSON, signed JWTs and private filesystem storage; target AWS uses Cognito, Lambda, DynamoDB, S3 and KMS. See [backend README](backend/README.md) for full architecture, setup, accounts, endpoint examples, PDF transfer, tests, reset, IAM, AWS configuration and troubleshooting.

Merge backend files into your existing project after backing up local data and configuration. Do not overwrite an existing frontend. Node.js 22+ required. From backend: `cp .env.example .env`, configure generated secrets, `npm run seed`, `npm run dev`, `npm test`. For AWS dependencies use npm install to generate the lockfile. Local tests do not require AWS or installed dependencies. No AWS deployment has been performed.
