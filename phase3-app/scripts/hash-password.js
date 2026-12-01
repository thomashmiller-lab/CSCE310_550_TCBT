/**
 * hash-password.js - makes a bcrypt hash for a test user's password.
 * Usage: node scripts/hash-password.js "the-test-password"
 * Paste the printed hash into the password_hash column of that user's row in data.sql.
 * Use throwaway test passwords only.
 */
const bcrypt = require('bcrypt');

const password = process.argv[2];
if (!password) {
  console.error('Usage: node scripts/hash-password.js "<password>"');
  process.exit(1);
}
bcrypt.hash(password, 10).then((hash) => console.log(hash));
