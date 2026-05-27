<template>
  <view class="page">
    <view class="profile-card slide-up">
      <view class="profile-header">
        <view class="avatar" @tap="handleWeChatProfileSync">
          <image v-if="profile?.avatarUrl" :src="profile.avatarUrl" class="avatar-image" mode="aspectFill" />
          <text v-else class="avatar-fallback">我</text>
        </view>
        <view class="profile-info">
          <text class="nickname">{{ profile?.nickname || "未填写昵称" }}</text>
          <text class="profile-id">ID：{{ profile?.openid || "未登录" }}</text>
          <text class="profile-hint">点击头像同步微信昵称和头像</text>
        </view>
        <view class="edit-btn" @tap="showEditProfile">编辑</view>
      </view>

      <view class="profile-stats">
        <view class="stat-item">
          <text class="stat-value">{{ profile?.cycleLength || 28 }}</text>
          <text class="stat-label">周期长度</text>
        </view>
        <view class="stat-divider"></view>
        <view class="stat-item">
          <text class="stat-value">{{ profile?.periodLength || 5 }}</text>
          <text class="stat-label">经期天数</text>
        </view>
        <view class="stat-divider"></view>
        <view class="stat-item">
          <text class="stat-value">{{ profile?.lastPeriodDate || "-" }}</text>
          <text class="stat-label">上次经期</text>
        </view>
      </view>
    </view>

    <view class="menu-card slide-up">
      <view class="menu-section">
        <text class="menu-title">健康管理</text>
        <view class="menu-item" @tap="goFavorites">
          <view class="menu-icon">收</view>
          <text class="menu-text">我的收藏</text>
          <text class="menu-arrow">→</text>
        </view>
        <view class="menu-item" @tap="goHealthMetrics">
          <view class="menu-icon">健</view>
          <text class="menu-text">健康指标记录</text>
          <text class="menu-arrow">→</text>
        </view>
        <view class="menu-item" @tap="goLifestyle">
          <view class="menu-icon">生</view>
          <text class="menu-text">生活偏好设置</text>
          <text class="menu-arrow">→</text>
        </view>
        <view class="menu-item" @tap="goNotificationSettings">
          <view class="menu-icon">提</view>
          <text class="menu-text">提醒设置</text>
          <view class="setting-hint">{{ templateHint }}</view>
          <text class="menu-arrow">→</text>
        </view>
      </view>
    </view>

    <view class="menu-card slide-up">
      <view class="menu-section">
        <text class="menu-title">数据与隐私</text>
        <view class="menu-item" @tap="handleExport">
          <view class="menu-icon">导</view>
          <text class="menu-text">导出我的数据</text>
          <text class="menu-arrow">→</text>
        </view>
        <view class="menu-item" @tap="goPrivacyPolicy">
          <view class="menu-icon">隐</view>
          <text class="menu-text">隐私政策</text>
          <text class="menu-arrow">→</text>
        </view>
        <view class="menu-item" @tap="goUserAgreement">
          <view class="menu-icon">协</view>
          <text class="menu-text">用户协议</text>
          <text class="menu-arrow">→</text>
        </view>
      </view>
    </view>

    <view class="danger-card slide-up">
      <view class="menu-item danger" @tap="handleDeleteAccount">
        <view class="menu-icon danger-icon">删</view>
        <text class="menu-text danger-text">注销账号并删除数据</text>
      </view>
    </view>

    <view class="version-info fade-in">
      <text class="version-text">月事记 v1.0.0</text>
      <text class="medical-note">本产品仅用于健康管理参考，不构成医疗诊断或治疗建议。</text>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { bootstrapSession, refreshSessionProfile, useSession } from "../../composables/useSession";
import { deleteAccount, exportUserData } from "../../services/account";
import { getWeChatUserProfile } from "../../services/auth";
import { updateUserProfile } from "../../services/repositories";
import { subscribeDailyReminder } from "../../services/subscription";
import { APP_CONFIG, hasValidDailyTemplateId } from "../../config/app";

const session = useSession();
const profile = computed(() => session.profile);
const templateHint = computed(() => APP_CONFIG.dailyReminderTemplateId ? "已配置" : "未配置");

function goHealthMetrics() {
  uni.navigateTo({ url: "/pages/common/health-metrics/index" });
}

function goFavorites() {
  uni.navigateTo({ url: "/pages/common/favorites/index" });
}

function goLifestyle() {
  uni.navigateTo({ url: "/pages/common/lifestyle-settings/index" });
}

function goNotificationSettings() {
  if (!hasValidDailyTemplateId()) {
    uni.showModal({
      title: "提醒未启用",
      content: "请先在配置中填写订阅消息模板 ID，再开启提醒。"
    });
    return;
  }
  subscribeDailyReminder(APP_CONFIG.dailyReminderTemplateId).then(accepted => {
    uni.showToast({
      title: accepted ? "已订阅" : "未订阅",
      icon: accepted ? "success" : "none"
    });
  });
}

function goPrivacyPolicy() {
  uni.navigateTo({ url: "/pages/common/legal/index?type=privacy" });
}

function goUserAgreement() {
  uni.navigateTo({ url: "/pages/common/legal/index?type=agreement" });
}

function showEditProfile() {
  uni.navigateTo({ url: "/pages/common/profile-edit/index" });
}

async function handleWeChatProfileSync() {
  if (!session.openid) {
    uni.showToast({ title: "请先登录", icon: "none" });
    return;
  }
  try {
    const wechatProfile = await getWeChatUserProfile();
    if (!wechatProfile) {
      uni.showToast({ title: "当前环境不支持", icon: "none" });
      return;
    }
    await updateUserProfile(session.openid, {
      nickname: wechatProfile.nickname || session.profile?.nickname || "",
      avatarUrl: wechatProfile.avatarUrl || "",
      hasCompletedOnboarding: true
    });
    await refreshSessionProfile();
    uni.showToast({ title: "微信信息已同步", icon: "success" });
  } catch (error: any) {
    const message = String(error?.errMsg || error?.message || "");
    if (message.includes("cancel")) {
      uni.showToast({ title: "已取消授权", icon: "none" });
      return;
    }
    uni.showToast({ title: "微信授权失败", icon: "none" });
  }
}

async function handleExport() {
  if (!session.openid) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  try {
    uni.showLoading({ title: '导出中...' });
    const data = await exportUserData(session.openid);
    uni.hideLoading();
    uni.setClipboardData({
      data: JSON.stringify(data, null, 2),
      success: () => {
        uni.showToast({ title: '已复制到剪贴板', icon: 'success' });
      }
    });
  } catch (e) {
    uni.hideLoading();
    uni.showToast({ title: '导出失败', icon: 'error' });
  }
}

async function handleDeleteAccount() {
  if (!session.openid) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  const confirmed = await new Promise<boolean>((resolve) => {
    uni.showModal({
      title: "确认注销",
      content: "注销后将删除所有云端记录，无法恢复。",
      success(result) {
        resolve(Boolean(result.confirm));
      }
    });
  });
  if (!confirmed) return;
  try {
    uni.showLoading({ title: '注销中...' });
    await deleteAccount(session.openid);
    uni.hideLoading();
    uni.showToast({ title: '已注销', icon: 'success' });
  } catch (e) {
    uni.hideLoading();
    uni.showToast({ title: '注销失败', icon: 'error' });
  }
}

onMounted(async () => {
  await bootstrapSession();
});

onShow(async () => {
  await refreshSessionProfile();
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

.profile-card {
  background: var(--bg-card);
  border-radius: var(--radius-lg);
  padding: 32rpx 28rpx;
  box-shadow: var(--shadow-soft);
}

.profile-header {
  display: flex;
  align-items: center;
  gap: 24rpx;
  margin-bottom: 32rpx;
}

.avatar {
  width: 100rpx;
  height: 100rpx;
  border-radius: 50%;
  background: var(--bg-soft);
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  border: 2rpx solid var(--border-subtle);
}

.avatar-image {
  width: 100%;
  height: 100%;
}

.avatar-fallback {
  font-size: 40rpx;
  color: var(--text-subtle);
}

.profile-info {
  flex: 1;
}

.nickname {
  font-size: 36rpx;
  font-weight: 600;
  color: var(--text-title);
  display: block;
  margin-bottom: 8rpx;
}

.profile-id {
  font-size: 24rpx;
  color: var(--text-subtle);
  display: block;
}

.profile-hint {
  font-size: 20rpx;
  color: var(--text-muted);
  margin-top: 6rpx;
  display: block;
}

.edit-btn {
  font-size: 22rpx;
  color: var(--brand);
  padding: 10rpx 18rpx;
  border-radius: 16rpx;
  background: var(--brand-soft);
}

.profile-stats {
  display: flex;
  align-items: center;
  background: var(--bg-soft);
  border-radius: 20rpx;
  padding: 24rpx 16rpx;
}

.stat-item {
  flex: 1;
  text-align: center;
}

.stat-value {
  font-size: 32rpx;
  font-weight: 600;
  color: var(--text-title);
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

.menu-card, .danger-card {
  background: var(--bg-card);
  border-radius: var(--radius-lg);
  padding: 28rpx;
  box-shadow: var(--shadow-soft);
}

.menu-section {
  display: flex;
  flex-direction: column;
  gap: 4rpx;
}

.menu-title {
  font-size: 24rpx;
  color: var(--text-muted);
  margin-bottom: 12rpx;
}

.menu-item {
  display: flex;
  align-items: center;
  gap: 16rpx;
  padding: 24rpx 16rpx;
  border-radius: 16rpx;
  transition: background 0.2s;
}

.menu-item:active {
  background: var(--bg-soft);
}

.menu-icon {
  width: 52rpx;
  height: 52rpx;
  border-radius: 14rpx;
  background: var(--bg-soft);
  color: var(--text-subtle);
  font-size: 22rpx;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
}

.menu-text {
  flex: 1;
  font-size: 28rpx;
  color: var(--text-body);
}

.menu-text.danger-text {
  color: #dc4b4b;
}

.menu-arrow {
  font-size: 28rpx;
  color: var(--text-muted);
}

.setting-hint {
  font-size: 22rpx;
  color: var(--text-muted);
  margin-left: auto;
  margin-right: 8rpx;
}

.danger-card {
  padding: 16rpx 28rpx;
}

.menu-item.danger {
  justify-content: center;
}

.danger-icon {
  background: #fdecef;
  color: #dc4b4b;
}

.version-info {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 32rpx 0;
  gap: 8rpx;
}

.version-text {
  font-size: 24rpx;
  color: var(--text-muted);
}

.medical-note {
  font-size: 22rpx;
  color: var(--text-muted);
  text-align: center;
  line-height: 1.5;
}
</style>