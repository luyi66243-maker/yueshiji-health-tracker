import { collection } from "./cloud";
import { COLLECTIONS } from "../types/database";

async function removeByOpenId(collectionName: string, openid: string): Promise<void> {
  const result = await collection(collectionName).where({ openid }).get();
  const docs = result.data || [];
  for (const doc of docs) {
    await collection(collectionName).doc(doc._id).remove();
  }
}

export async function exportUserData(openid: string): Promise<Record<string, unknown>> {
  const [profile, cycleRecords, dailyLogs, healthMetrics, contentFavorites] = await Promise.all([
    collection(COLLECTIONS.users).where({ openid }).limit(1).get(),
    collection(COLLECTIONS.cycleRecords).where({ openid }).get(),
    collection(COLLECTIONS.dailyLogs).where({ openid }).get(),
    collection(COLLECTIONS.healthMetrics).where({ openid }).get(),
    collection(COLLECTIONS.contentFavorites).where({ openid }).get()
  ]);

  return {
    exportedAt: new Date().toISOString(),
    profile: profile.data[0] ?? null,
    cycleRecords: cycleRecords.data,
    dailyLogs: dailyLogs.data,
    healthMetrics: healthMetrics.data,
    contentFavorites: contentFavorites.data
  };
}

export async function clearUserData(openid: string): Promise<void> {
  await Promise.all([
    removeByOpenId(COLLECTIONS.cycleRecords, openid),
    removeByOpenId(COLLECTIONS.dailyLogs, openid),
    removeByOpenId(COLLECTIONS.healthMetrics, openid),
    removeByOpenId(COLLECTIONS.contentFavorites, openid)
  ]);
}

export async function deleteAccount(openid: string): Promise<void> {
  await clearUserData(openid);
  const users = await collection(COLLECTIONS.users).where({ openid }).limit(1).get();
  if (users.data.length > 0) {
    await collection(COLLECTIONS.users).doc(users.data[0]._id).remove();
  }
}
