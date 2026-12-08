// Excel кирилл үсгийг зөв уншихын тулд BOM. =,+,-,@ -ээр эхэлсэн утгыг томьёо болгохгүй.
const cell = (value) => {
  let text = String(value ?? '');
  if (/^[\s]*[=+\-@]/.test(text)) text = `'${text}`;
  return `"${text.replace(/"/g, '""')}"`;
};

exports.toCsv = (rows) => `﻿${rows.map((r) => r.map(cell).join(',')).join('\r\n')}\r\n`;
