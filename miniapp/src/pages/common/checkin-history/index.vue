<template>
  <view class="page">
    <view class="header-card slide-up">
      <view class="header-icon">📝</view>
      <text class="header-title">打卡历史</text>
      <text class="header-subtitle">你所有的每日打卡记录</text>
    </view>

    <view v-if="logs.length === 0" class="empty-card fade-in">
      <view class="empty-icon">📅</view>
      <text class="empty-text">暂无打卡记录</text>
      <text class="empty-hint">在首页完成每日打卡后，这里会展示记录</text>
      <button class="btn-back" @tap="goHome">去打卡</button>
    </view>

    <view v-else class="logs-list">
      <view v-for="log in logs" :key="log._id || log.date" class="log-card slide-up">
        <view class="log-header">
          <view class="log-date">{{ log.date }}</view>
          <view class="log-mood">{{ moodOptions[log.moodScore - 1]?.emoji || '😐' }}</view>
        </view>
        
        <view v-if="log.symptoms && log.symptoms.length > 0" class="log-symptoms">
          <view v-for="sym in log.symptoms" :key="sym" class="sym-tag">{{ sym }}</view>
        </view>
        
        <view v-if="log.notes" class="log-notes">
          <text class="notes-text">{{ log.notes }}</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { bootstrapSession, useSession } from "../../../composables/useSession";
import { listDailyLogs } from "../../../services/repositories";

const session = useSession();
const logs = ref<any[]>([]);

const moodOptions = [
  { emoji: '😢', label: '很差' },
  { emoji: '😟', label: '不太好' },
  { emoji: '😐', label: '一般' },
  { emoji: '😊', label: '不错' },
  { emoji: '😄', label: '很好' }
];

function goHome() {
  uni.switchTab({ url: "/pages/home/index" });
}

async function loadLogs() {
  if (!session.openid) return;
  const allLogs = await listDailyLogs(session.openid);
  logs.value = allLogs.sort((a, b) => {
    return new Date(b.date).getTime() - new Date(a.date).getTime();
  });
}

onMounted(async () => {
  await bootstrapSession();
  await loadLogs();
});

onShow(async () => {
  await loadLogs();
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
  font-size: 24rpx;
  color: rgba(255,255,255,0.85);
  line-height: 1.5;
}

.empty-card {
  background: #ffffff;
  border-radius: 28rpx;
  padding: 80rpx 32rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.empty-icon {
  font-size: 80rpx;
  margin-bottom: 16rpx;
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
  margin-bottom: 32rpx;
}

.btn-back {
  padding: 16rpx 48rpx;
  background: linear-gradient(135deg, #FF6B8B 0%, #FF8FA3 100%);
  color: #fff;
  font-size: 26rpx;
  border-radius: 40rpx;
  border: none;
  box-shadow: 0 8rpx 24rpx rgba(255, 107, 139, 0.3);
}

.logs-list {
  display: flex;
  flex-direction: column;
  gap: 16rpx;
}

.log-card {
  background: #ffffff;
  border-radius: 24rpx;
  padding: 24rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.log-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16rpx;
}

.log-date {
  font-size: 28rpx;
  font-weight: 500;
  color: #333;
}

.log-mood {
  font-size: 40rpx;
}

.log-symptoms {
  display: flex;
  flex-wrap: wrap;
  gap: 10rpx;
  margin-bottom: 12rpx;
}

.sym-tag {
  padding: 6rpx 16rpx;
  background: #FFF0F3;
  border-radius: 12rpx;
  font-size: 22rpx;
  color: #FF6B8B;
}

.log-notes {
  padding-top: 12rpx;
  border-top: 2rpx solid #F5F5F5;
}

.notes-text {
  font-size: 26rpx;
  color: #666;
  line-height: 1.6;
}
</style>