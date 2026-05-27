<template>
  <view class="page">
    <view class="header-card slide-up">
      <view class="header-avatar" @tap="syncWeChatProfile">
        <image v-if="session.profile?.avatarUrl" :src="session.profile.avatarUrl" class="header-avatar-image" mode="aspectFill" />
        <text v-else class="header-avatar-fallback">👤</text>
      </view>
      <text class="header-title">编辑个人档案</text>
      <text class="header-subtitle">完善你的信息，获取更精准的预测</text>
      <text class="header-sync-tip">点击头像同步微信昵称和头像</text>
    </view>

    <view class="form-card slide-up">
      <view class="form-group">
        <text class="form-label">昵称</text>
        <input :value="nickname" @input="onNicknameInput" class="input-field form-input-base" placeholder="请输入昵称" maxlength="20" />
      </view>

      <view class="form-group">
        <text class="form-label">平均周期长度（天）</text>
        <view class="number-selector">
          <view class="num-btn" @tap="decrement('cycleLength')">－</view>
          <text class="num-value">{{ cycleLength }}</text>
          <view class="num-btn" @tap="increment('cycleLength')">＋</view>
        </view>
      </view>

      <view class="form-group">
        <text class="form-label">平均经期天数</text>
        <view class="number-selector">
          <view class="num-btn" @tap="decrement('periodLength')">－</view>
          <text class="num-value">{{ periodLength }}</text>
          <view class="num-btn" @tap="increment('periodLength')">＋</view>
        </view>
      </view>

      <view class="form-group">
        <text class="form-label">上次经期开始日期</text>
        <picker mode="date" :value="lastPeriodDate" @change="onDateChange">
          <view class="picker-input">
            <text class="picker-text" :class="{ 'has-value': lastPeriodDate }">{{ lastPeriodDate || '请选择日期' }}</text>
            <text class="picker-arrow">📅</text>
          </view>
        </picker>
      </view>

      <view class="form-group">
        <text class="form-label">健康管理目标</text>
        <view class="goal-grid">
          <view 
            v-for="goal in goals" 
            :key="goal"
            class="goal-option"
            :class="{ 'goal-active': healthGoal === goal }"
            @tap="selectGoal(goal)"
          >
            <text class="goal-icon">{{ goalIcons[goal] || '🎯' }}</text>
            <text class="goal-label">{{ goal }}</text>
          </view>
        </view>
      </view>

      <view class="form-group">
        <text class="form-label">是否有痛经</text>
        <switch :checked="hasDysmenorrhea" @change="toggleDysmenorrhea" color="#FF6B8B" />
      </view>

      <view class="form-group">
        <text class="form-label">是否有贫血史</text>
        <switch :checked="hasAnemia" @change="toggleAnemia" color="#FF6B8B" />
      </view>

      <button class="btn-primary" :class="{ 'btn-loading': submitting }" @tap="saveProfile" :disabled="submitting">
        {{ submitting ? '保存中...' : '保存档案' }}
      </button>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { bootstrapSession, refreshSessionProfile, useSession } from "../../../composables/useSession";
import { getWeChatUserProfile } from "../../../services/auth";
import { updateUserProfile } from "../../../services/repositories";

const session = useSession();
const submitting = ref(false);

const nickname = ref("");
const cycleLength = ref(28);
const periodLength = ref(5);
const lastPeriodDate = ref("");
const healthGoal = ref("规律记录");
const hasDysmenorrhea = ref(false);
const hasAnemia = ref(false);

const goals = ["规律记录", "备孕参考", "经期预测", "健康追踪"];
const goalIcons: Record<string, string> = {
  "规律记录": "📋",
  "备孕参考": "🤰",
  "经期预测": "🔮",
  "健康追踪": "💪"
};

function selectGoal(goal: string) {
  healthGoal.value = goal;
}

function onNicknameInput(e: any) {
  nickname.value = e.detail.value;
}

function toggleDysmenorrhea(e: any) {
  hasDysmenorrhea.value = e.detail.value;
}

function toggleAnemia(e: any) {
  hasAnemia.value = e.detail.value;
}

function onDateChange(e: any) {
  lastPeriodDate.value = e.detail.value;
}

async function syncWeChatProfile() {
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
      nickname: wechatProfile.nickname || nickname.value,
      avatarUrl: wechatProfile.avatarUrl || "",
      hasCompletedOnboarding: true
    });
    nickname.value = wechatProfile.nickname || nickname.value;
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

function increment(field: 'cycleLength' | 'periodLength') {
  if (field === 'cycleLength' && cycleLength.value < 45) {
    cycleLength.value++;
  } else if (field === 'periodLength' && periodLength.value < 10) {
    periodLength.value++;
  }
}

function decrement(field: 'cycleLength' | 'periodLength') {
  if (field === 'cycleLength' && cycleLength.value > 20) {
    cycleLength.value--;
  } else if (field === 'periodLength' && periodLength.value > 2) {
    periodLength.value--;
  }
}

async function saveProfile() {
  if (!session.openid) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  if (!nickname.value.trim()) {
    uni.showToast({ title: '请填写昵称', icon: 'none' });
    return;
  }
  submitting.value = true;
  try {
    const patch = {
      nickname: nickname.value,
      cycleLength: cycleLength.value,
      periodLength: periodLength.value,
      lastPeriodDate: lastPeriodDate.value || undefined,
      healthGoal: healthGoal.value,
      hasDysmenorrhea: hasDysmenorrhea.value,
      hasAnemia: hasAnemia.value,
      hasCompletedOnboarding: true
    };
    await updateUserProfile(session.openid, {
      ...patch
    });
    await refreshSessionProfile();
    uni.showToast({ title: '档案已保存 ✅', icon: 'success' });
    setTimeout(() => {
      uni.navigateBack();
    }, 1500);
  } catch (e: any) {
    uni.showToast({ title: e?.message || '保存失败', icon: 'none' });
  } finally {
    submitting.value = false;
  }
}

onMounted(async () => {
  await bootstrapSession();
  const profile = session.profile;
  if (profile) {
    nickname.value = profile.nickname || "";
    cycleLength.value = profile.cycleLength || 28;
    periodLength.value = profile.periodLength || 5;
    lastPeriodDate.value = profile.lastPeriodDate || "";
    healthGoal.value = profile.healthGoal || "规律记录";
    hasDysmenorrhea.value = profile.hasDysmenorrhea || false;
    hasAnemia.value = profile.hasAnemia || false;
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
  background: linear-gradient(135deg, #FF6B8B 0%, #FF8FA3 100%);
  border-radius: 28rpx;
  padding: 40rpx 32rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
}

.header-avatar {
  width: 96rpx;
  height: 96rpx;
  border-radius: 50%;
  overflow: hidden;
  background: rgba(255,255,255,0.2);
  border: 4rpx solid rgba(255,255,255,0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 12rpx;
}

.header-avatar-image {
  width: 100%;
  height: 100%;
}

.header-avatar-fallback {
  font-size: 56rpx;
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

.header-sync-tip {
  margin-top: 8rpx;
  font-size: 20rpx;
  color: rgba(255,255,255,0.9);
}

.form-card {
  background: #ffffff;
  border-radius: 28rpx;
  padding: 32rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.form-group {
  margin-bottom: 24rpx;
}

.form-label {
  font-size: 28rpx;
  color: #333;
  font-weight: 500;
  margin-bottom: 12rpx;
  display: block;
}

.picker-input {
  background: #F8F9FE;
  border-radius: 16rpx;
  padding: 20rpx;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.picker-text {
  font-size: 28rpx;
  color: #999;
}

.picker-text.has-value {
  color: #333;
}

.picker-arrow {
  font-size: 32rpx;
}

.number-selector {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 32rpx;
  background: #F8F9FE;
  border-radius: 16rpx;
  padding: 20rpx;
}

.num-btn {
  width: 64rpx;
  height: 64rpx;
  border-radius: 50%;
  background: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 32rpx;
  color: #FF6B8B;
  box-shadow: 0 2rpx 8rpx rgba(0,0,0,0.08);
}

.num-btn:active {
  background: #FFF0F3;
}

.num-value {
  font-size: 48rpx;
  font-weight: 600;
  color: #333;
  min-width: 100rpx;
  text-align: center;
}

.goal-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 12rpx;
}

.goal-option {
  padding: 16rpx 20rpx;
  background: #F8F9FE;
  border-radius: 16rpx;
  display: flex;
  align-items: center;
  gap: 8rpx;
  transition: all 0.2s;
}

.goal-option.goal-active {
  background: linear-gradient(135deg, #FFF0F3 0%, #FFE5EB 100%);
  box-shadow: 0 4rpx 12rpx rgba(255, 107, 139, 0.2);
}

.goal-icon {
  font-size: 28rpx;
}

.goal-label {
  font-size: 24rpx;
  color: #666;
}

.goal-option.goal-active .goal-label {
  color: #FF6B8B;
  font-weight: 500;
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
  margin-top: 8rpx;
}

.btn-primary.btn-loading {
  opacity: 0.7;
}
</style>