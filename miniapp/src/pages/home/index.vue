<template>
  <view class="page">
    <view class="hero-card slide-up">
      <view class="hero-content">
        <view class="greeting">你好，{{ nickname }}</view>
        <view class="phase-badge">
          <view class="phase-dot"></view>
          <text>{{ phase }}</text>
        </view>
        <view class="countdown-row">
          <view class="countdown-item">
            <text class="countdown-num">{{ daysUntil }}</text>
            <text class="countdown-label">天后经期</text>
          </view>
          <view class="divider"></view>
          <view class="countdown-item">
            <text class="countdown-num">{{ cycleDay }}</text>
            <text class="countdown-label">周期第几天</text>
          </view>
        </view>
      </view>
    </view>

    <view class="quick-nav slide-up">
      <view class="nav-item" @tap="goDayDetail">
        <view class="nav-icon">日</view>
        <text class="nav-text">日详情</text>
      </view>
      <view class="nav-item" @tap="goPeriodRecord">
        <view class="nav-icon">经</view>
        <text class="nav-text">登记经期</text>
      </view>
      <view class="nav-item" @tap="goCycleStats">
        <view class="nav-icon">统</view>
        <text class="nav-text">看统计</text>
      </view>
      <view class="nav-item" @tap="goCheckinHistory">
        <view class="nav-icon">历</view>
        <text class="nav-text">打卡历史</text>
      </view>
    </view>

    <view class="card slide-up checkin-card">
      <view class="card-header">
        <view class="card-icon">记</view>
        <view class="card-title">每日打卡</view>
      </view>
      
      <view class="mood-section">
        <text class="section-label">今天心情如何？</text>
        <view class="mood-picker">
          <view 
            v-for="(mood, index) in moodOptions" 
            :key="index"
            class="mood-btn"
            :class="{ 'mood-active': moodScore === index + 1 }"
            @tap="selectMood(index + 1)"
          >
            <text class="mood-score">{{ mood.code }}</text>
            <text class="mood-label">{{ mood.label }}</text>
          </view>
        </view>
      </view>

      <view class="notes-section">
        <text class="section-label">记录感受（选填）</text>
        <textarea
          :value="notes"
          @input="onNotesInput"
          class="textarea form-textarea-base"
          maxlength="120"
          placeholder="写下今天的状态..."
          :auto-height="true"
        />
      </view>

      <view class="symptoms-section">
        <text class="section-label">身体症状</text>
        <view class="symptom-tags">
          <view 
            v-for="sym in symptomOptions" 
            :key="sym"
            class="sym-tag"
            :class="{ 'sym-active': selectedSymptoms.includes(sym) }"
            @tap="toggleSymptom(sym)"
          >
            {{ sym }}
          </view>
        </view>
      </view>

      <button class="btn-primary" :class="{ 'btn-loading': saving }" @tap="saveDailyLog" :disabled="saving">
        {{ saving ? '保存中...' : '保存打卡' }}
      </button>
    </view>

    <view class="notice fade-in">仅用于健康管理参考，不构成医疗诊断或治疗建议。</view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { bootstrapSession, refreshSessionProfile, useSession } from "../../composables/useSession";
import { currentPhase, daysUntilNextPeriod } from "../../utils/cycle";
import { formatISODate } from "../../utils/date";
import { upsertDailyLog } from "../../services/repositories";
import { hasAcceptedPrivacyConsent, markPrivacyConsentAccepted } from "../../services/compliance";

const session = useSession();
const saving = ref(false);

const moodOptions = [
  { code: '1', label: '很差' },
  { code: '2', label: '不太好' },
  { code: '3', label: '一般' },
  { code: '4', label: '不错' },
  { code: '5', label: '很好' }
];

const symptomOptions = ['腹痛', '头痛', '腰酸', '乳房胀痛', '疲劳', '失眠', '食欲增加'];
const selectedSymptoms = ref<string[]>([]);
const moodScore = ref(3);
const notes = ref("");

const nickname = computed(() => session.profile?.nickname || "小姐姐");
const phase = computed(() => {
  const profile = session.profile;
  if (!profile?.lastPeriodDate) return "未设置";
  return currentPhase(new Date(), profile.lastPeriodDate, profile.cycleLength, profile.periodLength);
});
const daysUntil = computed(() => {
  const profile = session.profile;
  if (!profile?.lastPeriodDate) return 0;
  return daysUntilNextPeriod(new Date(), profile.lastPeriodDate, profile.cycleLength);
});
const cycleDay = computed(() => {
  const profile = session.profile;
  if (!profile?.lastPeriodDate) return 0;
  const today = new Date();
  const start = new Date(profile.lastPeriodDate);
  const diff = Math.floor((today.getTime() - start.getTime()) / (1000 * 60 * 60 * 24));
  return (diff % (profile.cycleLength || 28)) + 1;
});

function selectMood(score: number) {
  moodScore.value = score;
}

function onNotesInput(e: any) {
  notes.value = e.detail.value;
}

function toggleSymptom(sym: string) {
  const idx = selectedSymptoms.value.indexOf(sym);
  if (idx > -1) {
    selectedSymptoms.value.splice(idx, 1);
  } else {
    selectedSymptoms.value.push(sym);
  }
}

function goDayDetail() {
  uni.navigateTo({ url: `/pages/common/day-detail/index?date=${formatISODate(new Date())}` });
}

function goPeriodRecord() {
  uni.navigateTo({ url: `/pages/common/period-record/index?date=${formatISODate(new Date())}` });
}

function goCycleStats() {
  uni.navigateTo({ url: "/pages/common/cycle-stats/index" });
}

function goCheckinHistory() {
  uni.navigateTo({ url: "/pages/common/checkin-history/index" });
}

function goHealthMetrics() {
  uni.navigateTo({ url: "/pages/common/health-metrics/index" });
}

async function saveDailyLog() {
  if (!session.openid) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  saving.value = true;
  try {
    const now = new Date();
    await upsertDailyLog(session.openid, {
      openid: session.openid,
      date: formatISODate(now),
      moodScore: moodScore.value,
      symptoms: selectedSymptoms.value,
      notes: notes.value,
      createdAt: now.toISOString()
    });
    uni.showToast({ title: "打卡成功", icon: "success" });
  } catch (e) {
    uni.showToast({ title: '保存失败，请重试', icon: 'error' });
  } finally {
    saving.value = false;
  }
}

function showPrivacyConsentIfNeeded() {
  if (hasAcceptedPrivacyConsent()) return;
  uni.showModal({
    title: "隐私与协议提示",
    content: "请先阅读并同意《隐私政策》和《用户协议》后继续使用。",
    confirmText: "同意继续",
    cancelText: "查看协议",
    success(result) {
      if (result.confirm) {
        markPrivacyConsentAccepted();
      } else {
        uni.navigateTo({ url: "/pages/common/legal/index?type=privacy" });
      }
    }
  });
}

onMounted(async () => {
  await bootstrapSession();
  showPrivacyConsentIfNeeded();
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

.hero-card {
  border-radius: var(--radius-lg);
  background: var(--bg-card);
  padding: 34rpx 30rpx;
  min-height: 240rpx;
  box-shadow: var(--shadow-soft);
}

.hero-content {
  color: var(--text-body);
}

.greeting {
  font-size: 36rpx;
  font-weight: 600;
  color: var(--text-title);
  margin-bottom: 24rpx;
}

.phase-badge {
  display: inline-flex;
  align-items: center;
  background: var(--bg-soft);
  border-radius: 20rpx;
  padding: 8rpx 16rpx;
  font-size: 24rpx;
  color: var(--text-subtle);
}

.phase-dot {
  width: 12rpx;
  height: 12rpx;
  border-radius: 50%;
  background: var(--brand);
  margin-right: 10rpx;
}

.countdown-row {
  display: flex;
  align-items: center;
  margin-top: 32rpx;
  gap: 24rpx;
}

.countdown-item {
  flex: 1;
  text-align: center;
}

.countdown-num {
  font-size: 44rpx;
  font-weight: 600;
  color: var(--text-title);
  display: block;
}

.countdown-label {
  font-size: 24rpx;
  color: var(--text-subtle);
  margin-top: 4rpx;
  display: block;
}

.divider {
  width: 2rpx;
  height: 60rpx;
  background: var(--border-subtle);
}

.quick-nav {
  display: flex;
  background: var(--bg-card);
  border-radius: var(--radius-lg);
  padding: 24rpx 16rpx;
  box-shadow: var(--shadow-soft);
}

.nav-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10rpx;
}

.nav-icon {
  width: 58rpx;
  height: 58rpx;
  border-radius: 18rpx;
  background: var(--bg-soft);
  color: var(--brand);
  font-size: 26rpx;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
}

.nav-text {
  font-size: 24rpx;
  color: var(--text-subtle);
}

.card {
  background: var(--bg-card);
  border-radius: var(--radius-lg);
  padding: 32rpx;
  box-shadow: var(--shadow-soft);
}

.checkin-card {
  animation-delay: 0.1s;
}

.card-header {
  display: flex;
  align-items: center;
  gap: 12rpx;
  margin-bottom: 28rpx;
}

.card-icon {
  width: 54rpx;
  height: 54rpx;
  border-radius: 16rpx;
  background: var(--brand-soft);
  color: var(--brand);
  font-size: 26rpx;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
}

.card-title {
  font-size: 32rpx;
  font-weight: 600;
  color: var(--text-title);
}

.section-label {
  font-size: 26rpx;
  color: var(--text-subtle);
  margin-bottom: 16rpx;
  display: block;
}

.mood-section {
  margin-bottom: 28rpx;
}

.mood-picker {
  display: flex;
  justify-content: space-between;
  gap: 8rpx;
}

.mood-btn {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8rpx;
  padding: 16rpx 8rpx;
  border-radius: var(--radius-sm);
  background: var(--bg-soft);
}

.mood-btn.mood-active {
  background: var(--brand-soft);
}

.mood-score {
  width: 44rpx;
  height: 44rpx;
  border-radius: 50%;
  background: #ffffff;
  color: var(--text-body);
  font-size: 22rpx;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
}

.mood-label {
  font-size: 22rpx;
  color: var(--text-subtle);
}

.mood-btn.mood-active .mood-label {
  color: var(--brand);
  font-weight: 500;
}

.notes-section {
  margin-bottom: 28rpx;
}

.symptoms-section {
  margin-bottom: 28rpx;
}

.symptom-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 12rpx;
}

.sym-tag {
  padding: 10rpx 20rpx;
  border-radius: 24rpx;
  background: var(--bg-soft);
  font-size: 24rpx;
  color: var(--text-subtle);
}

.sym-tag.sym-active {
  background: var(--brand-soft);
  color: var(--brand);
}

.btn-primary {
  width: 100%;
  height: 88rpx;
  border-radius: 44rpx;
  background: var(--brand);
  color: #fff;
  font-size: 32rpx;
  font-weight: 500;
  display: flex;
  align-items: center;
  justify-content: center;
  border: none;
  box-shadow: var(--shadow-press);
}

.btn-primary.btn-loading {
  opacity: 0.7;
}

.btn-primary:active {
  transform: scale(0.98);
}

.notice {
  color: var(--text-muted);
  font-size: 22rpx;
  text-align: center;
  padding: 16rpx;
  line-height: 1.5;
}
</style>