<template>
  <view class="page">
    <view class="header-card slide-up">
      <view class="header-icon">{{ type === 'privacy' ? '🔒' : '📄' }}</view>
      <text class="header-title">{{ pageTitle }}</text>
    </view>

    <view class="content-card slide-up">
      <scroll-view scroll-y class="scroll-content">
        <view v-if="type === 'privacy'" class="legal-content">
          <text class="section-title">1. 信息收集与使用</text>
          <text class="content-text">
            我们仅收集您主动提供的健康数据，包括经期记录、身体状况、心情等信息。所有数据仅用于为您提供更好的健康管理服务。
          </text>

          <text class="section-title">2. 数据存储与安全</text>
          <text class="content-text">
            您的所有数据均存储在安全的云端服务器中，采用加密传输和存储技术。我们不会将您的数据分享给任何第三方。
          </text>

          <text class="section-title">3. 数据导出与删除</text>
          <text class="content-text">
            您可以随时导出自己的全部数据，也可以选择注销账号并删除所有数据。我们尊重您对个人数据的完全控制权。
          </text>

          <text class="section-title">4. Cookie与本地存储</text>
          <text class="content-text">
            我们使用本地存储来保存您的登录状态和基础设置，这些数据存储在您设备本地，不会上传到服务器。
          </text>

          <text class="section-title">5. 未成年人保护</text>
          <text class="content-text">
            我们非常重视未成年人的个人信息保护。建议未成年人在监护人指导下使用本产品。
          </text>

          <text class="section-title">6. 协议更新</text>
          <text class="content-text">
            我们可能会适时更新本协议。更新后的协议将在应用中公示，继续使用即视为同意更新后的内容。
          </text>
        </view>

        <view v-else class="legal-content">
          <text class="section-title">1. 服务说明</text>
          <text class="content-text">
            月事记是一款专注于女性健康管理的工具类应用，提供经期记录、周期预测、健康指标追踪等功能。
          </text>

          <text class="section-title">2. 免责声明</text>
          <text class="content-text">
            本产品仅用于健康管理参考，不构成医疗诊断或治疗建议。如有健康问题，请咨询专业医疗机构。
          </text>

          <text class="section-title">3. 用户行为规范</text>
          <text class="content-text">
            用户应如实记录个人健康数据，不得利用本产品从事任何违法违规活动。
          </text>

          <text class="section-title">4. 知识产权</text>
          <text class="content-text">
            本产品的所有内容，包括但不限于界面设计、算法、文字内容等，均受知识产权法保护。
          </text>

          <text class="section-title">5. 服务变更与终止</text>
          <text class="content-text">
            我们保留随时修改或终止本服务的权利。服务终止时，我们将提前通知用户并提供数据导出方案。
          </text>

          <text class="section-title">6. 法律适用</text>
          <text class="content-text">
            本协议受中华人民共和国法律管辖。如发生争议，双方应友好协商解决。
          </text>
        </view>
      </scroll-view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted } from "vue";
import { hasAcceptedPrivacyConsent, markPrivacyConsentAccepted } from "../../../services/compliance";

const type = ref('');
const pageTitle = computed(() => type.value === 'privacy' ? '隐私政策' : '用户协议');

onMounted(() => {
  const pages = getCurrentPages();
  const current = pages[pages.length - 1];
  type.value = (current?.options?.type as string) || 'privacy';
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
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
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
}

.content-card {
  background: #ffffff;
  border-radius: 28rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
  padding: 32rpx;
  flex: 1;
}

.scroll-content {
  height: 100%;
  max-height: 80vh;
}

.legal-content {
  display: flex;
  flex-direction: column;
  gap: 24rpx;
}

.section-title {
  font-size: 28rpx;
  font-weight: 600;
  color: #333;
}

.content-text {
  font-size: 26rpx;
  color: #666;
  line-height: 1.8;
  margin-bottom: 12rpx;
}
</style>

<script lang="ts">
import { ref } from "vue";
export default {};
</script>