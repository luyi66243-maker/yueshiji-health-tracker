import type { CycleRecord, CyclePhase } from "../types/models";
import { addDays, daysBetween, formatISODate, startOfDay } from "./date";

export const DEFAULT_CYCLE_LENGTH = 28;
export const DEFAULT_PERIOD_LENGTH = 5;

export function averageCycleLength(records: CycleRecord[]): number {
  if (records.length < 2) return DEFAULT_CYCLE_LENGTH;
  const sorted = [...records].sort((a, b) => +new Date(b.startDate) - +new Date(a.startDate));
  const lengths: number[] = [];
  for (let i = 0; i < sorted.length - 1; i += 1) {
    const value = daysBetween(sorted[i + 1].startDate, sorted[i].startDate);
    if (value > 0 && value < 60) lengths.push(value);
  }
  if (!lengths.length) return DEFAULT_CYCLE_LENGTH;
  return Math.floor(lengths.reduce((acc, cur) => acc + cur, 0) / lengths.length);
}

export function averagePeriodLength(records: CycleRecord[]): number {
  const completed = records.filter((item) => item.endDate);
  if (!completed.length) return DEFAULT_PERIOD_LENGTH;
  const days = completed.map((item) => daysBetween(item.startDate, item.endDate as string) + 1);
  return Math.floor(days.reduce((acc, cur) => acc + cur, 0) / days.length);
}

export function dayInCycle(date: Date | string, lastPeriodDate: Date | string, cycleLength: number): number {
  const diff = daysBetween(lastPeriodDate, date);
  if (diff < 0) {
    const daysBack = Math.abs(diff);
    const cyclesBack = Math.floor(daysBack / cycleLength) + 1;
    const adjusted = cyclesBack * cycleLength + diff;
    return (adjusted % cycleLength) + 1;
  }
  return (diff % cycleLength) + 1;
}

export function currentPhase(
  date: Date | string,
  lastPeriodDate: Date | string,
  cycleLength: number,
  periodLength: number
): CyclePhase {
  const currentDay = dayInCycle(date, lastPeriodDate, cycleLength);
  if (currentDay <= periodLength) return "经期";
  const ovulationDay = cycleLength - 14;
  if (currentDay <= ovulationDay - 2) return "卵泡期";
  if (currentDay <= ovulationDay + 2) return "排卵期";
  return "黄体期";
}

export function predictNextPeriodDate(lastPeriodDate: Date | string, cycleLength: number): string {
  const last = startOfDay(lastPeriodDate);
  const since = daysBetween(last, new Date());
  if (since < 0) return formatISODate(last);
  const completeCycles = Math.floor(since / cycleLength);
  return formatISODate(addDays(last, (completeCycles + 1) * cycleLength));
}

export function ovulationDate(lastPeriodDate: Date | string, cycleLength: number): string {
  const next = new Date(predictNextPeriodDate(lastPeriodDate, cycleLength));
  return formatISODate(addDays(next, -14));
}

export function daysUntilNextPeriod(date: Date | string, lastPeriodDate: Date | string, cycleLength: number): number {
  const inCycle = dayInCycle(date, lastPeriodDate, cycleLength);
  return cycleLength - inCycle;
}
