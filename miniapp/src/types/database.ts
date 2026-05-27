export const COLLECTIONS = {
  users: "users",
  cycleRecords: "cycle_records",
  dailyLogs: "daily_logs",
  healthMetrics: "health_metrics",
  contentFavorites: "content_favorites"
} as const;

export type CollectionName = (typeof COLLECTIONS)[keyof typeof COLLECTIONS];
