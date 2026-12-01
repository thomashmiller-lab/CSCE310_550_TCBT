/**
 * handler.js - wraps every route so errors and logging are handled the same way everywhere.
 *
 * handle('operation_name', async (req, res) => data)
 *   success -> logs "success", responds with the returned data as JSON
 *   failure -> logs the FULL error for debugging, responds with a safe message only
 */
const { toUserMessage } = require('./dbErrors');
const { log } = require('./logger');

function handle(operation, fn) {
  return async (req, res) => {
    const sessionUser = req.session && req.session.user;
    const who = () => req.logUser || (sessionUser && sessionUser.email) || 'anonymous';
    try {
      const data = await fn(req, res);
      log({ user: who(), role: sessionUser && sessionUser.role, operation, outcome: 'success' });
      res.json(data === undefined ? { ok: true } : data);
    } catch (err) {
      const safe = toUserMessage(err);
      log({
        user: who(),
        role: sessionUser && sessionUser.role,
        operation,
        outcome: 'failure',
        detail: { errno: err.errno || null, code: err.code || null, message: err.message },
      });
      res.status(safe.status).json({ error: safe.message });
    }
  };
}

module.exports = { handle };
