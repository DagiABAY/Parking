const numberFormatter = new Intl.NumberFormat('en-US');

// Revenue figures are formatted as grouped numbers rather than assuming a
// specific currency/locale here - swap in Intl.NumberFormat's `style:
// 'currency'` once the backend confirms which currency code to use.
export function formatNumber(value) {
  if (value === null || value === undefined) return '—';
  return numberFormatter.format(value);
}

//add format date and time function sample date from the response: 2026-07-09T10:33:30.127011

export function formatDateTime(value) {
  if (!value) return '—';
  const date = new Date(value);
  return date.toLocaleString('en-US', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit',
  });
} 