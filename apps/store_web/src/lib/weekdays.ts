export const WEEKDAYS: { weekday: number; label: string }[] = [
  { weekday: 0, label: 'الإثنين' },
  { weekday: 1, label: 'الثلاثاء' },
  { weekday: 2, label: 'الأربعاء' },
  { weekday: 3, label: 'الخميس' },
  { weekday: 4, label: 'الجمعة' },
  { weekday: 5, label: 'السبت' },
  { weekday: 6, label: 'الأحد' },
];

/** `09:00:00` → `09:00` for `<input type="time">`. */
export function timeToInput(value: string) {
  return value?.slice(0, 5) ?? '09:00';
}

/** `09:00` → `09:00:00` for the API. */
export function timeToApi(value: string) {
  if (!value) return '09:00:00';
  return value.length === 5 ? `${value}:00` : value;
}