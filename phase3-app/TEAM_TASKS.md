# Team task board (Phase 3)

Rule from the assignment: AI may help with the APPLICATION side only. Database artifacts (SQL,
stored procedures, privileges, index decisions) and written explanations must be YOUR team's own work,
and every person must be able to explain what they submit. The template files tell you what to
write; they intentionally contain no finished SQL.

## Who does what (put real names in)
Split by workstream so each person can explain their own piece at the individual oral checkpoint.

| Person | Workstream | Files and tasks |
|---|---|---|
| Procedures and app: [Ethan] | Stored procedures (DONE), then running the app | Run the app against the procedures, click through both roles, trigger the three error cases (foreign key, unique, trigger rule), capture the app-layer evidence (allowed call, direct unauthorized call returning 403, application log) |
| Security: [Jackson] | Database access and least privilege | `db/privileges.sql`, `db/test_users.sql`; then the denied direct SELECT and DELETE demo and the `SHOW GRANTS` output |
| Performance and docs: [Thomas] | Independent of the app | Benchmark database, two `EXPLAIN ANALYZE` experiments (`performance/analysis_template.md`), updated ER diagram and schema documentation |

Notes
- The app cannot start until the Security person has created the two service accounts and one test user, so that is the first thing to finish.
- Everyone reads the five procedures once. The oral checkpoint is individual, so each person must be able to explain at least one procedure they did not write.
- If any procedure name, parameter order or returned column differs from `DB_CONTRACT.md`, tell the app owner so `src/` can be matched to it (`sp_auth_lookup` must return `id`, `email`, `password_hash`, `role`).
- Review in rotation: Security reviews the procedures, Performance reviews the privileges, Procedures/app reviews the experiments.
- Each person writes the report sections for what they built (see `docs/report_outline.md`).
- Whole team: practice the 15-20 minute demo.

## Order of work
1. [ ] Load schema, data, views, triggers, audit, and the Phase 2 procedure into a fresh database
2. [x] `db/procedures.sql`: the five procedures (written)
3. [x] `db/privileges.sql`: create the two service accounts and grants (Security)
4. [x] `db/test_users.sql`: add test users with real bcrypt hashes, roles `coord` and `desk` (Security)
5. [ ] Copy `.env.example` to `.env`, fill in the service-account credentials, `npm install`, `npm start`
6. [ ] Log in as each role and click through every feature; note anything that breaks
7. [ ] Trigger the three error cases and take screenshots (foreign key, unique, trigger rule)
8. [ ] Capture the authorized and unauthorized attempts (including a direct request to a restricted URL)
9. [ ] Do the direct-database denial demo (see the bottom of `db/privileges.sql`)
10. [ ] Benchmark dataset, then the two index experiments (`performance/analysis_template.md`)
11. [ ] Write the report (`docs/report_outline.md`), update the ERD, commit everything with your own name
12. [ ] Practice the 15-20 minute stakeholder demo

## Git
Every member must have real commits. Never commit `.env`. Check `git status` before each commit.