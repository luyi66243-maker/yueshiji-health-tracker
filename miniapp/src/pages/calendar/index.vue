<template>
  <view class="page">
    <view class="calendar-card slide-up">
      <view class="calendar-header">
        <view class="month-nav" @tap="prevMonth">‹</view>
        <text class="month-title">{{ currentMonthText }}</text>
        <view class="month-nav" @tap="nextMonth">›</view>
      </view>
      
      <view class="week-header">
        <text class="week-day" v-for="d in weekDays" :key="d">{{ d }}</text>
      </view>

      <view class="days-grid">
        <view 
          v-for="(day, idx) in calendarDays" 
          :key="idx"
          class="day-cell"
          :class="{ 
            'day-empty': !day.date,
            'day-today': day.isToday,
            'day-period': day.isPeriod,
            'day-predicted': day.isPredicted,
            'day-selected': day.date === selectedDate
          }"
          @tap="day.date && selectDay(day.date)"
        >
          <text class="day-num" :class="{ 
            'day-num-today': day.isToday,
            'day-num-period': day.isPeriod,
            'day-num-predicted': day.isPredicted
          }">{{ day.num }}</text>
          <view v-if="day.isPeriod" class="period-dot"></view>
          <view v-if="day.isPredicted" class="predicted-dot"></view>
        </view>
      </view>

      <view class="legend">
        <view class="legend-item">
          <view class="legend-dot period"></view>
          <text class="legend-text">经期</text>
        </view>
        <view class="legend-item">
          <view class="legend-dot predicted"></view>
          <text class="legend-text">预测经期</text>
        </view>
        <view class="legend-item">
          <view class="legend-dot today"></view>
          <text class="legend-text">今天</text>
        </view>
      </view>
    </view>

    <view class="action-card slide-up">
      <view class="selected-info">
        <text class="selected-date">选中日期：{{ selectedDate }}</text>
      </view>
      <view class="action-buttons">
        <button class="action-btn primary" @tap="goPeriodRecord">登记经期</button>
        <button class="action-btn secondary" @tap="goDayDetail">查看日详情</button>
      </view>
    </view>

    <view class="recent-card slide-up">
      <view class="section-header">
        <text class="section-title">最近经期记录</text>
      </view>
      <view v-if="records.length === 0" class="empty-state">
        <view class="empty-icon">记</view>
        <text class="empty-text">暂无记录</text>
        <text class="empty-hint">点击上方"登记经期"开始记录</text>
      </view>
      <view v-for="item in records.slice(0, 3)" :key="item._id || item.startDate" class="record-item">
        <view class="record-date-range">
          <text class="record-date">{{ item.startDate }}</text>
          <text class="record-separator">~</text>
          <text class="record-date">{{ item.endDate || "进行中" }}</text>
        </view>
        <view class="record-flow" :class="'flow-' + ({小:'small',中:'medium',大:'large'}[item.flowLevel] || 'small')">{{ item.flowLevel }}</view>
      </view>
    </view>

    <view class="cycle-stats-card slide-up" @tap="goCycleStats">
      <view class="stat-row">
        <view class="stat-item">
          <text class="stat-value">{{ avgCycle }}</text>
          <text class="stat-label">平均周期</text>
        </view>
        <view class="stat-divider"></view>
        <view class="stat-item">
          <text class="stat-value">{{ avgPeriod }}</text>
          <text class="stat-label">平均经期</text>
        </view>
        <view class="stat-divider"></view>
        <view class="stat-item">
          <text class="stat-value">{{ nextPeriodText }}</text>
          <text class="stat-label">下次经期</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { bootstrapSession, useSession } from "../../composables/useSession";
import { formatISODate, formatDateStr } from "../../utils/date";
import { listCycleRecords } from "../../services/repositories";
import { averageCycleLength, averagePeriodLength, predictNextPeriodDate } from "../../utils/cycle";
import type { CycleRecord } from "../../types/models";

const session = useSession();
const selectedDate = ref(formatISODate(new Date()));
const records = ref<CycleRecord[]>([]);
const avgCycle = ref(28);
const avgPeriod = ref(5);
const nextPeriodText = ref("-");

const weekDays = ['日', '一', '二', '三', '四', '五', '六'];

const currentDate = ref(new Date());

const currentMonthText = computed(() => {
  const d = currentDate.value;
  return `${d.getFullYear()}年${d.getMonth() + 1}月`;
});

interface CalendarDay {
  num: number;
  date: string;
  isToday: boolean;
  isPeriod: boolean;
  isPredicted: boolean;
}

const calendarDays = computed<CalendarDay[]>(() => {
  const year = currentDate.value.getFullYear();
  const month = currentDate.value.getMonth();
  const firstDay = new Date(year, month, 1);
  const lastDay = new Date(year, month + 1, 0);
  const startWeekDay = firstDay.getDay();
  
  const today = formatISODate(new Date());
  const periodDates = getPeriodDates();
  const predictedDates = getPredictedDates();
  
  const days: CalendarDay[] = [];
  
  for (let i = 0; i < startWeekDay; i++) {
    days.push({ num: 0, date: '', isToday: false, isPeriod: false, isPredicted: false });
  }
  
  for (let d = 1; d <= lastDay.getDate(); d++) {
    const dateStr = `${year}-${String(month + 1).padStart(2, '0')}-${String(d).padStart(2, '0')}`;
    days.push({
      num: d,
      date: dateStr,
      isToday: dateStr === today,
      isPeriod: periodDates.includes(dateStr),
      isPredicted: predictedDates.includes(dateStr) && !periodDates.includes(dateStr)
    });
  }
  
  return days;
});

function getPeriodDates(): string[] {
  const dates: string[] = [];
  records.value.forEach(rec => {
    if (rec.startDate) {
      const end = rec.endDate || rec.startDate;
      let curr = new Date(rec.startDate);
      const endDate = new Date(end);
      while (curr <= endDate) {
        dates.push(formatISODate(curr));
        curr.setDate(curr.getDate() + 1);
      }
    }
  });
  return dates;
}

function getPredictedDates(): string[] {
  const dates: string[] = [];
  const lastRecord = records.value.find(r => r.startDate);
  if (lastRecord?.startDate) {
    const periodLen = avgPeriod.value;
    let predicted = new Date(lastRecord.startDate);
    for (let i = 0; i < 3; i++) {
      predicted = new Date(predicted.getTime() + avgCycle.value * 24 * 60 * 60 * 1000);
      for (let j = 0; j < periodLen; j++) {
        const d = new Date(predicted.getTime() + j * 24 * 60 * 60 * 1000);
        dates.push(formatISODate(d));
      }
    }
  }
  return dates;
}

function prevMonth() {
  const d = new Date(currentDate.value);
  d.setMonth(d.getMonth() - 1);
  currentDate.value = d;
}

function nextMonth() {
  const d = new Date(currentDate.value);
  d.setMonth(d.getMonth() + 1);
  currentDate.value = d;
}

function selectDay(date: string) {
  selectedDate.value = date;
}

function goPeriodRecord() {
  uni.navigateTo({ url: `/pages/common/period-record/index?date=${selectedDate.value}` });
}

function goDayDetail() {
  uni.navigateTo({ url: `/pages/common/day-detail/index?date=${selectedDate.value}` });
}

function goCycleStats() {
  uni.navigateTo({ url: "/pages/common/cycle-stats/index" });
}

async function refreshCalendarData() {
  await bootstrapSession();
  if (!session.openid) return;
  records.value = await listCycleRecords(session.openid);
  avgCycle.value = averageCycleLength(records.value);
  avgPeriod.value = averagePeriodLength(records.value);

  const lastRecord = records.value.find(r => r.startDate);
  if (lastRecord?.startDate) {
    nextPeriodText.value = predictNextPeriodDate(lastRecord.startDate, avgCycle.value);
    return;
  }
  nextPeriodText.value = "-";
}

onMounted(async () => {
  await refreshCalendarData();
});

onShow(async () => {
  await refreshCalendarData();
});
</script>

<style scoped>
.page {
  padding: var(--space-page);
  padding-bottom: 60rpx;
  display: flex;
  flex-direction: column;
  gap: var(--space-block);
}

.calendar-card, .action-card, .recent-card, .cycle-stats-card {
  background: var(--bg-card);
  border-radius: var(--radius-lg);
  padding: 28rpx;
  box-shadow: var(--shadow-soft);
}

.calendar-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 24rpx;
}

.month-nav {
  width: 64rpx;
  height: 64rpx;
  font-size: 40rpx;
  color: var(--text-subtle);
  border: 2rpx solid var(--border-subtle);
  border-radius: 16rpx;
  background: var(--bg-soft);
  display: flex;
  align-items: center;
  justify-content: center;
  line-height: 1;
}

.month-title {
  font-size: 34rpx;
  font-weight: 600;
  color: var(--text-title);
}

.week-header {
  display: flex;
  justify-content: space-between;
  padding: 0 8rpx 16rpx;
  border-bottom: 2rpx solid var(--border-subtle);
}

.week-day {
  flex: 1;
  text-align: center;
  font-size: 24rpx;
  color: var(--text-subtle);
}

.days-grid {
  display: flex;
  flex-wrap: wrap;
  padding-top: 16rpx;
}

.day-cell {
  width: 14.28%;
  height: 80rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  position: relative;
  border-radius: 12rpx;
  margin: 2rpx 0;
}

.day-empty {
  background: transparent;
}

.day-num {
  font-size: 28rpx;
  color: var(--text-body);
}

.day-num-today {
  color: var(--brand);
  font-weight: 600;
}

.day-num-period {
  color: #fff;
}

.day-num-predicted {
  color: #d97789;
}

.day-today {
  background: var(--brand-soft);
}

.day-period {
  background: var(--brand);
}

.day-predicted {
  background: #fceff2;
}

.day-selected {
  box-shadow: 0 0 0 3rpx #ffffff, 0 0 0 6rpx var(--brand-soft);
}

.period-dot {
  width: 8rpx;
  height: 8rpx;
  border-radius: 50%;
  background: var(--brand);
  margin-top: 4rpx;
}

.predicted-dot {
  width: 8rpx;
  height: 8rpx;
  border-radius: 50%;
  background: #d97789;
  margin-top: 4rpx;
}

.legend {
  display: flex;
  justify-content: center;
  gap: 32rpx;
  margin-top: 20rpx;
  padding-top: 20rpx;
  border-top: 2rpx solid var(--border-subtle);
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 8rpx;
}

.legend-dot {
  width: 16rpx;
  height: 16rpx;
  border-radius: 50%;
}

.legend-dot.period {
  background: var(--brand);
}

.legend-dot.predicted {
  background: #d97789;
}

.legend-dot.today {
  background: var(--brand-soft);
  border: 2rpx solid var(--brand);
}

.legend-text {
  font-size: 22rpx;
  color: var(--text-subtle);
}

.action-card {
  display: flex;
  flex-direction: column;
  gap: 20rpx;
}

.selected-info {
  text-align: center;
}

.selected-date {
  font-size: 28rpx;
  color: var(--text-body);
}

.action-buttons {
  display: flex;
  gap: 16rpx;
}

.action-btn {
  flex: 1;
  height: 80rpx;
  border-radius: 40rpx;
  font-size: 28rpx;
  font-weight: 500;
  display: flex;
  align-items: center;
  justify-content: center;
  border: none;
}

.action-btn.primary {
  background: var(--brand);
  color: #fff;
  box-shadow: var(--shadow-press);
}

.action-btn.secondary {
  background: var(--bg-soft);
  color: var(--brand);
}

.recent-card .section-header {
  margin-bottom: 20rpx;
}

.section-title {
  font-size: 30rpx;
  font-weight: 600;
  color: var(--text-title);
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 40rpx 0;
}

.empty-icon {
  width: 84rpx;
  height: 84rpx;
  border-radius: 24rpx;
  font-size: 30rpx;
  font-weight: 600;
  color: var(--brand);
  background: var(--brand-soft);
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 16rpx;
}

.empty-text {
  font-size: 28rpx;
  color: var(--text-body);
  margin-bottom: 8rpx;
}

.empty-hint {
  font-size: 24rpx;
  color: var(--text-muted);
}

.record-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20rpx 0;
  border-bottom: 2rpx solid var(--border-subtle);
}

.record-item:last-child {
  border-bottom: none;
}

.record-date-range {
  display: flex;
  align-items: center;
  gap: 8rpx;
}

.record-date {
  font-size: 28rpx;
  color: var(--text-body);
}

.record-separator {
  color: var(--text-muted);
}

.record-flow {
  padding: 6rpx 16rpx;
  border-radius: 12rpx;
  font-size: 24rpx;
}

.flow-small {
  background: #ebf7ee;
  color: #3d9f5d;
}

.flow-medium {
  background: #fff6e8;
  color: #d58416;
}

.flow-large {
  background: #fdecee;
  color: #d2534f;
}

.cycle-stats-card {
  display: flex;
  justify-content: center;
}

.stat-row {
  display: flex;
  align-items: center;
  width: 100%;
}

.stat-item {
  flex: 1;
  text-align: center;
}

.stat-value {
  font-size: 36rpx;
  font-weight: 600;
  color: var(--brand);
  display: block;
}

.stat-label {
  font-size: 22rpx;
  color: var(--text-subtle);
  margin-top: 4rpx;
  display: block;
}

.stat-divider {
  width: 2rpx;
  height: 40rpx;
  background: var(--border-subtle);
}
</style>