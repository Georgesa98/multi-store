const dateTime = new Intl.DateTimeFormat('ar-SY', {
  dateStyle: 'medium',
  timeStyle: 'short',
});

export function formatMoney(amount: string, currency: string) {
  const value = Number.parseFloat(amount);
  if (!Number.isFinite(value)) return `${amount} ${currency}`;
  return new Intl.NumberFormat('ar-SY', {
    style: 'currency',
    currency: currency || 'SYP',
    maximumFractionDigits: 0,
  }).format(value);
}

export function formatDateTime(iso: string) {
  try {
    return dateTime.format(new Date(iso));
  } catch {
    return iso;
  }
}