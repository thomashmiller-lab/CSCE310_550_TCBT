/**
 * app.js - browser code for the prototype.
 *
 * IMPORTANT: this file only decides what to SHOW. Hiding a section is a convenience, not security.
 * The server (src/server.js + src/auth.js) checks the user's role on every request, so a user who
 * calls a restricted URL directly is still rejected with 403.
 *
 * Data from the server is always inserted with textContent (never innerHTML), so a malicious value
 * stored in the database cannot run as script in the page (prevents cross-site scripting).
 */
const $ = (id) => document.getElementById(id);

// UI hint only: which sections each role sees. Must mirror the matrix in src/roles.js.
const ROLE_SECTIONS = {
  coord: ['holds', 'reports', 'tools'],
  desk: ['holds', 'desk'],
};

/** Calls the backend. Always returns { ok, status, data } and never throws on HTTP errors. */
async function api(method, path, body) {
  const res = await fetch(path, {
    method,
    headers: body ? { 'Content-Type': 'application/json' } : {},
    body: body ? JSON.stringify(body) : undefined,
    credentials: 'same-origin', // send the session cookie
  });
  let data = null;
  try { data = await res.json(); } catch (_) { /* empty body */ }
  return { ok: res.ok, status: res.status, data };
}

/** Shows a message at the top. Only safe, user-facing text from the server ever reaches here. */
function say(text, isError) {
  const box = $('message');
  box.textContent = text;
  box.className = isError ? 'err' : 'ok';
}

/** Shows the server's error message, or a generic one if there is none. */
function sayError(result) {
  say((result.data && result.data.error) || 'Something went wrong.', true);
}

/** Draws rows into a table. `action(row)` may return a button to put in an extra last column. */
function renderTable(container, rows, action) {
  container.textContent = '';
  if (!Array.isArray(rows) || rows.length === 0) {
    container.textContent = 'No rows.';
    return;
  }
  const columns = Object.keys(rows[0]);
  const table = document.createElement('table');
  const head = table.createTHead().insertRow();
  columns.concat(action ? [''] : []).forEach((c) => {
    const th = document.createElement('th');
    th.textContent = c;
    head.appendChild(th);
  });
  const body = table.createTBody();
  rows.forEach((row) => {
    const tr = body.insertRow();
    columns.forEach((c) => {
      tr.insertCell().textContent = row[c] === null || row[c] === undefined ? '' : row[c];
    });
    if (action) {
      const cell = tr.insertCell();
      const control = action(row);
      if (control) cell.appendChild(control);
    }
  });
  container.appendChild(table);
}

/** Loads a list endpoint and draws it. */
async function loadInto(path, container, action) {
  const r = await api('GET', path);
  if (!r.ok) return sayError(r);
  say('Loaded.', false);
  renderTable(container, r.data, action);
}

// ---------- Show/hide by role ----------
function showApp(user) {
  $('loginBox').classList.add('hidden');
  $('appBox').classList.remove('hidden');
  $('who').textContent = `${user.email} (${user.role})`;
  const visible = ROLE_SECTIONS[user.role] || [];
  ['holds', 'desk', 'reports', 'tools'].forEach((id) => {
    $(id).classList.toggle('hidden', !visible.includes(id));
  });
}

function showLogin() {
  $('appBox').classList.add('hidden');
  $('loginBox').classList.remove('hidden');
  $('who').textContent = '';
}

// ---------- Login / logout ----------
$('loginForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const r = await api('POST', '/api/login', { email: $('email').value, password: $('password').value });
  $('password').value = '';
  if (!r.ok) return sayError(r);
  say('Logged in.', false);
  showApp(r.data);
});

$('logoutBtn').addEventListener('click', async () => {
  await api('POST', '/api/logout');
  say('Logged out.', false);
  showLogin();
});

// ---------- Holds (coord and desk) ----------
async function searchHolds() {
  const name = encodeURIComponent($('holdName').value);
  await loadInto(`/api/holds?name=${name}`, $('holdResults'), (row) => {
    if (!row.is_active) return null; // only active holds can be lifted
    const btn = document.createElement('button');
    btn.textContent = 'Lift hold';
    btn.addEventListener('click', async () => {
      const r = await api('POST', `/api/holds/${row.hold_id}/lift`, {});
      if (!r.ok) return sayError(r);
      say(`Hold ${row.hold_id} lifted.`, false);
      searchHolds();
    });
    return btn;
  });
}
$('holdSearch').addEventListener('click', searchHolds);

// ---------- Hold desk ----------
$('deskQueue').addEventListener('click', () => loadInto('/api/desk/queue', $('deskResults')));
$('deskHistory').addEventListener('click', () => loadInto('/api/desk/history', $('deskResults')));

// ---------- Coordinator reports ----------
$('repCompliance').addEventListener('click', () =>
  loadInto(`/api/reports/compliance?major=${encodeURIComponent($('reportMajor').value)}`, $('reportResults')));
$('repEarly').addEventListener('click', () =>
  loadInto(`/api/reports/early-warning?asOf=${encodeURIComponent($('asOf').value)}`, $('reportResults')));
$('repMissing').addEventListener('click', () =>
  loadInto(`/api/reports/missing-holds?asOf=${encodeURIComponent($('asOf').value)}`, $('reportResults')));

// ---------- Coordinator tools ----------
$('bulkBtn').addEventListener('click', async () => {
  const r = await api('POST', '/api/holds/place-overdue', {
    asOf: $('bulkAsOf').value, defaultAdvisorId: $('bulkAdvisor').value,
  });
  if (!r.ok) return sayError(r);
  say(`Holds placed: ${r.data.holdsPlaced}`, false);
});

$('noteBtn').addEventListener('click', async () => {
  const r = await api('POST', '/api/notes', {
    studentId: $('noteStudent').value, advisorId: $('noteAdvisor').value, noteText: $('noteText').value,
  });
  if (!r.ok) return sayError(r);
  say('Note added.', false);
});

$('stuBtn').addEventListener('click', async () => {
  const r = await api('POST', '/api/students', {
    userId: $('stuUser').value, name: $('stuName').value,
    majorId: $('stuMajor').value, enrollment: $('stuEnroll').value,
  });
  if (!r.ok) return sayError(r);
  say('Student created.', false);
});

$('chgBtn').addEventListener('click', async () => {
  const r = await api('PUT', `/api/students/${encodeURIComponent($('chgStudent').value)}/major`, {
    majorId: $('chgMajor').value,
  });
  if (!r.ok) return sayError(r);
  say('Major changed.', false);
});

// ---------- On page load: are we already logged in? ----------
api('GET', '/api/me').then((r) => { if (r.ok) showApp(r.data); });
