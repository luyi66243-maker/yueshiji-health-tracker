import { collection } from "./cloud";
import { initCloud } from "./cloud";
import { COLLECTIONS } from "../types/database";
import type { UserProfile } from "../types/models";

const CLOUD_SCHEMA_READY_KEY = "_cloud_schema_ready_v1";

function getStorageValue(key: string): string {
  if (typeof uni !== "undefined" && typeof uni.getStorageSync === "function") {
    const value = uni.getStorageSync(key);
    return typeof value === "string" ? value : "";
  }
  if (typeof wx !== "undefined" && typeof wx.getStorageSync === "function") {
    const value = wx.getStorageSync(key);
    return typeof value === "string" ? value : "";
  }
  if (typeof localStorage !== "undefined") {
    return localStorage.getItem(key) || "";
  }
  return "";
}

function setStorageValue(key: string, value: string): void {
  if (typeof uni !== "undefined" && typeof uni.setStorageSync === "function") {
    uni.setStorageSync(key, value);
    return;
  }
  if (typeof wx !== "undefined" && typeof wx.setStorageSync === "function") {
    wx.setStorageSync(key, value);
    return;
  }
  if (typeof localStorage !== "undefined") {
    localStorage.setItem(key, value);
  }
}

async function ensureCloudCollectionsReady(): Promise<void> {
  if (getStorageValue(CLOUD_SCHEMA_READY_KEY) === "1") return;
  if (typeof wx === "undefined" || !wx.cloud) return;
  try {
    await wx.cloud.callFunction({
      name: "common",
      data: { action: "initCollections" }
    });
    setStorageValue(CLOUD_SCHEMA_READY_KEY, "1");
  } catch (error) {
    console.warn("初始化云数据库集合失败，将在后续请求中重试", error);
  }
}

export interface WeChatUserProfile {
  nickname: string;
  avatarUrl: string;
}

function isGenericWeChatNickname(nickname: string): boolean {
  const text = (nickname || "").trim();
  return text === "" || text === "微信用户";
}

export async function getWeChatUserProfile(): Promise<WeChatUserProfile | null> {
  if (typeof wx === "undefined" || typeof wx.getUserProfile !== "function") {
    return null;
  }
  let result = await new Promise<any>((resolve, reject) => {
    wx.getUserProfile({
      desc: "用于展示你的微信头像和昵称",
      success: resolve,
      fail: reject
    });
  });
  let userInfo = result?.userInfo || {};
  if (isGenericWeChatNickname(userInfo.nickName) && typeof wx.getUserInfo === "function") {
    try {
      result = await new Promise<any>((resolve, reject) => {
        wx.getUserInfo({
          success: resolve,
          fail: reject
        });
      });
      userInfo = result?.userInfo || userInfo;
    } catch (error) {
      console.warn("wx.getUserInfo 获取补充昵称失败", error);
    }
  }
  return {
    nickname: isGenericWeChatNickname(userInfo.nickName) ? "" : userInfo.nickName,
    avatarUrl: userInfo.avatarUrl || ""
  };
}

function generateDeviceId(): string {
  let id = getStorageValue("_device_id");
  if (!id) {
    id = "h5_" + Date.now().toString(36) + Math.random().toString(36).substr(2, 9);
    setStorageValue("_device_id", id);
  }
  return id;
}

export async function getOpenId(): Promise<string> {
  initCloud();
  if (typeof wx !== "undefined" && wx.cloud) {
    try {
      await ensureCloudCollectionsReady();
      const result = await wx.cloud.callFunction({
        name: "common",
        data: { action: "getOpenId" }
      });
      const openid = (result?.result as { openid?: string })?.openid;
      if (openid) return openid;
    } catch (e) {
      console.warn("微信云函数调用失败，使用备用方案", e);
    }
  }
  return generateDeviceId();
}

export async function ensureUserProfile(openid: string): Promise<UserProfile> {
  const users = collection(COLLECTIONS.users);
  const query = await users.where({ openid }).limit(1).get();
  if (query.data.length > 0) return query.data[0] as UserProfile;

  const now = new Date().toISOString();
  const initial: UserProfile = {
    openid,
    nickname: "",
    avatarUrl: "",
    healthGoal: "无特殊目标",
    cycleLength: 28,
    periodLength: 5,
    flowLevel: "正常",
    hasAnemia: false,
    hasDysmenorrhea: false,
    hasCompletedOnboarding: false,
    workSchedule: "双休",
    restDays: [6, 7],
    workType: "久坐办公",
    regionType: "",
    dailyCheckInTime: "18:00",
    morningPushTime: "08:00",
    eveningPushTime: "21:00",
    enableLifestylePush: true,
    createdAt: now,
    updatedAt: now
  };

  await users.add({ data: initial });
  return initial;
}