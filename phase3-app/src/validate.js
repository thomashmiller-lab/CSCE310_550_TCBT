/**
 * validate.js - small input checks used by the routes.
 * Every value that comes from the browser is untrusted: check its type and shape BEFORE it reaches
 * the database. Each helper throws a 400 error with a safe message when the value is bad.
 */
const { httpError } = require('./dbErrors');

/** Positive whole number (ids). */
function requireId(value, label) {
  const n = Number(value);
  if (!Number.isInteger(n) || n < 1) throw httpError(400, `${label} must be a positive whole number.`);
  return n;
}

/** Date shaped like YYYY-MM-DD. */
function requireDate(value, label) {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    throw httpError(400, `${label} must look like YYYY-MM-DD.`);
  }
  return value;
}

/** Non-empty text no longer than maxLen (matches the column size in the schema). */
function requireText(value, label, maxLen) {
  if (typeof value !== 'string' || value.trim() === '') throw httpError(400, `${label} is required.`);
  if (value.length > maxLen) throw httpError(400, `${label} must be at most ${maxLen} characters.`);
  return value.trim();
}

/** Optional text from a query string (?name=...). Returns null when missing or empty. */
function optionalText(value) {
  return typeof value === 'string' && value !== '' ? value : null;
}

module.exports = { requireId, requireDate, requireText, optionalText };
