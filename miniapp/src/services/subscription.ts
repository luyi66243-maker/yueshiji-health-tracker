export async function subscribeDailyReminder(templateId: string): Promise<boolean> {
  if (typeof wx === "undefined" || !wx.requestSubscribeMessage) {
    console.warn("当前环境不支持微信订阅消息");
    return false;
  }
  return new Promise((resolve) => {
    wx.requestSubscribeMessage({
      tmplIds: [templateId],
      success(result: any) {
        const accepted = Object.values(result).some((value) => value === "accept");
        resolve(accepted);
      },
      fail() {
        resolve(false);
      }
    });
  });
}