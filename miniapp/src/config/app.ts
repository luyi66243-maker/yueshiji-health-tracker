export const APP_CONFIG = {
  appId: "wx6e2730c126179f03",
  // 提审前请在此处替换为真实模板 ID
  dailyReminderTemplateId: "ipmxk6hm_XPf1Jfwrs5n0N1GsBHmW6ub8nZLx1JZqj4"
};

export function hasValidDailyTemplateId(): boolean {
  return APP_CONFIG.dailyReminderTemplateId.trim().length > 0;
}
