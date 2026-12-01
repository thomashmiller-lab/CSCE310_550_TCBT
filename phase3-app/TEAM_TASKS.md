# Team task board (Phase 3)

Rule from the assignment: AI may help with the APPLICATION side only. Database artifacts (SQL,
stored procedures, privileges, index decisions) and written explanations must be YOUR team's own work,
and every person must be able to explain what they submit. The template files below tell you what to
write; they intentionally contain no finished SQL.

## Who does what (suggested; change names)
| Area | Owner | Files |
|---|---|---|
| Database security and procedures | [name] | `db/privileges.sql`, `db/procedures.sql`, `db/test_users.sql` |
| App: run it, fix bugs, polish | [name] | `src/`, `public/` |
| Performance and report | [name] | `performance/`, `docs/report_outline.md` |

Everyone: read all the templates once, and review each other's work before the demo.

## Order of work
1. [X] Load schema, data, views, triggers, audit, and the Phase 2 procedure into a fresh database
2. [X] `db/procedures.sql`: write the five procedures (the app routes call them)
3. [ ] `db/privileges.sql`: create the two service accounts and grants
4. [ ] `db/test_users.sql`: add test users with real bcrypt hashes (roles `coord` and `desk`)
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
