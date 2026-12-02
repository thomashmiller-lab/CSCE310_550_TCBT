# TSI Advising App (CSCE 310 Phase 3): backend scaffold

## Setup
1. Install Node.js 18+.
2. `npm install`
3. Copy `.env.example` to `.env` and fill in the two service-account credentials and a long random `SESSION_SECRET`.
   `.env` is in `.gitignore`: never commit it.
4. Load the database as an admin, in this order: `db_schema.sql`, `data.sql`, `views.sql`, `triggers.sql`,
   `audit.sql`, `stored_procedure.sql`, `db/procedures.sql`, `db/privileges.sql`, `db/test_users.sql`.
   Replace the `CHANGE_ME` passwords in `privileges.sql` first, and use the same values in `.env`.
5. `npm start`, then open http://localhost:3000. On startup the server prints which MySQL account each pool authenticates as.

## Test accounts
These are throwaway passwords for the demo only. They are not used anywhere else.
Load `db/test_users.sql` as an admin (after `data.sql`) to create them.

| Email | Role | Password |
|---|---|---|
| coord1@tamu.edu | coord | coord-test-pass |
| coord2@tamu.edu | coord | coord-test-pass |
| desk1@tamu.edu | desk | desk-test-pass |
| desk2@tamu.edu | desk | desk-test-pass |

To make a new hash: `npm run hash -- "password"` (or `node scripts/hash-password.js "password"`).
The MySQL service-account passwords and `SESSION_SECRET` live only in your private `.env`, never here.

## Layout
- `src/db.js`: the two connection pools and the parameterized `run()` helper
- `src/auth.js`: login check and the route guards
- `src/roles.js`: role-access matrix
- `src/handler.js`, `src/dbErrors.js`, `src/logger.js`: error handling and the application log
- `src/server.js`: routes
- `src/validate.js`: input checks used by the routes
- `public/`: the front end (`index.html`, `app.js`)
- `scripts/hash-password.js`: makes bcrypt hashes for test users (`npm run hash -- "password"`)
- `TEAM_TASKS.md`: who does what and the order of work
- `db/`: `privileges.sql`, `procedures.sql`, `test_users.sql` 
- `performance/analysis_template.md`: Task II results template
- `docs/report_outline.md`: report sections and prompts
- `DB_CONTRACT.md`: what the database team must provide
- `ROUTES.md`: every route, how login works, and what is still to build

## Rules for everyone on the team
- Every query uses `?` placeholders through `run()`. Never build SQL with string concatenation.
- The browser never talks to MySQL. Credentials only live in `.env`.
- Every function must have a comment you can explain out loud at the demo.
