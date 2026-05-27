<script lang="ts">
export default {
  onLaunch() {
    console.log("月事记小程序启动");
  }
};
</script>

<style>
page {
  background: #f4f5f7;
  color: #1f2937;
  font-size: 28rpx;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
  --bg-page: #f4f5f7;
  --bg-card: #ffffff;
  --bg-subtle: #f2f3f5;
  --bg-soft: #f7f8fa;
  --brand: #ff6b8b;
  --brand-soft: #ffe9ee;
  --text-title: #111827;
  --text-body: #374151;
  --text-subtle: #6b7280;
  --text-muted: #9ca3af;
  --border-subtle: #e5e7eb;
  --radius-lg: 28rpx;
  --radius-md: 20rpx;
  --radius-sm: 14rpx;
  --space-page: 24rpx;
  --space-block: 24rpx;
  --shadow-soft: 0 8rpx 24rpx rgba(17, 24, 39, 0.06);
  --shadow-press: 0 6rpx 18rpx rgba(17, 24, 39, 0.1);
  --form-bg: var(--bg-soft);
  --form-radius: var(--radius-sm);
  --form-font-size: 28rpx;
  --form-input-height: 88rpx;
  --form-input-padding-x: 20rpx;
  --form-textarea-min-height: 120rpx;
  --form-textarea-padding-y: 20rpx;
  --form-textarea-line-height: 1.5;
}

.fade-in {
  animation: fadeIn 0.4s ease-in-out;
}

.slide-up {
  animation: slideUp 0.5s ease-out;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes slideUp {
  from { opacity: 0; transform: translateY(20rpx); }
  to { opacity: 1; transform: translateY(0); }
}

@keyframes pulse {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.05); }
}

.pulse {
  animation: pulse 2s infinite;
}

.ios-card {
  background: var(--bg-card);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-soft);
}

.ios-title {
  color: var(--text-title);
  font-weight: 600;
}

.ios-body {
  color: var(--text-body);
}

.ios-subtle {
  color: var(--text-subtle);
}

.form-input-base {
  width: 100%;
  height: var(--form-input-height);
  line-height: var(--form-input-height);
  padding: 0 var(--form-input-padding-x);
  background: var(--form-bg);
  border-radius: var(--form-radius);
  font-size: var(--form-font-size);
  box-sizing: border-box;
  display: block;
}

.form-textarea-base {
  width: 100%;
  min-height: var(--form-textarea-min-height);
  padding: var(--form-textarea-padding-y) var(--form-input-padding-x);
  background: var(--form-bg);
  border-radius: var(--form-radius);
  font-size: var(--form-font-size);
  line-height: var(--form-textarea-line-height);
  box-sizing: border-box;
}
</style>