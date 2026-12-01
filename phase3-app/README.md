# TSI Advising App (CSCE 310 Phase 3): backend scaffold

## Setup
1. Install Node.js 18+.
2. `npm install`
3. Copy `.env.example` to `.env` and fill in the two service-account credentials and a long random `SESSION_SECRET`.
   `.env` is in `.gitignore`: never commit it.
4. Load the database (schema, data, views, procedures) and run `privileges.sql` as an admin.
5. `npm start`, then open http://localhost:3000. On startup the server prints which MySQL account each pool authenticates as.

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
- `db/`: TEMPLATES for `privileges.sql`, `procedures.sql`, `test_users.sql` (the team writes the SQL)
- `performance/analysis_template.md`: Task II results template
- `docs/report_outline.md`: report sections and prompts
- `DB_CONTRACT.md`: what the database team must provide
- `ROUTES.md`: every route, how login works, and what is still to build

## Rules for everyone on the team
- Every query uses `?` placeholders through `run()`. Never build SQL with string concatenation.
- The browser never talks to MySQL. Credentials only live in `.env`.
- Every function must have a comment you can explain out loud at the demo.
