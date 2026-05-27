<template>
  <view class="page">
    <view class="header-card slide-up">
      <view class="header-icon">💉</view>
      <text class="header-title">健康指标</text>
      <text class="header-subtitle">记录你的健康数据，追踪生理变化</text>
    </view>

    <view class="form-card slide-up">
      <view class="form-group">
        <text class="form-label">指标类型</text>
        <view class="type-grid">
          <view 
            v-for="type in metricTypes" 
            :key="type"
            class="type-btn"
            :class="{ 'type-active': metricType === type }"
            @tap="selectType(type)"
          >
            <text class="type-icon">{{ typeIcons[type] || '📋' }}</text>
            <text class="type-label">{{ type }}</text>
          </view>
        </view>
      </view>

      <view class="form-group">
        <text class="form-label">数值</text>
        <input :value="value" @input="onValueInput" class="input-field form-input-base" type="digit" placeholder="请输入检测数值" />
      </view>

      <view class="form-group">
        <text class="form-label">单位（选填）</text>
        <input :value="unit" @input="onUnitInput" class="input-field form-input-base" placeholder="如：g/L、mmol/L" />
      </view>

      <button class="btn-primary" :class="{ 'btn-loading': submitting }" @tap="addMetric" :disabled="submitting">
        {{ submitting ? '保存中...' : '新增记录' }}
      </button>
    </view>

    <view class="records-card slide-up">
      <view class="card-header">
        <text class="card-title">最近记录</text>
        <text class="record-count">共 {{ list.length }} 条</text>
      </view>
      
      <view v-if="list.length === 0" class="empty-state">
        <view class="empty-icon">📊</view>
        <text class="empty-text">暂无数据</text>
        <text class="empty-hint">添加第一条健康指标记录吧</text>
      </view>

      <view v-for="item in list.slice(0, 10)" :key="item._id || item.createdAt" class="record-item">
        <view class="record-type-icon">{{ typeIcons[item.metricType] || '📋' }}</view>
        <view class="record-info">
          <view class="record-top">
            <text class="record-type">{{ item.metricType }}</text>
            <text class="record-value">{{ item.value }} {{ item.unit }}</text>
          </view>
          <text class="record-date">{{ item.recordDate }}</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { bootstrapSession, useSession } from "../../../composables/useSession";
import { addHealthMetric, listHealthMetrics } from "../../../services/repositories";
import type { HealthMetric } from "../../../types/models";
import { formatISODate } from "../../../utils/date";

const session = useSession();
const submitting = ref(false);
const metricTypes = ["血红蛋白", "铁", "钙", "锌", "雌二醇", "孕酮", "黄体生成素"];
const typeIcons: Record<string, string> = {
  "血红蛋白": "🩸",
  "铁": "⚙️",
  "钙": "🦴",
  "锌": "⚡",
  "雌二醇": "🔬",
  "孕酮": "🧪",
  "黄体生成素": "📈"
};

const metricType = ref(metricTypes[0]);
const value = ref("");
const unit = ref("");
const list = ref<HealthMetric[]>([]);

function selectType(type: string) {
  metricType.value = type;
}

function onValueInput(e: any) {
  value.value = e.detail.value;
}

function onUnitInput(e: any) {
  unit.value = e.detail.value;
}

async function refresh() {
  if (!session.openid) return;
  list.value = await listHealthMetrics(session.openid);
}

async function addMetric() {
  if (!session.openid) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  const numValue = Number(value.value);
  if (!value.value || isNaN(numValue)) {
    uni.showToast({ title: '请输入有效数值', icon: 'none' });
    return;
  }
  submitting.value = true;
  try {
    await addHealthMetric({
      openid: session.openid,
      metricType: metricType.value,
      value: numValue,
      unit: unit.value || "未填写",
      recordDate: formatISODate(new Date()),
      category: "自定义",
      createdAt: new Date().toISOString()
    });
    value.value = "";
    unit.value = "";
    await refresh();
    uni.showToast({ title: "已添加 ✅", icon: "success" });
  } catch (e: any) {
    uni.showToast({ title: e.message || '添加失败', icon: 'error' });
  } finally {
    submitting.value = false;
  }
}

onMounted(async () => {
  await bootstrapSession();
  await refresh();
});

onShow(async () => {
  await refresh();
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
  background: linear-gradient(135deg, #88D8B0 0%, #A8E6CF 100%);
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

.form-card, .records-card {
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

.type-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 12rpx;
}

.type-btn {
  padding: 16rpx 20rpx;
  background: #F8F9FE;
  border-radius: 16rpx;
  display: flex;
  align-items: center;
  gap: 8rpx;
  transition: all 0.2s;
}

.type-btn.type-active {
  background: linear-gradient(135deg, #E8F5E9 0%, #C8E6C9 100%);
  box-shadow: 0 4rpx 12rpx rgba(136, 216, 176, 0.25);
}

.type-icon {
  font-size: 28rpx;
}

.type-label {
  font-size: 24rpx;
  color: #666;
}

.type-btn.type-active .type-label {
  color: #2E7D32;
  font-weight: 500;
}

.btn-primary {
  width: 100%;
  height: 88rpx;
  border-radius: 44rpx;
  background: linear-gradient(135deg, #88D8B0 0%, #A8E6CF 100%);
  color: #fff;
  font-size: 32rpx;
  font-weight: 500;
  display: flex;
  align-items: center;
  justify-content: center;
  border: none;
  box-shadow: 0 8rpx 24rpx rgba(136, 216, 176, 0.3);
  margin-top: 8rpx;
}

.btn-primary.btn-loading {
  opacity: 0.7;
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

.record-type-icon {
  font-size: 40rpx;
}

.record-info {
  flex: 1;
}

.record-top {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 6rpx;
}

.record-type {
  font-size: 26rpx;
  color: #333;
  font-weight: 500;
}

.record-value {
  font-size: 26rpx;
  color: #88D8B0;
  font-weight: 600;
}

.record-date {
  font-size: 22rpx;
  color: #999;
}
</style>