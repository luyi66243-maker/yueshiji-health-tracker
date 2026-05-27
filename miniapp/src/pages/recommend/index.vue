<template>
  <view class="page">
    <view class="hero-banner slide-up">
      <view class="hero-icon">📖</view>
      <text class="hero-title">周期关怀</text>
      <text class="hero-subtitle">根据你当前的生理阶段，推荐以下内容</text>
    </view>

    <view v-for="(item, index) in list" :key="item.id" class="article-card slide-up" :style="{ animationDelay: index * 0.1 + 's' }">
      <view class="article-header">
        <view class="category-badge" :class="'badge-' + ({饮食:'diet',运动:'exercise',知识:'knowledge'}[item.category] || 'knowledge')">{{ item.category }}</view>
        <button class="fav-btn" :class="{ 'fav-active': favoriteSet.has(item.id) }" @tap="onToggleFavorite(item.id)">
          <text class="fav-icon">{{ favoriteSet.has(item.id) ? '❤️' : '🤍' }}</text>
          <text class="fav-text">{{ favoriteSet.has(item.id) ? '已收藏' : '收藏' }}</text>
        </button>
      </view>
      
      <text class="article-title">{{ item.title }}</text>
      <text class="article-summary">{{ item.summary }}</text>
      
      <view class="article-footer" @tap="onReadMore(item)">
        <text class="read-more">阅读详情</text>
        <text class="arrow">→</text>
      </view>
    </view>

    <view v-if="list.length === 0" class="empty-state">
      <view class="empty-icon">📚</view>
      <text class="empty-text">暂无推荐内容</text>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { recommendArticles, type RecommendArticle } from "../../data/recommendations";
import { bootstrapSession, useSession } from "../../composables/useSession";
import { listFavorites, toggleFavorite } from "../../services/repositories";

const list = ref<RecommendArticle[]>(recommendArticles);
const session = useSession();
const favoriteSet = ref(new Set<string>());

async function loadFavorites() {
  if (!session.openid) return;
  const favorites = await listFavorites(session.openid);
  favoriteSet.value = new Set(favorites.map((item) => item.articleId));
}

async function onToggleFavorite(articleId: string) {
  if (!session.openid) {
    uni.showToast({ title: "请稍后重试", icon: "none" });
    return;
  }
  try {
    const collected = await toggleFavorite(session.openid, articleId);
    if (collected) {
      favoriteSet.value.add(articleId);
    } else {
      favoriteSet.value.delete(articleId);
    }
    favoriteSet.value = new Set(favoriteSet.value);
    uni.showToast({ title: collected ? "收藏成功 ❤️" : "已取消收藏", icon: "none" });
  } catch (e) {
    uni.showToast({ title: '操作失败，请重试', icon: 'error' });
  }
}

function onReadMore(item: RecommendArticle) {
  uni.navigateTo({ url: `/pages/common/article-detail/index?id=${item.id}` });
}

onMounted(async () => {
  await bootstrapSession();
  await loadFavorites();
});

onShow(async () => {
  await loadFavorites();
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

.hero-banner {
  background: linear-gradient(135deg, #FFF0F3 0%, #FFE5EB 100%);
  border-radius: 28rpx;
  padding: 40rpx 32rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
}

.hero-icon {
  font-size: 72rpx;
  margin-bottom: 16rpx;
}

.hero-title {
  font-size: 36rpx;
  font-weight: 700;
  color: #333;
  margin-bottom: 8rpx;
}

.hero-subtitle {
  font-size: 26rpx;
  color: #888;
  line-height: 1.5;
}

.article-card {
  background: #ffffff;
  border-radius: 28rpx;
  padding: 32rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
  transition: all 0.2s;
}

.article-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16rpx;
}

.category-badge {
  padding: 6rpx 16rpx;
  border-radius: 12rpx;
  font-size: 24rpx;
  font-weight: 500;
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

.fav-btn {
  display: flex;
  align-items: center;
  gap: 8rpx;
  background: #F8F9FE;
  padding: 10rpx 20rpx;
  border-radius: 24rpx;
  border: none;
}

.fav-btn.fav-active {
  background: #FFF0F3;
}

.fav-icon {
  font-size: 28rpx;
}

.fav-text {
  font-size: 24rpx;
  color: #888;
}

.fav-btn.fav-active .fav-text {
  color: #FF6B8B;
}

.article-title {
  font-size: 32rpx;
  font-weight: 600;
  color: #333;
  display: block;
  margin-bottom: 12rpx;
}

.article-summary {
  font-size: 26rpx;
  color: #666;
  line-height: 1.6;
  display: block;
  margin-bottom: 20rpx;
}

.article-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-top: 16rpx;
  border-top: 2rpx solid #F5F5F5;
}

.read-more {
  font-size: 26rpx;
  color: #FF6B8B;
}

.arrow {
  font-size: 28rpx;
  color: #FF6B8B;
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
</style>