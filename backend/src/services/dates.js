// MRA_Web_Admin_v12.html validPayDate(): YYYY-MM-DD (эсвэл YYYY.MM.DD), бодит өдөр бол буцаана, үгүй бол ''
function validPayDate(value) {
  if (typeof value !== 'string') return '';
  const v = value.trim().replace(/\./g, '-');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(v)) return '';
  const [y, m, d] = v.split('-').map(Number);
  const dt = new Date(Date.UTC(y, m - 1, d));
  return dt.getUTCFullYear() === y && dt.getUTCMonth() === m - 1 && dt.getUTCDate() === d ? v : '';
}

// MRA_Web_Admin_v12.html nextDueFromPaid(): төлсөн өдрөөс яг 1 жилийн дараа.
// Дараа жилийн тухайн сард тэр өдөр байхгүй бол (2024-02-29 → 2025-02-28) сарын сүүлийн өдөр.
function nextDueFromPaid(date) {
  const v = validPayDate(date);
  if (!v) return '';
  const [year, month, day] = v.split('-').map(Number);
  const nextYear = year + 1;
  const daysInMonth = new Date(Date.UTC(nextYear, month, 0)).getUTCDate();
  const pad = (n, w) => String(n).padStart(w, '0');
  return `${pad(nextYear, 4)}-${pad(month, 2)}-${pad(Math.min(day, daysInMonth), 2)}`;
}

module.exports = { validPayDate, nextDueFromPaid };
