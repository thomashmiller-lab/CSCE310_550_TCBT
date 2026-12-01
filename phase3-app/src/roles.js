/**
 * roles.js - the application role-access matrix (Layer 2: application authorization).
 *
 * Application roles are NOT MySQL accounts. A role decides whether a HUMAN user may request an
 * operation. Whichever operation is allowed then picks the appropriate database pool.
 *
 * Role names must match the values stored in user.role (varchar(8)).
 * TODO(team): confirm the final role names and add matching test users in data.sql.
 */
const ROLES = {
  COORDINATOR: 'coord', // TSI coordinator
  HOLD_DESK: 'desk',    // student worker / hold desk staff
};

// permission -> which roles may perform it. This is the matrix for the report.
const PERMISSIONS = {
  // coordinator-only
  'report:compliance':   [ROLES.COORDINATOR],
  'report:early_warning':[ROLES.COORDINATOR],
  'report:missing_holds':[ROLES.COORDINATOR],
  'holds:place_bulk':    [ROLES.COORDINATOR], // restricted: the hold desk must not be able to do this
  'notes:create':        [ROLES.COORDINATOR],
  'students:create':     [ROLES.COORDINATOR],
  'students:edit':       [ROLES.COORDINATOR],
  // hold-desk-only
  'desk:queue':          [ROLES.HOLD_DESK],
  'desk:history':        [ROLES.HOLD_DESK],
  // shared
  'holds:view':          [ROLES.COORDINATOR, ROLES.HOLD_DESK],
  'holds:lift':          [ROLES.COORDINATOR, ROLES.HOLD_DESK],
};

function can(role, permission) {
  return (PERMISSIONS[permission] || []).includes(role);
}

module.exports = { ROLES, PERMISSIONS, can };
