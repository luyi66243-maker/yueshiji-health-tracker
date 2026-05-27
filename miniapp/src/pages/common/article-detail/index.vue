<template>
  <view class="page">
    <view v-if="article" class="article-card slide-up">
      <view class="article-header">
        <view class="category-badge" :class="'badge-' + ({饮食:'diet',运动:'exercise',知识:'knowledge'}[article.category] || 'knowledge')">{{ article.category }}</view>
        <text class="article-title">{{ article.title }}</text>
      </view>

      <view class="article-body">
        <text class="article-content">{{ article.content }}</text>
      </view>

      <view class="article-footer">
        <view class="related-tips">
          <view class="tip-icon">💡</view>
          <text class="tip-text">{{ article.tip }}</text>
        </view>
      </view>
    </view>

    <view v-else class="empty-state">
      <view class="empty-icon">📖</view>
      <text class="empty-text">文章不存在</text>
    </view>

    <button class="btn-back" @tap="goBack">
      返回推荐列表
    </button>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { recommendArticles, type RecommendArticle } from "../../../data/recommendations";

const article = ref<RecommendArticle | null>(null);

function goBack() {
  uni.navigateBack();
}

onMounted(() => {
  const pages = getCurrentPages();
  const current = pages[pages.length - 1];
  const articleId = current?.options?.id as string;
  if (articleId) {
    article.value = recommendArticles.find(a => a.id === articleId) || null;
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

.article-card {
  background: #ffffff;
  border-radius: 28rpx;
  padding: 32rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.article-header {
  margin-bottom: 28rpx;
}

.category-badge {
  display: inline-block;
  padding: 8rpx 20rpx;
  border-radius: 12rpx;
  font-size: 24rpx;
  font-weight: 500;
  margin-bottom: 16rpx;
}

.badge-diet {
  background: linear-gradient(135deg, #FF9A9E 0%, #FFB3C1 100%);
  color: #fff;
}

.badge-exercise {
  background: linear-gradient(135deg, #A8E6CF 0%, #88D8B0 100%);
  color: #fff;
}

.badge-knowledge {
  background: linear-gradient(135deg, #C9B1FF 0%, #B8A4E8 100%);
  color: #fff;
}

.article-title {
  font-size: 36rpx;
  font-weight: 700;
  color: #333;
  display: block;
}

.article-body {
  margin-bottom: 28rpx;
}

.article-content {
  font-size: 28rpx;
  color: #444;
  line-height: 2;
  display: block;
}

.article-footer {
  padding-top: 24rpx;
  border-top: 2rpx solid #F0F0F0;
}

.related-tips {
  display: flex;
  align-items: flex-start;
  gap: 12rpx;
  background: #FFF8F0;
  padding: 20rpx;
  border-radius: 16rpx;
}

.tip-icon {
  font-size: 32rpx;
  flex-shrink: 0;
}

.tip-text {
  font-size: 26rpx;
  color: #666;
  line-height: 1.6;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 80rpx 0;
}

.empty-icon {
  font-size: 80rpx;
  margin-bottom: 16rpx;
}

.empty-text {
  font-size: 28rpx;
  color: #888;
}

.btn-back {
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