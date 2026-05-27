<template>
  <view class="splash-page" @tap="finishSplash">
    <view class="bg-bubble bubble-1"></view>
    <view class="bg-bubble bubble-2"></view>
    <view class="bg-bubble bubble-3"></view>

    <view class="pad-wrap" :class="{ tearing: phase >= 1 }">
      <view class="pad-body">
        <view class="pad-wing left"></view>
        <view class="pad-core"></view>
        <view class="pad-wing right"></view>
      </view>
      <view class="tear-line"></view>
      <view class="tear-mask left"></view>
      <view class="tear-mask right"></view>
    </view>

    <view class="words" :class="{ visible: phase >= 2 }">
      <view class="word-chip">温暖</view>
      <view class="word-chip">贴心</view>
      <view class="word-chip">量身定制</view>
    </view>

    <text class="brand" :class="{ visible: phase >= 2 }">月事记陪你安心每一天</text>
    <text class="hint">轻触可跳过</text>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";

const phase = ref(0);
const done = ref(false);

function finishSplash() {
  if (done.value) return;
  done.value = true;
  uni.switchTab({ url: "/pages/home/index" });
}

onMounted(() => {
  setTimeout(() => {
    phase.value = 1;
  }, 1400);
  setTimeout(() => {
    phase.value = 2;
  }, 2000);
  setTimeout(() => {
    finishSplash();
  }, 3600);
});
</script>

<style scoped>
.splash-page {
  position: relative;
  width: 100vw;
  height: 100vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  background: linear-gradient(180deg, #fff8fb 0%, #ffeef4 55%, #ffe6ef 100%);
}

.bg-bubble {
  position: absolute;
  border-radius: 999rpx;
  background: rgba(255, 160, 190, 0.18);
  filter: blur(2rpx);
}

.bubble-1 {
  width: 360rpx;
  height: 360rpx;
  top: -80rpx;
  right: -120rpx;
}

.bubble-2 {
  width: 260rpx;
  height: 260rpx;
  left: -90rpx;
  bottom: 180rpx;
}

.bubble-3 {
  width: 180rpx;
  height: 180rpx;
  right: 70rpx;
  bottom: 80rpx;
}

.pad-wrap {
  position: relative;
  width: 420rpx;
  height: 280rpx;
  display: flex;
  align-items: center;
  justify-content: center;
  transform: translateY(-120vh) rotate(-4deg) scale(0.95);
  opacity: 0;
  animation: dropIn 1s cubic-bezier(0.2, 0.8, 0.3, 1.15) forwards;
  z-index: 2;
}

.pad-body {
  width: 360rpx;
  height: 160rpx;
  border-radius: 999rpx;
  background: #fff;
  box-shadow: 0 16rpx 40rpx rgba(235, 112, 155, 0.28);
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
}

.pad-core {
  width: 180rpx;
  height: 108rpx;
  border-radius: 999rpx;
  background: linear-gradient(180deg, #fff8fb 0%, #ffeaf2 100%);
  border: 2rpx dashed rgba(255, 136, 176, 0.45);
}

.pad-wing {
  position: absolute;
  width: 92rpx;
  height: 122rpx;
  top: 19rpx;
  background: #fff;
  box-shadow: inset 0 0 0 2rpx rgba(255, 170, 197, 0.4);
}

.pad-wing.left {
  left: -44rpx;
  border-radius: 44rpx 0 0 44rpx;
}

.pad-wing.right {
  right: -44rpx;
  border-radius: 0 44rpx 44rpx 0;
}

.tear-line {
  position: absolute;
  width: 6rpx;
  height: 168rpx;
  border-radius: 999rpx;
  background: rgba(255, 128, 171, 0.45);
  opacity: 0;
  transform: scaleY(0.2);
  transition: all 0.28s ease;
}

.tear-mask {
  position: absolute;
  width: 178rpx;
  height: 132rpx;
  background: rgba(255, 255, 255, 0.82);
  border-radius: 999rpx;
  top: 74rpx;
  opacity: 0;
  transition: all 0.36s ease;
}

.tear-mask.left {
  left: 58rpx;
}

.tear-mask.right {
  right: 58rpx;
}

.pad-wrap.tearing .tear-line {
  opacity: 1;
  transform: scaleY(1);
}

.pad-wrap.tearing .tear-mask.left {
  opacity: 1;
  transform: translateX(-32rpx) rotate(-6deg);
}

.pad-wrap.tearing .tear-mask.right {
  opacity: 1;
  transform: translateX(32rpx) rotate(6deg);
}

.words {
  margin-top: 36rpx;
  display: flex;
  gap: 14rpx;
  opacity: 0;
  transform: translateY(24rpx);
  transition: all 0.45s ease;
  z-index: 3;
}

.words.visible {
  opacity: 1;
  transform: translateY(0);
}

.word-chip {
  padding: 12rpx 22rpx;
  border-radius: 999rpx;
  background: rgba(255, 255, 255, 0.95);
  color: #ff6f9f;
  font-size: 26rpx;
  font-weight: 600;
  box-shadow: 0 8rpx 18rpx rgba(243, 120, 164, 0.22);
}

.brand {
  margin-top: 24rpx;
  font-size: 30rpx;
  font-weight: 700;
  color: #ff5b92;
  letter-spacing: 1rpx;
  opacity: 0;
  transform: translateY(18rpx);
  transition: all 0.4s ease;
  z-index: 3;
}

.brand.visible {
  opacity: 1;
  transform: translateY(0);
}

.hint {
  position: absolute;
  bottom: 68rpx;
  font-size: 22rpx;
  color: rgba(255, 110, 154, 0.75);
  z-index: 2;
}

@keyframes dropIn {
  0% {
    transform: translateY(-120vh) rotate(-4deg) scale(0.95);
    opacity: 0;
  }
  65% {
    transform: translateY(20rpx) rotate(2deg) scale(1);
    opacity: 1;
  }
  85% {
    transform: translateY(-8rpx) rotate(-1deg);
  }
  100% {
    transform: translateY(0) rotate(0deg) scale(1);
    opacity: 1;
  }
}
</style>
