function startOfDay(input) {
  const d = new Date(input);
  return new Date(d.getFullYear(), d.getMonth(), d.getDate());
}

function daysBetween(from, to) {
  const dayMs = 24 * 60 * 60 * 1000;
  return Math.round((startOfDay(to) - startOfDay(from)) / dayMs);
}

function dayInCycle(date, lastPeriodDate, cycleLength) {
  const diff = daysBetween(lastPeriodDate, date);
  if (diff < 0) {
    const daysBack = Math.abs(diff);
    const cyclesBack = Math.floor(daysBack / cycleLength) + 1;
    const adjusted = cyclesBack * cycleLength + diff;
    return (adjusted % cycleLength) + 1;
  }
  return (diff % cycleLength) + 1;
}

function currentPhase(date, lastPeriodDate, cycleLength, periodLength) {
  const currentDay = dayInCycle(date, lastPeriodDate, cycleLength);
  if (currentDay <= periodLength) return "经期";
  const ovulationDay = cycleLength - 14;
  if (currentDay <= ovulationDay - 2) return "卵泡期";
  if (currentDay <= ovulationDay + 2) return "排卵期";
  return "黄体期";
}

const cases = [
  {
    name: "经期首日",
    input: ["2026-04-01", "2026-04-01", 28, 5],
    expected: "经期"
  },
  {
    name: "卵泡期",
    input: ["2026-04-10", "2026-04-01", 28, 5],
    expected: "卵泡期"
  },
  {
    name: "排卵期",
    input: ["2026-04-15", "2026-04-01", 28, 5],
    expected: "排卵期"
  },
  {
    name: "黄体期",
    input: ["2026-04-25", "2026-04-01", 28, 5],
    expected: "黄体期"
  }
];

let failed = 0;
for (const testCase of cases) {
  const [date, lastDate, cycleLength, periodLength] = testCase.input;
  const actual = currentPhase(date, lastDate, cycleLength, periodLength);
  if (actual !== testCase.expected) {
    failed += 1;
    console.error(`[FAIL] ${testCase.name}: expected=${testCase.expected}, actual=${actual}`);
  } else {
    console.log(`[PASS] ${testCase.name}`);
  }
}

if (failed > 0) {
  process.exit(1);
}
console.log("周期算法校验通过");
