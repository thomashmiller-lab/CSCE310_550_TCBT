/**
 * logger.js - application log (one JSON object per line).
 *
 * Records: which operation, which authenticated application user, when, and whether it
 * succeeded or failed. `detail` carries diagnostic info (for example the MySQL error number)
 * for debugging. NEVER pass passwords, session ids, tokens or database credentials in here.
 */
const fs = require('fs');
const path = require('path');

const file = process.env.LOG_FILE || 'logs/app.log';
fs.mkdirSync(path.dirname(file), { recursive: true });

function log({ user, role, operation, outcome, detail }) {
  const line = JSON.stringify({
    time: new Date().toISOString(),
    user: user || 'anonymous',
    role: role || null,
    operation,
    outcome, // 'success' | 'failure' | 'denied'
    detail: detail || null,
  }) + '\n';
  fs.appendFile(file, line, () => {}); // fire-and-forget; logging must never crash a request
}

module.exports = { log };
