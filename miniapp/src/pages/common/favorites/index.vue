<template>
  <view class="page">
    <view class="header-card slide-up">
      <view class="header-icon">❤️</view>
      <text class="header-title">我的收藏</text>
      <text class="header-subtitle">你收藏的文章和知识</text>
    </view>

    <view v-if="favorites.length === 0" class="empty-card fade-in">
      <view class="empty-icon">📚</view>
      <text class="empty-text">暂无收藏</text>
      <text class="empty-hint">在推荐页面点击红心收藏感兴趣的内容</text>
      <button class="btn-back" @tap="goRecommend">
        去看推荐
      </button>
    </view>

    <view v-else class="favorites-list">
      <view v-for="item in favorites" :key="item.articleId" class="fav-card slide-up">
        <view class="fav-header">
          <view class="category-badge" :class="'badge-' + ({饮食:'diet',运动:'exercise',知识:'knowledge'}[item.article?.category || '知识'] || 'knowledge')">{{ item.article?.category || '知识' }}</view>
          <button class="remove-btn" @tap="removeFavorite(item.articleId)">
            <text class="remove-icon">🗑️</text>
          </button>
        </view>
        <text class="fav-title">{{ item.article?.title || '未知文章' }}</text>
        <text class="fav-summary">{{ item.article?.summary || '' }}</text>
        <view class="fav-footer" @tap="goDetail(item.articleId)">
          <text class="read-more">阅读详情</text>
          <text class="arrow">→</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { onShow } from "@dcloudio/uni-app";
import { bootstrapSession, useSession } from "../../../composables/useSession";
import { listFavorites, toggleFavorite } from "../../../services/repositories";
import { recommendArticles } from "../../../data/recommendations";

const session = useSession();

interface FavoriteItem {
  articleId: string;
  article?: any;
}

const favorites = ref<FavoriteItem[]>([]);

function goRecommend() {
  uni.switchTab({ url: "/pages/recommend/index" });
}

function goDetail(articleId: string) {
  uni.navigateTo({ url: `/pages/common/article-detail/index?id=${articleId}` });
}

async function removeFavorite(articleId: string) {
  if (!session.openid) return;
  try {
    await toggleFavorite(session.openid, articleId);
    favorites.value = favorites.value.filter(f => f.articleId !== articleId);
    uni.showToast({ title: '已取消收藏', icon: 'none' });
  } catch (e) {
    uni.showToast({ title: '操作失败', icon: 'error' });
  }
}

async function loadFavorites() {
  if (!session.openid) return;
  const rawFavorites = await listFavorites(session.openid);
  favorites.value = rawFavorites.map(item => ({
    articleId: item.articleId,
    article: recommendArticles.find(a => a.id === item.articleId) || null
  }));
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
  color: rgba(255,255,255,0.85);
  line-height: 1.5;
}

.empty-card {
  background: #ffffff;
  border-radius: 28rpx;
  padding: 80rpx 32rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.empty-icon {
  font-size: 80rpx;
  margin-bottom: 16rpx;
}

.empty-text {
  font-size: 28rpx;
  color: #666;
  margin-bottom: 8rpx;
}

.empty-hint {
  font-size: 24rpx;
  color: #999;
  text-align: center;
  line-height: 1.5;
  margin-bottom: 32rpx;
}

.btn-back {
  padding: 16rpx 48rpx;
  background: linear-gradient(135deg, #FF6B8B 0%, #FF8FA3 100%);
  color: #fff;
  font-size: 26rpx;
  border-radius: 40rpx;
  border: none;
  box-shadow: 0 8rpx 24rpx rgba(255, 107, 139, 0.3);
}

.favorites-list {
  display: flex;
  flex-direction: column;
  gap: 20rpx;
}

.fav-card {
  background: #ffffff;
  border-radius: 24rpx;
  padding: 28rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 139, 0.08);
}

.fav-header {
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

.remove-btn {
  background: transparent;
  padding: 8rpx;
  border: none;
}

.remove-icon {
  font-size: 28rpx;
}

.fav-title {
  font-size: 30rpx;
  font-weight: 600;
  color: #333;
  display: block;
  margin-bottom: 10rpx;
}

.fav-summary {
  font-size: 26rpx;
  color: #666;
  line-height: 1.5;
  display: block;
  margin-bottom: 16rpx;
}

.fav-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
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
</style>