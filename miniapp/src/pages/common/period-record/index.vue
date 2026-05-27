<template>
  <view class="page">
    <view class="header-card slide-up">
      <view class="header-icon">🩸</view>
      <text class="header-title">登记经期</text>
      <text class="header-subtitle">记录你的经期信息，帮助更精准的预测</text>
    </view>

    <view class="form-card slide-up">
      <view class="form-group">
        <text class="form-label">开始日期</text>
        <picker mode="date" :value="startDate" @change="onStartChange">
          <view class="picker-input">
            <text class="picker-text" :class="{ 'has-value': startDate }">{{ startDate || '请选择日期' }}</text>
            <text class="picker-arrow">📅</text>
          </view>
        </picker>
      </view>

      <view class="form-group">
        <text class="form-label">结束日期</text>
        <picker mode="date" :value="endDate" @change="onEndChange">
          <view class="picker-input">
            <text class="picker-text" :class="{ 'has-value': endDate }">{{ endDate || '请选择日期' }}</text>
            <text class="picker-arrow">📅</text>
          </view>
        </picker>
      </view>

      <view class="form-group">
        <text class="form-label">经血量</text>
        <view class="flow-selector">
          <view 
            v-for="level in flowLevels" 
            :key="level"
            class="flow-option"
            :class="{ 'flow-active': flowLevel === level }"
            @tap="selectFlow(level)"
          >
            <text class="flow-icon">{{ flowIcons[level] }}</text>
            <text class="flow-label">{{ level }}</text>
          </view>
        </view>
      </view>

      <view class="form-group">
        <text class="form-label">备注（选填）</text>
        <textarea 
          :value="notes"
          @input="onNotesInput" 
          class="textarea form-textarea-base" 
          placeholder="如：有腹痛、头晕等症状..." 
          maxlength="120"
          :auto-height="true"
        />
      </view>

      <button class="btn-primary" :class="{ 'btn-loading': submitting }" @tap="submitRecord" :disabled="submitting">
        {{ submitting ? '保存中...' : '保存记录' }}
      </button>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { bootstrapSession, useSession } from "../../../composables/useSession";
import { addCycleRecord, updateUserProfile } from "../../../services/repositories";
import { formatISODate } from "../../../utils/date";

const session = useSession();
const submitting = ref(false);
const today = formatISODate(new Date());
const flowLevels = ["小", "中", "大"];
const flowIcons: Record<string, string> = { "小": "💧", "中": "💧💧", "大": "💧💧💧" };

const startDate = ref(today);
const endDate = ref(today);
const flowLevel = ref("中");
const notes = ref("");

function onStartChange(event: { detail: { value: string } }) {
  startDate.value = event.detail.value;
}
function onEndChange(event: { detail: { value: string } }) {
  endDate.value = event.detail.value;
}
function selectFlow(level: string) {
  flowLevel.value = level;
}

async function submitRecord() {
  if (!session.openid) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  if (!startDate.value) {
    uni.showToast({ title: '请选择开始日期', icon: 'none' });
    return;
  }
  if (new Date(endDate.value).getTime() < new Date(startDate.value).getTime()) {
    uni.showToast({ title: "结束日期不能早于开始日期", icon: "none" });
    return;
  }
  submitting.value = true;
  try {
    const now = new Date().toISOString();
    await addCycleRecord({
      openid: session.openid,
      startDate: startDate.value,
      endDate: endDate.value,
      flowLevel: flowLevel.value,
      symptoms: [],
      notes: notes.value,
      createdAt: now
    });

    await updateUserProfile(session.openid, {
      lastPeriodDate: startDate.value,
      flowLevel: flowLevel.value
    });
    if (session.profile) {
      session.profile = {
        ...session.profile,
        lastPeriodDate: startDate.value,
        flowLevel: flowLevel.value,
        updatedAt: now
      };
    }
    uni.showToast({ title: "记录成功 🎉", icon: "success" });
    setTimeout(() => {
      uni.navigateBack();
    }, 1500);
  } catch (e) {
    uni.showToast({ title: '保存失败，请重试', icon: 'error' });
  } finally {
    submitting.value = false;
  }
}

onMounted(async () => {
  const pages = getCurrentPages();
  const current = pages[pages.length - 1];
  const selectedDate = current?.options?.date as string;
  if (selectedDate) {
    startDate.value = selectedDate;
    endDate.value = selectedDate;
  }
  await bootstrapSession();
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
  color: rgba(255,255,255,0.8);
  line-height: 1.5;
}

.form-card {
  background: #ffffff;
  border-radius: 28rpx;
  padding: 32rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.form-group {
  margin-bottom: 28rpx;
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

.flow-selector {
  display: flex;
  gap: 16rpx;
}

.flow-option {
  flex: 1;
  background: #F8F9FE;
  border-radius: 20rpx;
  padding: 24rpx 16rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8rpx;
  transition: all 0.2s;
}

.flow-option.flow-active {
  background: linear-gradient(135deg, #FFF0F3 0%, #FFE5EB 100%);
  box-shadow: 0 4rpx 12rpx rgba(255, 107, 139, 0.2);
}

.flow-icon {
  font-size: 36rpx;
}

.flow-label {
  font-size: 26rpx;
  color: #666;
}

.flow-option.flow-active .flow-label {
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
  margin-top: 12rpx;
}

.btn-primary.btn-loading {
  opacity: 0.7;
}
</style>