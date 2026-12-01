/**
 * server.js - Express application: startup, session, and routes.
 *
 * Request flow:
 *   login -> app pool looks up the hash -> bcrypt check -> session holds { id, email, role }
 *   protected request -> requirePermission (role check) -> validate input -> run on the pool for that operation
 *
 * Which pool each route uses:
 *   reporting reads  -> reportPool (SELECT on reporting views only)
 *   everything else  -> appPool    (approved views + stored procedures; writes ONLY via procedures)
 */
require('dotenv').config();
const path = require('path');
const express = require('express');
const session = require('express-session');
const { appPool, reportPool, run, verifyPools } = require('./db');
const { authenticate, requireLogin, requirePermission } = require('./auth');
const { handle } = require('./handler');
const { httpError } = require('./dbErrors');
const { requireId, requireDate, requireText, optionalText } = require('./validate');

if (!process.env.SESSION_SECRET) {
  throw new Error('SESSION_SECRET is not set. Copy .env.example to .env and fill it in.');
}

const app = express();
app.use(express.json());
app.use(session({
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
  cookie: {
    httpOnly: true,                              // JavaScript in the browser cannot read the cookie
    sameSite: 'lax',
    secure: process.env.COOKIE_SECURE === 'true', // set true when served over HTTPS
    maxAge: 1000 * 60 * 60,                      // 1 hour
  },
  // NOTE: default MemoryStore is fine for a prototype only (listed under "does not do" in the report).
}));
app.use(express.static(path.join(__dirname, '..', 'public'))); // the front end (static files)

// =====================================================================
// Authentication
// =====================================================================
app.post('/api/login', handle('login', async (req) => {
  const { email, password } = req.body || {};
  if (typeof email !== 'string' || typeof password !== 'string' || !email || !password) {
    throw httpError(400, 'Email and password are required.');
  }
  req.logUser = email; // so a failed login is logged against the email that was tried (never the password)
  const user = await authenticate(email, password);
  if (!user) throw httpError(401, 'Invalid email or password.');
  // new session id at login, to prevent session fixation
  await new Promise((resolve, reject) => req.session.regenerate((e) => (e ? reject(e) : resolve())));
  req.session.user = user;
  return { email: user.email, role: user.role };
}));

app.post('/api/logout', requireLogin, handle('logout', async (req) => {
  await new Promise((resolve) => req.session.destroy(() => resolve()));
}));

app.get('/api/me', requireLogin, (req, res) => res.json(req.session.user));

// =====================================================================
// Coordinator reports (reportPool: the read-only reporting account)
// All three read the v_tsi_compliance view; ?asOf=YYYY-MM-DD is the date used for deadline checks.
// =====================================================================

// Report 1: students not yet compliant. Search/filter: optional ?major=... (exact match).
app.get('/api/reports/compliance', requirePermission('report:compliance'),
  handle('report_compliance', async (req) => {
    const major = optionalText(req.query.major);
    return run(reportPool,
      `SELECT student_id, student_name, major, enrollment, waiver_expires,
              areas_not_met, open_areas, active_holds
       FROM v_tsi_compliance
       WHERE areas_not_met > 0 AND (? IS NULL OR major = ?)
       ORDER BY waiver_expires, student_id`,
      [major, major]);
  }));

// Report 2: not compliant AND waiver expires within 6 months of asOf (early warning).
app.get('/api/reports/early-warning', requirePermission('report:early_warning'),
  handle('report_early_warning', async (req) => {
    const asOf = requireDate(req.query.asOf, 'asOf');
    return run(reportPool,
      `SELECT student_id, student_name, major, waiver_expires, areas_not_met, open_areas
       FROM v_tsi_compliance
       WHERE areas_not_met > 0
         AND waiver_expires >= ?
         AND waiver_expires < DATE_ADD(?, INTERVAL 6 MONTH)
       ORDER BY waiver_expires, student_id`,
      [asOf, asOf]);
  }));

// Report 3: past the deadline, not compliant, and NO active hold (students who slipped through).
app.get('/api/reports/missing-holds', requirePermission('report:missing_holds'),
  handle('report_missing_holds', async (req) => {
    const asOf = requireDate(req.query.asOf, 'asOf');
    return run(reportPool,
      `SELECT student_id, student_name, major, waiver_expires, areas_not_met, open_areas
       FROM v_tsi_compliance
       WHERE areas_not_met > 0 AND waiver_expires < ? AND active_holds = 0
       ORDER BY student_id`,
      [asOf]);
  }));

// =====================================================================
// Holds, shared by coordinator and hold desk (appPool: approved view + stored procedures)
// =====================================================================

// Search/filter: optional ?name=... partial match on the student's name.
app.get('/api/holds', requirePermission('holds:view'),
  handle('holds_list', async (req) => {
    const name = optionalText(req.query.name);
    return run(appPool,
      `SELECT hold_id, student_name, reason, placement_date, resolved_date, is_active
       FROM v_hold_desk
       WHERE (? IS NULL OR student_name LIKE CONCAT('%', ?, '%'))
       ORDER BY is_active DESC, placement_date, hold_id`,
      [name, name]);
  }));

// Lift one hold. The write goes through a stored procedure, not a direct UPDATE on the base table.
app.post('/api/holds/:id/lift', requirePermission('holds:lift'),
  handle('hold_lift', async (req) => {
    const holdId = requireId(req.params.id, 'Hold id');
    const resolvedDate = req.body && req.body.resolvedDate ? requireDate(req.body.resolvedDate, 'resolvedDate') : null;
    await run(appPool, 'CALL sp_lift_hold(?, ?)', [holdId, resolvedDate]);
    return { lifted: holdId };
  }));

// Multi-step workflow (coordinator only): place holds for every overdue, non-compliant student.
// OUT parameters live in the connection's session, so we need ONE connection for both statements.
app.post('/api/holds/place-overdue', requirePermission('holds:place_bulk'),
  handle('holds_place_overdue', async (req) => {
    const body = req.body || {};
    const asOf = requireDate(body.asOf, 'asOf');
    const advisorId = requireId(body.defaultAdvisorId, 'Default advisor id');
    const conn = await appPool.getConnection();
    try {
      await conn.execute('CALL sp_place_deadline_holds(?, ?, @placed)', [asOf, advisorId]);
      const [rows] = await conn.query('SELECT @placed AS placed');
      return { holdsPlaced: rows[0].placed };
    } finally {
      conn.release(); // ALWAYS return the connection to the pool
    }
  }));

// =====================================================================
// Hold-desk-only routes (the coordinator is denied these)
// =====================================================================

// The desk worker's queue: active holds, oldest first.
app.get('/api/desk/queue', requirePermission('desk:queue'),
  handle('desk_queue', async () =>
    run(appPool,
      `SELECT hold_id, student_name, reason, placement_date
       FROM v_hold_desk
       WHERE is_active = 1
       ORDER BY placement_date, hold_id`)));

// Recently lifted holds, newest first.
app.get('/api/desk/history', requirePermission('desk:history'),
  handle('desk_history', async () =>
    run(appPool,
      `SELECT hold_id, student_name, placement_date, resolved_date
       FROM v_hold_desk
       WHERE is_active = 0
       ORDER BY resolved_date DESC, hold_id
       LIMIT 20`)));

// =====================================================================
// Create / edit records (coordinator only). Every write calls a stored procedure.
// These are also the easiest places to trigger the error cases for the demo:
//   - unknown studentId/advisorId/majorId  -> foreign key error (1452)
//   - a userId that already has a student  -> unique error (1062)
// =====================================================================

// Create an advising note.
app.post('/api/notes', requirePermission('notes:create'),
  handle('note_create', async (req) => {
    const b = req.body || {};
    const studentId = requireId(b.studentId, 'Student id');
    const advisorId = requireId(b.advisorId, 'Advisor id');
    const noteText = requireText(b.noteText, 'Note text', 500); // note_text is varchar(500)
    await run(appPool, 'CALL sp_add_advising_note(?, ?, ?)', [studentId, advisorId, noteText]);
    return { created: true };
  }));

// Create a student record (for an existing user account).
app.post('/api/students', requirePermission('students:create'),
  handle('student_create', async (req) => {
    const b = req.body || {};
    const userId = requireId(b.userId, 'User id');
    const name = requireText(b.name, 'Name', 50);                 // name is varchar(50)
    const majorId = requireId(b.majorId, 'Major id');
    const enrollment = requireDate(b.enrollment, 'Enrollment date');
    await run(appPool, 'CALL sp_create_student(?, ?, ?, ?)', [userId, name, majorId, enrollment]);
    return { created: true };
  }));

// Edit: change a student's major.
app.put('/api/students/:id/major', requirePermission('students:edit'),
  handle('student_change_major', async (req) => {
    const studentId = requireId(req.params.id, 'Student id');
    const majorId = requireId((req.body || {}).majorId, 'Major id');
    await run(appPool, 'CALL sp_change_student_major(?, ?)', [studentId, majorId]);
    return { updated: studentId };
  }));

// =====================================================================
// Startup
// =====================================================================
const port = Number(process.env.PORT || 3000);
verifyPools()
  .then((accounts) => {
    console.log('Connected. Pools authenticate as:', accounts);
    app.listen(port, () => console.log(`Listening on http://localhost:${port}`));
  })
  .catch((err) => {
    console.error('Could not connect to MySQL with the service accounts in .env:', err.code || err.message);
    process.exit(1);
  });
