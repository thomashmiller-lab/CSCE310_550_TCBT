/**
 * db.js - MySQL connection pools.
 *
 * Two pools are created once, at backend startup, each authenticated as a DIFFERENT
 * restricted MySQL service account (see privileges.sql):
 *   appPool    -> APP_DB_USER    (reads approved views, executes approved stored procedures)
 *   reportPool -> REPORT_DB_USER (SELECT on reporting views only)
 *
 * A pooled connection stays authenticated as the service account that created it.
 * It is never "Alice's connection": which HUMAN user is acting is tracked by the session.
 *
 * Credentials come from environment variables (.env, excluded from Git), never from source code.
 */
require('dotenv').config();
const mysql = require('mysql2/promise');

function makePool(user, password, connectionLimit) {
  return mysql.createPool({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT || 3306),
    database: process.env.DB_NAME,
    user,
    password,
    dateStrings: true,        // DATE/DATETIME come back as plain strings, not JS Date objects (no timezone shifts)
    waitForConnections: true, // queue requests when all connections are busy
    connectionLimit,          // pool size: max simultaneous connections for this account
    queueLimit: 0,
  });
}

const appPool = makePool(
  process.env.APP_DB_USER,
  process.env.APP_DB_PASSWORD,
  Number(process.env.POOL_SIZE_APP || 5)
);

const reportPool = makePool(
  process.env.REPORT_DB_USER,
  process.env.REPORT_DB_PASSWORD,
  Number(process.env.POOL_SIZE_REPORT || 3)
);

/**
 * Runs ONE parameterized statement on the given pool.
 * pool.execute() sends the SQL and the values separately (a prepared statement), so user input
 * can never change the shape of the query. Always pass user input through `params`, never by
 * building the SQL string with +, template strings, or concatenation.
 *
 * Note: for "CALL some_procedure(?)" the result is [ [rows of the first result set], header ].
 */
async function run(pool, sql, params = []) {
  const [rows] = await pool.execute(sql, params);
  return rows;
}

/** Called at startup: proves each pool connects, and records WHICH account each one uses. */
async function verifyPools() {
  const out = {};
  for (const [name, pool] of [['appPool', appPool], ['reportPool', reportPool]]) {
    const rows = await run(pool, 'SELECT CURRENT_USER() AS account');
    out[name] = rows[0].account;
  }
  return out;
}

module.exports = { appPool, reportPool, run, verifyPools };
