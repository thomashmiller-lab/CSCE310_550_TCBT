# Routes guide (for the whole team)

## Is this required?
The routes themselves are required: login, at least two roles, at least two role-specific protected
routes per role, search/filtering, create/edit, one multi-step workflow, and three Phase 2 reports.
This file is NOT graded, but it helps everyone explain the design and feeds the report's
architecture section and role-access matrix.

All routes live in `src/server.js`. Role permissions live in `src/roles.js`.

## Routes
| Route | Roles | DB pool | What it does |
|---|---|---|---|
| `POST /api/login` | anyone | app | Checks email and password, creates a session with email and role |
| `POST /api/logout` | logged in | none | Destroys the session |
| `GET /api/me` | logged in | none | Shows who the session says you are |
| `GET /api/reports/compliance` | coord | report | Non-compliant students; optional `?major=` |
| `GET /api/reports/early-warning?asOf=` | coord | report | Non-compliant, waiver expires within 6 months |
| `GET /api/reports/missing-holds?asOf=` | coord | report | Past deadline, non-compliant, no active hold |
| `POST /api/holds/place-overdue` | coord | app | Multi-step workflow: calls `sp_place_deadline_holds` |
| `POST /api/notes` | coord | app | Create advising note (procedure) |
| `POST /api/students` | coord | app | Create student (procedure) |
| `PUT /api/students/:id/major` | coord | app | Change a student's major (procedure) |
| `GET /api/holds` | coord, desk | app | Holds from `v_hold_desk`; optional `?name=` search |
| `POST /api/holds/:id/lift` | coord, desk | app | Lift a hold via `sp_lift_hold` |
| `GET /api/desk/queue` | desk | app | Active holds, oldest first |
| `GET /api/desk/history` | desk | app | Recently lifted holds |

Each role has at least two role-specific routes: coord has the reports, workflow and record editing; desk has the queue and history.

## How a protected request flows
1. `requirePermission('...')` checks the session and the role matrix. Not logged in gives `401`; wrong role gives `403 Access denied` plus a `denied` line in the log. The database is not touched.
2. The route validates its inputs (`src/validate.js`).
3. It runs a `?`-parameterized query or a stored procedure through the pool for that operation.
4. A MySQL error becomes a friendly message; the full error goes to the log.

## Login and logout, step by step
`POST /api/login`
1. Reject the request unless `email` and `password` are non-empty strings.
2. Remember the email for the log (never the password).
3. `authenticate()` in `auth.js` calls `sp_auth_lookup(?)` on the app pool and takes the first row.
4. If the email is unknown, it still compares against a dummy hash so timing does not reveal which emails exist.
5. `bcrypt.compare` checks the password. A wrong password and an unknown email both give `401 Invalid email or password`.
6. On success, `session.regenerate` makes a new session id (prevents session fixation), then the session stores `{ id, email, role }`. No passwords or database credentials go in the session.
7. The browser gets an `httpOnly`, `sameSite=lax` cookie that lasts 1 hour.

`POST /api/logout`: `requireLogin`, then `session.destroy`. The old cookie now matches nothing. It never touches the database.

## Front end
`public/index.html` and `public/app.js` are served by Express. The page shows sections by role, but that is
only a convenience: the server rejects restricted requests no matter what the page shows.

## Still to build (database side, owned by the database person)
| Item | Why |
|---|---|
| `privileges.sql` (two service accounts) | The app cannot start without them |
| `sp_auth_lookup`, `sp_lift_hold`, `sp_add_advising_note`, `sp_create_student`, `sp_change_student_major` | Routes call them (see `DB_CONTRACT.md`) |
| Test users with bcrypt hashes and roles `coord` / `desk` | Needed for any login or demo |

## Template for adding a route
```js
app.post('/api/example/:id', requirePermission('example:do'),   // permission added in src/roles.js
  handle('example_do', async (req) => {                          // handle() logs and maps errors
    const id = requireId(req.params.id, 'Id');                   // validate input first
    await run(appPool, 'CALL sp_example(?)', [id]);              // ALWAYS use ? placeholders
    return { done: id };                                         // sent back as JSON
  }));
```

## Test with curl (once the database pieces exist)
```
curl -i -c cookies.txt -X POST http://localhost:3000/api/login \
  -H "Content-Type: application/json" -d '{"email":"user@tamu.edu","password":"..."}'
curl -b cookies.txt http://localhost:3000/api/me
curl -b cookies.txt http://localhost:3000/api/holds
curl -b cookies.txt -X POST http://localhost:3000/api/logout
```

## Demo mapping
- Authorized: a `desk` user lifts a hold.
- Unauthorized: the same user requests `POST /api/holds/place-overdue` (or `GET /api/reports/compliance`) directly with curl or Postman. Expect `403` and a `denied` log line.
- Error cases: a second active hold (trigger rule), a note for a student that does not exist (foreign key), a student created for a `user_id` that already has one (unique).
