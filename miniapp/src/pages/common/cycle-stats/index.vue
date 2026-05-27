<template>
  <view class="page">
    <view class="hero-card slide-up">
      <view class="hero-icon">📊</view>
      <text class="hero-title">周期统计</text>
      <text class="hero-subtitle">基于你的历史记录，智能分析周期规律</text>
    </view>

    <view class="stats-grid slide-up">
      <view class="stat-card">
        <view class="stat-icon">🔄</view>
        <text class="stat-value">{{ avgCycle }}</text>
        <text class="stat-unit">天</text>
        <text class="stat-name">平均周期</text>
      </view>
      <view class="stat-card">
        <view class="stat-icon">🩸</view>
        <text class="stat-value">{{ avgPeriod }}</text>
        <text class="stat-unit">天</text>
        <text class="stat-name">平均经期</text>
      </view>
    </view>

    <view class="prediction-card slide-up">
      <view class="prediction-header">
        <view class="prediction-icon">📅</view>
        <text class="prediction-title">预测信息</text>
      </view>
      
      <view class="prediction-row">
        <view class="prediction-item">
          <text class="prediction-label">下次经期</text>
          <text class="prediction-value">{{ nextPeriod }}</text>
        </view>
        <view class="prediction-item">
          <text class="prediction-label">预计排卵日</text>
          <text class="prediction-value">{{ ovulation }}</text>
        </view>
      </view>
    </view>

    <view class="records-card slide-up">
      <view class="card-header">
        <text class="card-title">历史记录</text>
        <text class="record-count">共 {{ records.length }} 条</text>
      </view>
      
      <view v-if="records.length === 0" class="empty-state">
        <view class="empty-icon">📝</view>
        <text class="empty-text">暂无记录</text>
        <text class="empty-hint">开始记录经期后，这里会展示统计数据</text>
      </view>

      <view v-for="(item, index) in records.slice(0, 10)" :key="item._id || item.startDate" class="record-item">
        <view class="record-index">{{ index + 1 }}</view>
        <view class="record-info">
          <view class="record-dates">
            <text class="date-start">{{ item.startDate }}</text>
            <text class="date-sep">~</text>
            <text class="date-end">{{ item.endDate || "进行中" }}</text>
          </view>
          <view class="record-meta">
            <text class="flow-tag" :class="'flow-' + ({小:'small',中:'medium',大:'large'}[item.flowLevel] || 'small')">{{ item.flowLevel }}</text>
            <text class="duration">{{ getDuration(item) }}天</text>
          </view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { bootstrapSession, useSession } from "../../../composables/useSession";
import { listCycleRecords } from "../../../services/repositories";
import { averageCycleLength, averagePeriodLength, ovulationDate, predictNextPeriodDate } from "../../../utils/cycle";

const session = useSession();
const avgCycle = ref(28);
const avgPeriod = ref(5);
const nextPeriod = ref("-");
const ovulation = ref("-");
const records = ref<any[]>([]);

function getDuration(item: any): number {
  if (!item.startDate) return 0;
  const end = item.endDate ? new Date(item.endDate) : new Date(item.startDate);
  const start = new Date(item.startDate);
  return Math.floor((end.getTime() - start.getTime()) / (1000 * 60 * 60 * 24)) + 1;
}

async function loadStats() {
  await bootstrapSession();
  if (!session.openid) return;
  records.value = await listCycleRecords(session.openid);
  avgCycle.value = averageCycleLength(records.value);
  avgPeriod.value = averagePeriodLength(records.value);

  const baseDate = session.profile?.lastPeriodDate || records.value[0]?.startDate;
  if (!baseDate) return;
  nextPeriod.value = predictNextPeriodDate(baseDate, avgCycle.value);
  ovulation.value = ovulationDate(baseDate, avgCycle.value);
}

onMounted(async () => {
  await loadStats();
});

onShow(async () => {
  await loadStats();
});
</script>

<style scoped>
.page {
  padding: 24rpx;
  padding-bottom: 60rpx;
  display: flex;
  flex-direction: column;
  gap: 24rpx;
}

.hero-card {
  background: linear-gradient(135deg, #C88DE8 0%, #E879A8 100%);
  border-radius: 28rpx;
  padding: 40rpx 32rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
}

.hero-icon {
  font-size: 64rpx;
  margin-bottom: 12rpx;
}

.hero-title {
  font-size: 36rpx;
  font-weight: 700;
  color: #fff;
  margin-bottom: 8rpx;
}

.hero-subtitle {
  font-size: 24rpx;
  color: rgba(255,255,255,0.8);
  line-height: 1.5;
}

.stats-grid {
  display: flex;
  gap: 20rpx;
}

.stat-card {
  flex: 1;
  background: #ffffff;
  border-radius: 24rpx;
  padding: 32rpx 20rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.stat-icon {
  font-size: 48rpx;
  margin-bottom: 12rpx;
}

.stat-value {
  font-size: 52rpx;
  font-weight: 700;
  color: #FF6B8B;
  line-height: 1;
}

.stat-unit {
  font-size: 24rpx;
  color: #999;
  margin-top: 4rpx;
}

.stat-name {
  font-size: 24rpx;
  color: #666;
  margin-top: 12rpx;
}

.prediction-card {
  background: #ffffff;
  border-radius: 24rpx;
  padding: 28rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.prediction-header {
  display: flex;
  align-items: center;
  gap: 12rpx;
  margin-bottom: 24rpx;
}

.prediction-icon {
  font-size: 32rpx;
}

.prediction-title {
  font-size: 28rpx;
  font-weight: 600;
  color: #333;
}

.prediction-row {
  display: flex;
  gap: 20rpx;
}

.prediction-item {
  flex: 1;
  background: #F8F9FE;
  border-radius: 16rpx;
  padding: 20rpx;
  text-align: center;
}

.prediction-label {
  font-size: 22rpx;
  color: #888;
  display: block;
  margin-bottom: 8rpx;
}

.prediction-value {
  font-size: 26rpx;
  color: #333;
  font-weight: 500;
  display: block;
}

.records-card {
  background: #ffffff;
  border-radius: 24rpx;
  padding: 28rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20rpx;
}

.card-title {
  font-size: 28rpx;
  font-weight: 600;
  color: #333;
}

.record-count {
  font-size: 24rpx;
  color: #999;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 60rpx 0;
}

.empty-icon {
  font-size: 72rpx;
  margin-bottom: 12rpx;
}

.empty-text {
  font-size: 28rpx;
  color: #666;
  margin-bottom: 8rpx;
}

.empty-hint {
  font-size: 24rpx;
  color: #999;
  text-align: center;
  line-height: 1.5;
}

.record-item {
  display: flex;
  align-items: center;
  gap: 16rpx;
  padding: 20rpx 0;
  border-bottom: 2rpx solid #F5F5F5;
}

.record-item:last-child {
  border-bottom: none;
}

.record-index {
  width: 40rpx;
  height: 40rpx;
  border-radius: 50%;
  background: #FFF0F3;
  color: #FF6B8B;
  font-size: 22rpx;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
}

.record-info {
  flex: 1;
}

.record-dates {
  display: flex;
  align-items: center;
  gap: 8rpx;
  margin-bottom: 8rpx;
}

.date-start, .date-end {
  font-size: 26rpx;
  color: #333;
}

.date-sep {
  color: #999;
}

.record-meta {
  display: flex;
  align-items: center;
  gap: 12rpx;
}

.flow-tag {
  padding: 4rpx 12rpx;
  border-radius: 8rpx;
  font-size: 22rpx;
}

.flow-small {
  background: #E8F5E9;
  color: #4CAF50;
}

.flow-medium {
  background: #FFF3E0;
  color: #FF9800;
}

.flow-large {
  background: #FFEBEE;
  color: #F44336;
}

.duration {
  font-size: 22rpx;
  color: #999;
}
</style>