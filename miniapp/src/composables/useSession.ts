import { reactive } from "vue";
import type { UserProfile } from "../types/models";
import { ensureUserProfile, getOpenId } from "../services/auth";

interface SessionState {
  openid: string;
  profile: UserProfile | null;
  loading: boolean;
}

const state = reactive<SessionState>({
  openid: "",
  profile: null,
  loading: false
});

function createFallbackProfile(openid: string): UserProfile {
  const now = new Date().toISOString();
  return {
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
}

export async function bootstrapSession(force = false) {
  if (state.loading || (!force && state.openid)) return state;
  state.loading = true;
  try {
    const openid = await getOpenId();
    state.openid = openid;
    try {
      const profile = await ensureUserProfile(openid);
      state.profile = profile;
    } catch (error) {
      console.warn("加载用户档案失败，使用本地兜底档案", error);
      state.profile = createFallbackProfile(openid);
    }
  } catch (error) {
    console.error("初始化会话失败", error);
    state.openid = "";
    state.profile = null;
  } finally {
    state.loading = false;
  }
  return state;
}

export async function refreshSessionProfile() {
  if (!state.openid) {
    await bootstrapSession(true);
    return state;
  }
  try {
    const profile = await ensureUserProfile(state.openid);
    state.profile = profile;
  } catch (error) {
    console.warn("刷新用户档案失败，保留当前会话档案", error);
    if (!state.profile) {
      state.profile = createFallbackProfile(state.openid);
    }
  }
  return state;
}

export function useSession() {
  return state;
}
