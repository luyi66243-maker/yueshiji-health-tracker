export const DAY_MS = 24 * 60 * 60 * 1000;

export function startOfDay(input: Date | string): Date {
  const d = new Date(input);
  return new Date(d.getFullYear(), d.getMonth(), d.getDate());
}

export function formatISODate(input: Date): string {
  const y = input.getFullYear();
  const m = String(input.getMonth() + 1).padStart(2, "0");
  const d = String(input.getDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

export function addDays(input: Date | string, days: number): Date {
  const d = startOfDay(input);
  return new Date(d.getTime() + days * DAY_MS);
}

export function daysBetween(from: Date | string, to: Date | string): number {
  const start = startOfDay(from).getTime();
  const end = startOfDay(to).getTime();
  return Math.round((end - start) / DAY_MS);
}
