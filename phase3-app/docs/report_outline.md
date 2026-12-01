# Final report outline (Phase 3)

Each section below is a deliverable from the assignment. The PROMPTS are there to help you write; the
answers must be your team's own words. Evidence = screenshots/logs you capture while testing.

| Section | Owner | Done |
|---|---|---|
| 1. Latest schema documentation and ER diagram | [name] | [ ] |
| 2. Files: schema.sql, data.sql, privileges.sql, performance-data generator (list them) | [name] | [ ] |
| 3. Setup and run instructions (see README.md) | [name] | [ ] |
| 4. Environment variables / configuration (names only, no secrets; see .env.example) | [name] | [ ] |
| 5. Role-access matrix + evidence of allowed and denied attempts | [name] | [ ] |
| 6. Architecture explanation | [name] | [ ] |
| 7. "What this prototype does not do" | [name] | [ ] |
| 8. Query optimization experiments (from performance/analysis_template.md) | [name] | [ ] |
| 9. Service accounts, pools, pool size, least-privilege justification | [name] | [ ] |
| 10. Error-handling evidence (3 cases) and application log sample | [name] | [ ] |

## Prompts

**Role-access matrix (5):** a table: role | allowed functions | restricted functions. Start from the
matrix in `src/roles.js`. Evidence needed: (a) an authorized call that works; (b) an unauthorized call
made directly to the URL (curl/Postman, not a hidden button) that returns 403; (c) the direct MySQL
denial demo from `db/privileges.sql` (denied SELECT and DELETE on a base table).

**Architecture (6):** cover, in your own words: how login works, what the session holds (and what it must
never hold), the two service accounts, the two pools and their sizes, how each route chooses a pool, and
how a protected request flows from browser to MySQL and back. A diagram helps.

**Service accounts (9):** for each account: its name, the pool/config that uses it, the pool size, and why
its privileges are enough but no broader.

**Does-not-do (7):** think about these and add your own: where sessions are stored, login attempt limits,
CSRF protection, HTTPS, password reset, audit of who changed records at the application level, how
role names are assigned to users, how the app behaves with much more data, what production would need.

**Error handling (10):** for each of the three cases (foreign key, unique, trigger/business rule): the
action you took, the user-facing message (screenshot), and the matching line in the application log.
