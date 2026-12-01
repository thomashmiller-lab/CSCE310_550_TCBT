/**
 * auth.js - authentication (who is this?) and authorization checks (may they do this?).
 *
 * Authentication: email + password. The password hash is fetched through an approved stored
 * procedure (sp_auth_lookup) using the app pool, then verified with bcrypt.
 * The session stores the human user's identity and role. It never holds database credentials.
 */
const bcrypt = require('bcrypt');
const { appPool, run } = require('./db');
const { can } = require('./roles');
const { log } = require('./logger');

// Compared against when the email is unknown, so "no such user" takes about as long as "wrong password".
const DUMMY_HASH = bcrypt.hashSync('not-a-real-password', 10);

/**
 * Returns { id, email, role } if the credentials are valid, otherwise null.
 * The stored procedure must return ONLY what authentication needs (id, email, password_hash, role).
 */
async function authenticate(email, password) {
  const rows = await run(appPool, 'CALL sp_auth_lookup(?)', [email]);
  const user = rows[0] && rows[0][0]; // first result set, first row
  const hash = user ? user.password_hash : DUMMY_HASH;
  const matches = await bcrypt.compare(password, hash);
  if (!user || !matches) return null;
  return { id: user.id, email: user.email, role: user.role };
}

/** Route guard: must be logged in. */
function requireLogin(req, res, next) {
  if (!req.session || !req.session.user) {
    return res.status(401).json({ error: 'Please log in first.' });
  }
  next();
}

/**
 * Route guard: logged in AND the user's role has this permission.
 * Runs BEFORE the protected operation, on the server. Hiding a button in the UI is not enough.
 */
function requirePermission(permission) {
  return (req, res, next) => {
    const user = req.session && req.session.user;
    if (!user) return res.status(401).json({ error: 'Please log in first.' });
    if (!can(user.role, permission)) {
      log({ user: user.email, role: user.role, operation: permission, outcome: 'denied' });
      return res.status(403).json({ error: 'Access denied.' });
    }
    next();
  };
}

module.exports = { authenticate, requireLogin, requirePermission };
