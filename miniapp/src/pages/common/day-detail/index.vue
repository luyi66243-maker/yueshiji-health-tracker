<template>
  <view class="page">
    <view class="header-card slide-up">
      <view class="header-icon">📅</view>
      <text class="header-title">日详情</text>
      <text class="header-subtitle">{{ selectedDate }}</text>
    </view>

    <view class="info-card slide-up">
      <view class="info-header">
        <view class="info-icon">🌸</view>
        <text class="info-title">当天状态</text>
      </view>

      <view v-if="dailyLog" class="detail-content">
        <view class="detail-row">
          <text class="detail-label">心情</text>
          <text class="detail-value">{{ moodOptions[dailyLog.moodScore - 1]?.emoji || '未记录' }}</text>
        </view>
        <view class="detail-row">
          <text class="detail-label">症状</text>
          <text class="detail-value">{{ dailyLog.symptoms?.join('、') || '无' }}</text>
        </view>
        <view class="detail-row" v-if="dailyLog.notes">
          <text class="detail-label">备注</text>
          <text class="detail-value">{{ dailyLog.notes }}</text>
        </view>
      </view>
      
      <view v-else class="empty-state">
        <view class="empty-icon">📝</view>
        <text class="empty-text">当天暂无记录</text>
        <button class="add-btn" @tap="goCheckin">去打卡</button>
      </view>
    </view>

    <view class="period-info-card slide-up">
      <view class="period-header">
        <view class="period-icon">🩸</view>
        <text class="period-title">经期信息</text>
      </view>
      
      <view v-if="periodRecord" class="period-detail">
        <view class="detail-row">
          <text class="detail-label">日期范围</text>
          <text class="detail-value">{{ periodRecord.startDate }} ~ {{ periodRecord.endDate || '进行中' }}</text>
        </view>
        <view class="detail-row">
          <text class="detail-label">经血量</text>
          <text class="detail-value">{{ periodRecord.flowLevel }}</text>
        </view>
      </view>
      
      <view v-else class="empty-state">
        <view class="empty-icon">🩸</view>
        <text class="empty-text">当天暂无经期记录</text>
        <button class="add-btn" @tap="goRecord">登记经期</button>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { bootstrapSession, useSession } from "../../../composables/useSession";
import { listDailyLogs } from "../../../services/repositories";
import { listCycleRecords } from "../../../services/repositories";

const session = useSession();
const selectedDate = ref("");
const dailyLog = ref<any>(null);
const periodRecord = ref<any>(null);

const moodOptions = [
  { emoji: '😢', label: '很差' },
  { emoji: '😟', label: '不太好' },
  { emoji: '😐', label: '一般' },
  { emoji: '😊', label: '不错' },
  { emoji: '😄', label: '很好' }
];

function goCheckin() {
  uni.switchTab({ url: "/pages/home/index" });
}

function goRecord() {
  uni.navigateTo({ url: `/pages/common/period-record/index?date=${selectedDate.value}` });
}

async function loadDayDetailData() {
  if (!selectedDate.value) return;
  await bootstrapSession();
  if (!session.openid) return;

  const logs = await listDailyLogs(session.openid);
  dailyLog.value = logs.find((l) => l.date === selectedDate.value) || null;

  const records = await listCycleRecords(session.openid);
  periodRecord.value = records.find(
    (r) => r.startDate <= selectedDate.value && (r.endDate || r.startDate) >= selectedDate.value
  ) || null;
}

onMounted(async () => {
  const pages = getCurrentPages();
  const current = pages[pages.length - 1];
  const date = current?.options?.date as string;
  selectedDate.value = date || "";
  await loadDayDetailData();
});

onShow(async () => {
  await loadDayDetailData();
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

.header-card {
  background: linear-gradient(135deg, #FFB3C1 0%, #FFC0CB 100%);
  border-radius: 28rpx;
  padding: 40rpx 32rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
}

.header-icon {
  font-size: 64rpx;
  margin-bottom: 12rpx;
}

.header-title {
  font-size: 36rpx;
  font-weight: 700;
  color: #fff;
  margin-bottom: 8rpx;
}

.header-subtitle {
  font-size: 28rpx;
  color: rgba(255,255,255,0.85);
}

.info-card, .period-info-card {
  background: #ffffff;
  border-radius: 28rpx;
  padding: 28rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.info-header, .period-header {
  display: flex;
  align-items: center;
  gap: 12rpx;
  margin-bottom: 24rpx;
}

.info-icon, .period-icon {
  font-size: 36rpx;
}

.info-title, .period-title {
  font-size: 28rpx;
  font-weight: 600;
  color: #333;
}

.detail-content, .period-detail {
  display: flex;
  flex-direction: column;
  gap: 20rpx;
}

.detail-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16rpx 0;
  border-bottom: 2rpx solid #F5F5F5;
}

.detail-row:last-child {
  border-bottom: none;
}

.detail-label {
  font-size: 26rpx;
  color: #888;
}

.detail-value {
  font-size: 26rpx;
  color: #333;
  font-weight: 500;
  text-align: right;
  max-width: 60%;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 40rpx 0;
  gap: 16rpx;
}

.empty-icon {
  font-size: 64rpx;
}

.empty-text {
  font-size: 26rpx;
  color: #999;
}

.add-btn {
  margin-top: 12rpx;
  padding: 16rpx 48rpx;
  background: linear-gradient(135deg, #FF6B8B 0%, #FF8FA3 100%);
  color: #fff;
  font-size: 26rpx;
  border-radius: 40rpx;
  border: none;
  box-shadow: 0 8rpx 24rpx rgba(255, 107, 139, 0.3);
}
</style>