/**
 * dbErrors.js - turns raw MySQL errors into safe, user-friendly responses.
 *
 * The user sees ONLY the friendly message. The full error (errno, code, raw message) goes to the
 * application log by handler.js. Never send err.message, err.sqlMessage or a stack trace to the browser.
 *
 * MySQL error numbers handled:
 *   1452 foreign key violation when inserting/updating a child row
 *   1451 foreign key violation when deleting/updating a parent row that is still referenced
 *   1062 unique constraint violation (duplicate value)
 *   1644 error raised with SIGNAL by one of our triggers or stored procedures (business rule)
 *   3819 CHECK constraint violated
 */

// Friendly text for the specific messages our own triggers and procedures raise with SIGNAL.
// TODO(team): keep these in sync with the MESSAGE_TEXT values in your SQL files.
const BUSINESS_RULE_MESSAGES = {
  'Student already has an active hold; lift it before placing a new one.':
    'This student already has an active hold. Lift it before placing a new one.',
  'Student already has another active hold; cannot re-activate this one.':
    'This student already has another active hold, so this one cannot be re-activated.',
  'resolved_date cannot be before placement_date.':
    'The resolved date cannot be earlier than the date the hold was placed.',
  // sp_lift_hold
  'Hold not found':
    'That hold could not be found.',
  'Hold already resolved':
    'That hold has already been lifted.',
  // sp_change_student_major
  'Student does not exist':
    'That student could not be found.',
  'Student is already in that major':
    'The student is already in that major, so nothing was changed.',
};

/** Create an error that carries its own HTTP status and safe message (for validation, 401, 403...). */
function httpError(status, userMessage) {
  const err = new Error(userMessage);
  err.status = status;
  err.userMessage = userMessage;
  return err;
}

/** Returns { status, message } safe to show the user. */
function toUserMessage(err) {
  if (err && err.userMessage) return { status: err.status || 400, message: err.userMessage };

  switch (err && err.errno) {
    case 1452:
      return { status: 409, message: 'That record refers to something that does not exist (for example an unknown student or advisor).' };
    case 1451:
      return { status: 409, message: 'This record cannot be removed or changed because other records depend on it.' };
    case 1062:
      return { status: 409, message: 'A record with that value already exists.' };
    case 3819:
      return { status: 422, message: 'A value is outside the allowed range.' };
    case 1644:
      return {
        status: 422,
        message: BUSINESS_RULE_MESSAGES[err.sqlMessage] || 'This change was rejected by a business rule.',
      };
    default:
      return { status: 500, message: 'Something went wrong. Please try again, or contact support if it keeps happening.' };
  }
}

module.exports = { httpError, toUserMessage };