// =========================================================================
// Campus Connect — front-end logic
// =========================================================================

// ---------- 0. HELPERS ----------
const $ = (id) => document.getElementById(id);
const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

const SERVER_ERROR =
  'Can’t reach the server. Campus Connect needs PHP and MySQL running. See the README for setup.';

// Escape text before putting it into innerHTML (prevents HTML/script injection)
function escapeHTML(value) {
  return String(value ?? '').replace(/[&<>"']/g, (c) => (
    { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]
  ));
}

function showAlert(el, message) { el.textContent = message; el.classList.add('show'); }
function hideAlert(el)          { el.textContent = '';      el.classList.remove('show'); }

function setLoading(btn, isLoading, loadingText) {
  if (isLoading) {
    btn.dataset.label = btn.textContent;
    btn.textContent = loadingText;
    btn.classList.add('loading');
    btn.disabled = true;
  } else {
    btn.textContent = btn.dataset.label || btn.textContent;
    btn.classList.remove('loading');
    btn.disabled = false;
  }
}

function focusFirstEmpty(ids) {
  const empty = ids.map($).find((el) => !el.value.trim());
  if (empty) empty.focus();
}

async function postForm(url, fields) {
  const formData = new FormData();
  Object.entries(fields).forEach(([key, value]) => formData.append(key, value));
  const res = await fetch(url, { method: 'POST', body: formData });
  return res.json();
}

// =========================================================================
// 1. PAGE NAVIGATION
// =========================================================================
function showPage(id) {
  const next = $(id);
  const current = document.querySelector('.page.active');
  if (current === next) return;

  if (current) current.classList.remove('active', 'enter');
  next.classList.add('active');

  if (!reduceMotion) {
    next.classList.add('enter');
    next.addEventListener('animationend', () => next.classList.remove('enter'), { once: true });
  }

  // Sign-out button lives in the header and only shows once signed in
  $('signout-btn').hidden = (id === 'page-login');

  window.scrollTo(0, 0);
  const heading = next.querySelector('h1');
  if (heading) heading.focus({ preventScroll: true });
}

// =========================================================================
// 2. LIVE PASSWORD MATCH CHECK
// =========================================================================
function bindPasswordMatch(pwId, confirmId, hintId) {
  const pw = $(pwId), cpw = $(confirmId), hint = $(hintId);

  const check = () => {
    if (!cpw.value) {
      hint.textContent = '';
      hint.className = 'field-hint';
      cpw.removeAttribute('aria-invalid');
      return;
    }
    const match = pw.value === cpw.value;
    hint.textContent = match ? '✓ Passwords match' : '✗ Passwords do not match';
    hint.className = 'field-hint ' + (match ? 'hint-ok' : 'hint-err');
    cpw.setAttribute('aria-invalid', String(!match));
  };

  pw.addEventListener('input', check);
  cpw.addEventListener('input', check);
}

bindPasswordMatch('password', 'confirm-password', 'pw-match-hint');
bindPasswordMatch('teacher-password', 'teacher-confirm-password', 'teacher-pw-match-hint');

// =========================================================================
// 3. STUDENT LOGIN & REPORT
// =========================================================================
async function handleLogin(e) {
  if (e) e.preventDefault();
  const errorEl = $('login-error');
  hideAlert(errorEl);

  const studentId = $('student-id').value.trim();
  const password  = $('password').value;
  const confirmPw = $('confirm-password').value;
  const btn       = $('login-btn');

  if (!studentId || !password || !confirmPw) {
    showAlert(errorEl, 'Enter your Student ID and password in both password fields.');
    focusFirstEmpty(['student-id', 'password', 'confirm-password']);
    return;
  }
  if (password !== confirmPw) {
    showAlert(errorEl, 'Passwords do not match. Re-enter them and try again.');
    $('confirm-password').focus();
    return;
  }

  setLoading(btn, true, 'Checking…');
  try {
    const data = await postForm('login.php', {
      student_id: studentId, password, confirm_password: confirmPw,
    });
    if (!data.success) { showAlert(errorEl, data.message); return; }
    renderStudentResult(data);
    showPage('page-result');
  } catch {
    showAlert(errorEl, SERVER_ERROR);
  } finally {
    setLoading(btn, false);
  }
}

const GRADE_CLASS = { 'A+': 'grade-ap', 'A': 'grade-a', 'B+': 'grade-bp', 'B': 'grade-b', 'C': 'grade-c', 'D': 'grade-d', 'F': 'grade-f' };
const gradePill = (g) => `<span class="grade-pill ${GRADE_CLASS[g] || ''}">${escapeHTML(g)}</span>`;

function renderStudentResult(d) {
  const results = Array.isArray(d.results) ? d.results : [];

  // Overall status is worked out here: a student passes only if every subject is passed
  let allPassed = results.length > 0;

  const rows = results.map((r) => {
    const isPass = parseInt(r.marks_obtained, 10) >= parseInt(r.pass_marks, 10);
    if (!isPass) allPassed = false;
    return `
      <tr>
        <td>
          <span class="subject-name">${escapeHTML(r.subject_name)}</span>
          <span class="subject-code">${escapeHTML(r.subject_code)}</span>
        </td>
        <td class="num col-extra">${escapeHTML(r.full_marks)}</td>
        <td class="num col-extra">${escapeHTML(r.pass_marks)}</td>
        <td class="num${isPass ? '' : ' mark-fail'}"><strong>${escapeHTML(r.marks_obtained)}</strong></td>
        <td>${gradePill(r.grade)}</td>
        <td><span class="badge ${isPass ? 'pass' : 'fail'}">${isPass ? 'Pass' : 'Fail'}</span></td>
      </tr>`;
  }).join('');

  let status = { cls: 'pending', text: 'No results yet' };
  if (results.length) status = allPassed ? { cls: 'pass', text: 'Passed' } : { cls: 'fail', text: 'Failed' };

  const s = d.student || {};
  const classText = [s.class, s.section && `Section ${s.section}`].filter(Boolean).join(', ');
  const pct = Number(d.percentage) || 0;

  $('page-result').innerHTML = `
    <article class="card report">
      <header class="report-head">
        <div>
          <p class="report-label">Annual exam report</p>
          <h1 class="report-name" tabindex="-1">${escapeHTML(s.name)}</h1>
          <dl class="report-meta">
            <div><dt>Student ID</dt><dd>${escapeHTML(s.id)}</dd></div>
            ${classText ? `<div><dt>Class</dt><dd>${escapeHTML(classText)}</dd></div>` : ''}
            <div><dt>Exam year</dt><dd>${escapeHTML(d.exam_year)}</dd></div>
          </dl>
        </div>
        <span class="status ${status.cls}">Result: ${status.text}</span>
      </header>

      <div class="report-body">
        <div class="summary-strip">
          <div class="summary-item"><div class="summary-val">${escapeHTML(d.total_obtained)} / ${escapeHTML(d.total_full)}</div><div class="summary-key">Total marks</div></div>
          <div class="summary-item"><div class="summary-val">${pct}%</div><div class="summary-key">Percentage</div></div>
          <div class="summary-item"><div class="summary-val">${escapeHTML(d.overall_grade)}</div><div class="summary-key">Final grade</div></div>
        </div>

        <div class="progress-row">
          <div class="progress-wrap" role="progressbar" aria-label="Overall percentage" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${pct}">
            <div class="progress-bar" id="prog-bar"></div>
          </div>
          <span class="progress-label">${pct}% overall</span>
        </div>

        <div class="table-wrap">
          <table>
            <caption class="sr-only">Subject-wise marks</caption>
            <thead>
              <tr>
                <th scope="col">Subject</th>
                <th scope="col" class="num col-extra">Full marks</th>
                <th scope="col" class="num col-extra">Pass marks</th>
                <th scope="col" class="num">Obtained</th>
                <th scope="col">Grade</th>
                <th scope="col">Status</th>
              </tr>
            </thead>
            <tbody>
              ${rows || '<tr class="empty-row"><td colspan="6">No marks have been published for you yet. Check back after results are released.</td></tr>'}
            </tbody>
          </table>
        </div>
      </div>
    </article>`;

  setTimeout(() => {
    const bar = $('prog-bar');
    if (bar) bar.style.width = Math.min(pct, 100) + '%';
  }, 80);
}

// =========================================================================
// 4. TEACHER LOGIN & MARKS ENTRY
// =========================================================================
async function handleTeacherLogin(e) {
  if (e) e.preventDefault();
  const errorEl = $('teacher-login-error');
  hideAlert(errorEl);

  const teacherId = $('teacher-id').value.trim();
  const password  = $('teacher-password').value;
  const confirmPw = $('teacher-confirm-password').value;
  const btn       = $('teacher-login-btn');

  if (!teacherId || !password || !confirmPw) {
    showAlert(errorEl, 'Enter your Teacher ID and password in both password fields.');
    focusFirstEmpty(['teacher-id', 'teacher-password', 'teacher-confirm-password']);
    return;
  }
  if (password !== confirmPw) {
    showAlert(errorEl, 'Passwords do not match. Re-enter them and try again.');
    $('teacher-confirm-password').focus();
    return;
  }

  setLoading(btn, true, 'Checking…');
  try {
    const data = await postForm('teacher_login.php', {
      teacher_id: teacherId, password, confirm_password: confirmPw,
    });
    if (!data.success) { showAlert(errorEl, data.message); return; }
    $('teacher-welcome').textContent = `Signed in as ${data.teacher.name}`;
    showPage('page-teacher');
  } catch {
    showAlert(errorEl, SERVER_ERROR);
  } finally {
    setLoading(btn, false);
  }
}

async function handleMarksSubmission(e) {
  e.preventDefault();
  const errorEl   = $('marks-error');
  const successEl = $('marks-success');
  hideAlert(errorEl);
  hideAlert(successEl);

  const studentId   = $('input-student-id').value.trim();
  const subjectCode = $('input-subject-code').value.trim();
  const btn         = $('submit-marks-btn');

  setLoading(btn, true, 'Saving…');
  try {
    const data = await postForm('submit_marks.php', {
      student_id:     studentId,
      student_name:   $('input-student-name').value.trim(),
      student_class:  $('input-student-class').value.trim(),
      subject_code:   subjectCode,
      marks_obtained: $('input-marks').value.trim(),
      grade:          $('input-grade').value,
      exam_year:      $('input-year').value.trim(),
    });
    if (!data.success) { showAlert(errorEl, data.message); return; }

    showAlert(successEl, `Saved ${subjectCode} marks for ${studentId}. Enter the next subject below.`);

    // Keep student details and year so the next subject is quicker to enter
    $('input-subject-code').value = '';
    $('input-marks').value = '';
    $('input-grade').selectedIndex = 0;
    $('input-subject-code').focus();
  } catch {
    showAlert(errorEl, SERVER_ERROR);
  } finally {
    setLoading(btn, false);
  }
}

// =========================================================================
// 5. SIGN OUT / RESET
// =========================================================================
function logoutAll() {
  ['student-form', 'teacher-form', 'marks-form'].forEach((id) => $(id).reset());

  ['pw-match-hint', 'teacher-pw-match-hint'].forEach((id) => {
    $(id).textContent = '';
    $(id).className = 'field-hint';
  });
  ['confirm-password', 'teacher-confirm-password'].forEach((id) => $(id).removeAttribute('aria-invalid'));
  ['login-error', 'teacher-login-error', 'marks-error', 'marks-success'].forEach((id) => hideAlert($(id)));

  // Don't leave a student's report in the page after signing out
  $('page-result').innerHTML = '';

  showPage('page-login');
}
