# Shared Supabase project — FirstInternships + Prepalyst only
Scope updated 2026-12-20: Unreserved and United Blackhorse are excluded. Do not touch their data or deployments.

## Current state
- Destination: existing active FirstInternships project. Its public tables, Auth users, Storage and API configuration remain unchanged.
- Source: restored Prepalyst project; status ACTIVE_HEALTHY. Exact source counts include 36 Auth.js users, 1,628 problems, 146 submissions, 6,298 problem relationships, and 19 Prisma migration-history rows. No Supabase Auth users or stored objects. Do not delete or pause it before successful data verification and cutover.
- Staged: private `prepalyst` schema in destination; 34 empty application tables plus the protected Prisma migration-history table reconstructed from the repository's Prisma SQL migrations with the private search path. No user/content data has been moved. Anonymous, authenticated and service API roles have no schema usage; RLS enabled on all 35 tables. Application index definitions match the recovered source; four array columns have tighter NOT NULL/default constraints in the current repo, and exact source null counts are zero. Original FirstInternships public tables and their API permissions remain unchanged.
- No live site connection strings or other production hosting configuration have been changed. A temporary private transfer mechanism was rejected by security review; no source export schema or temporary role was created. Explicit authorization required for account/credential data transfer.

## Isolation model
- FirstInternships stays in its existing public schema with all existing Supabase Auth IDs, policies, consent and resume storage routes unchanged.
- Prepalyst uses its own unexposed `prepalyst` schema, Auth.js identity tables and Prisma migration history. Account IDs, password hashes, sessions, questions, attempts and other product data must remain within it. Do not merge the two products' user identities.
- Prepalyst runtime must use a dedicated limited PostgreSQL login; both Prisma connection strings must specify the schema. Migration owner credentials are separate. Audit raw SQL assumptions and Prisma migrations (including the existing public-schema lockdown migration, which must never be replayed against FirstInternships' public schema).
- No service keys in client code. Review public security-definer RPCs and ensure the Prepalyst runtime role cannot access FirstInternships private tables, credentials or privileged operations. Preserve all existing FirstInternships consumer access.
- Shared storage/compute quotas, inactivity and outages are project-level. Keep Unreserved separate.

## Cutover gates
1. Wait for the original project restore, inventory source and compare table definitions, migration history, grants, extensions, dependencies, storage and counts without logging private rows or credentials.
2. Back up originals and validate a restore; confirm source and destination schema parity. Preserve exact stable IDs and constraints. Transfer user/content rows securely DB-to-DB, not through chat or source control. Restore Prisma migration history verbatim.
3. Verify exact table totals and row-content checksums, constraints, index/schema parity, separate roles and RLS. Test cross-product access and account-deletion isolation. Never overwrite FirstInternships rows or drop its public objects.
4. Freeze source writes for final delta, then update only Prepalyst Vercel pooled and direct database URLs using secure secret configuration. Verify canonical site, sign-in, progress and content. Roll back configuration to the previous DB if any gate fails.
5. Only after owner review and working-site verification, decide whether to pause or remove the old Prepalyst project. Until then retain originals and backup. No deletion is implied by this plan.
