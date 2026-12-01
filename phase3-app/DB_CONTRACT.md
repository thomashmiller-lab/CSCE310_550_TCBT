# Database contract (what the backend expects the database team to provide)

The backend calls ONLY these objects. The database owner writes them (and `privileges.sql`). If the
team picks different names, change them here and in `src/server.js` / `src/auth.js` together.

## Service accounts (privileges.sql)
| Account | Pool | Needs |
|---|---|---|
| app user | `appPool` | SELECT on `v_hold_desk`; EXECUTE on the procedures below. No base-table access. |
| report user | `reportPool` | SELECT on `v_tsi_compliance` only. |

## Procedures the app calls
| Procedure | Called by | Expected behavior |
|---|---|---|
| `sp_auth_lookup(email)` | login | Returns one row: `id`, `email`, `password_hash`, `role`. Nothing else. |
| `sp_lift_hold(hold_id, resolved_date)` | `POST /api/holds/:id/lift` | Lifts the hold; `resolved_date` may be NULL (use today). |
| `sp_place_deadline_holds(as_of, default_advisor_id, OUT placed)` | `POST /api/holds/place-overdue` | Already exists from Phase 2. |
| `sp_add_advising_note(student_id, advisor_id, note_text)` | `POST /api/notes` | Inserts a note (sets creation time). A bad student or advisor id should surface as a foreign key error. |
| `sp_create_student(user_id, name, major_id, enrollment)` | `POST /api/students` | Inserts a student. A repeated `user_id` should surface as a unique error. |
| `sp_change_student_major(student_id, major_id)` | `PUT /api/students/:id/major` | Changes the major. Decide whether it should also record the old major in `major_history` (it probably should, inside the same procedure). |

## Views the app reads
`v_hold_desk` (app pool) and `v_tsi_compliance` (report pool), both from Phase 2. If a route needs
other columns, change the view, not the grants.

## Trigger/procedure messages
`src/dbErrors.js` maps the exact `SIGNAL` message texts from your triggers and procedures to friendly
text. If you change a message, update that file.

## Data the app needs in data.sql
- Real bcrypt hashes for test users (the Phase 2 `hash_...` values are placeholders). Make them with
  `node scripts/hash-password.js "test-password"`.
- Users whose `role` is `coord` or `desk` (see `src/roles.js`).
