<template>
  <view class="page">
    <view class="header-card slide-up">
      <view class="header-icon">🌿</view>
      <text class="header-title">生活偏好设置</text>
      <text class="header-subtitle">自定义你的健康管理体验</text>
    </view>

    <view class="settings-card slide-up">
      <view class="section-title">经期提醒</view>
      
      <view class="setting-item">
        <text class="setting-label">提醒开关</text>
        <switch :checked="remindersEnabled" @change="toggleReminders" color="#FF6B8B" />
      </view>

      <view v-if="remindersEnabled" class="setting-item">
        <text class="setting-label">提醒周期</text>
        <view class="value-selector">
          <picker :range="reminderDays" :value="reminderDayIndex" @change="onReminderDaysChange">
            <view class="selector-value">{{ reminderDays[reminderDayIndex] }}</view>
          </picker>
        </view>
      </view>

      <view v-if="remindersEnabled" class="setting-item">
        <text class="setting-label">提醒时间</text>
        <picker mode="time" :value="reminderTime" @change="onTimeChange">
          <view class="selector-value">{{ reminderTime }}</view>
        </picker>
      </view>
    </view>

    <view class="settings-card slide-up">
      <view class="section-title">隐私设置</view>
      
      <view class="setting-item">
        <text class="setting-label">显示敏感内容</text>
        <switch :checked="showSensitive" @change="toggleSensitive" color="#FF6B8B" />
      </view>

      <view class="setting-item">
        <text class="setting-label">使用生物识别解锁</text>
        <view class="selector-value disabled">暂未支持</view>
      </view>
    </view>

    <view class="settings-card slide-up">
      <view class="section-title">显示设置</view>
      
      <view class="setting-item">
        <text class="setting-label">日期格式</text>
        <view class="value-selector">
          <picker :range="dateFormats" :value="dateFormatIndex" @change="onDateFormatChange">
            <view class="selector-value">{{ dateFormats[dateFormatIndex] }}</view>
          </picker>
        </view>
      </view>

      <view class="setting-item">
        <text class="setting-label">周期开始日</text>
        <view class="value-selector">
          <picker :range="weekStartOptions" :value="weekStartIndex" @change="onWeekStartChange">
            <view class="selector-value">{{ weekStartOptions[weekStartIndex] }}</view>
          </picker>
        </view>
      </view>
    </view>

    <button class="btn-primary" @tap="saveSettings">
      保存设置
    </button>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { bootstrapSession, useSession } from "../../../composables/useSession";
import { updateUserProfile } from "../../../services/repositories";

const session = useSession();
const remindersEnabled = ref(true);
const reminderDays = ["经期前7天", "经期前3天", "经期前1天", "经期中每天"];
const reminderDayIndex = ref(1);
const reminderTime = ref("08:00");
const showSensitive = ref(true);
const dateFormats = ["YYYY-MM-DD", "MM/DD/YYYY", "DD/MM/YYYY"];
const dateFormatIndex = ref(0);
const weekStartOptions = ["周一", "周日"];
const weekStartIndex = ref(0);

function toggleReminders(e: any) {
  remindersEnabled.value = e.detail.value;
}

function toggleSensitive(e: any) {
  showSensitive.value = e.detail.value;
}

function onReminderDaysChange(e: any) {
  reminderDayIndex.value = e.detail.value;
}

function onTimeChange(e: any) {
  reminderTime.value = e.detail.value;
}

function onDateFormatChange(e: any) {
  dateFormatIndex.value = e.detail.value;
}

function onWeekStartChange(e: any) {
  weekStartIndex.value = e.detail.value;
}

async function saveSettings() {
  if (!session.openid) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  try {
    await updateUserProfile(session.openid, {
      reminderEnabled: remindersEnabled.value,
      reminderTime: reminderTime.value,
      showSensitiveContent: showSensitive.value,
      dateFormat: dateFormats[dateFormatIndex.value],
      weekStart: weekStartOptions[weekStartIndex.value]
    });
    uni.showToast({ title: '设置已保存 ✅', icon: 'success' });
  } catch (e) {
    uni.showToast({ title: '保存失败', icon: 'error' });
  }
}

onMounted(async () => {
  await bootstrapSession();
  const profile = session.profile;
  if (profile) {
    remindersEnabled.value = profile.reminderEnabled ?? true;
    reminderTime.value = profile.reminderTime ?? "08:00";
    showSensitive.value = profile.showSensitiveContent ?? true;
  }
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
  background: linear-gradient(135deg, #A8E6CF 0%, #88D8B0 100%);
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

.settings-card {
  background: #ffffff;
  border-radius: 28rpx;
  padding: 28rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.section-title {
  font-size: 28rpx;
  font-weight: 600;
  color: #333;
  margin-bottom: 20rpx;
  padding-bottom: 12rpx;
  border-bottom: 2rpx solid #F0F0F0;
}

.setting-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20rpx 0;
  border-bottom: 2rpx solid #F5F5F5;
}

.setting-item:last-child {
  border-bottom: none;
}

.setting-label {
  font-size: 28rpx;
  color: #333;
}

.value-selector {
  display: flex;
  align-items: center;
}

.selector-value {
  font-size: 26rpx;
  color: #888;
  padding: 8rpx 16rpx;
  background: #F8F9FE;
  border-radius: 12rpx;
}

.selector-value.disabled {
  color: #CCC;
}

.btn-primary {
  width: 100%;
  height: 88rpx;
  border-radius: 44rpx;
  background: linear-gradient(135deg, #FF6B8B 0%, #FF8FA3 100%);
  color: #fff;
  font-size: 32rpx;
  font-weight: 500;
  display: flex;
  align-items: center;
  justify-content: center;
  border: none;
  box-shadow: 0 8rpx 24rpx rgba(255, 107, 139, 0.3);
}
</style>