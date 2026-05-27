import type { ContentFavorite, CycleRecord, DailyLog, HealthMetric, UserProfile } from "../types/models";
import { collection } from "./cloud";
import { COLLECTIONS } from "../types/database";
import { ensureUserProfile } from "./auth";

export async function getUserProfile(openid: string): Promise<UserProfile | null> {
  const res = await collection(COLLECTIONS.users).where({ openid }).limit(1).get();
  return (res.data[0] as UserProfile) ?? null;
}

export async function updateUserProfile(openid: string, patch: Partial<UserProfile>): Promise<void> {
  const users = collection(COLLECTIONS.users);
  let item = await users.where({ openid }).limit(1).get();
  if (!item.data.length) {
    await ensureUserProfile(openid);
    item = await users.where({ openid }).limit(1).get();
  }
  if (!item.data.length || !item.data[0]?._id) {
    throw new Error("用户档案初始化失败");
  }
  await users.doc(item.data[0]._id).update({
    data: { ...patch, updatedAt: new Date().toISOString() }
  });
}

export async function listCycleRecords(openid: string): Promise<CycleRecord[]> {
  const res = await collection(COLLECTIONS.cycleRecords)
    .where({ openid })
    .orderBy("startDate", "desc")
    .get();
  return res.data as CycleRecord[];
}

export async function addCycleRecord(record: CycleRecord): Promise<void> {
  await collection(COLLECTIONS.cycleRecords).add({ data: record });
}

export async function listDailyLogs(openid: string): Promise<DailyLog[]> {
  const res = await collection(COLLECTIONS.dailyLogs).where({ openid }).orderBy("date", "desc").get();
  return res.data as DailyLog[];
}

export async function upsertDailyLog(openid: string, payload: DailyLog): Promise<void> {
  const col = collection(COLLECTIONS.dailyLogs);
  const existing = await col.where({ openid, date: payload.date }).limit(1).get();
  if (!existing.data.length) {
    await col.add({ data: payload });
    return;
  }
  await col.doc(existing.data[0]._id).update({ data: payload });
}

export async function listHealthMetrics(openid: string): Promise<HealthMetric[]> {
  const res = await collection(COLLECTIONS.healthMetrics)
    .where({ openid })
    .orderBy("recordDate", "desc")
    .get();
  return res.data as HealthMetric[];
}

export async function addHealthMetric(metric: HealthMetric): Promise<void> {
  await collection(COLLECTIONS.healthMetrics).add({ data: metric });
}

export async function listFavorites(openid: string): Promise<ContentFavorite[]> {
  const res = await collection(COLLECTIONS.contentFavorites).where({ openid }).get();
  return res.data as ContentFavorite[];
}

export async function toggleFavorite(openid: string, articleId: string): Promise<boolean> {
  const col = collection(COLLECTIONS.contentFavorites);
  const existing = await col.where({ openid, articleId }).limit(1).get();
  if (existing.data.length > 0) {
    await col.doc(existing.data[0]._id).remove();
    return false;
  }
  await col.add({
    data: {
      openid,
      articleId,
      createdAt: new Date().toISOString()
    }
  });
  return true;
}
