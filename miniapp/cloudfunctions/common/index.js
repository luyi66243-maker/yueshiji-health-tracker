const cloud = require("wx-server-sdk");

cloud.init({
  env: cloud.DYNAMIC_CURRENT_ENV
});

const COLLECTION_NAMES = [
  "users",
  "cycle_records",
  "daily_logs",
  "health_metrics",
  "content_favorites"
];

async function initCollections() {
  const db = cloud.database();
  const results = [];

  for (const name of COLLECTION_NAMES) {
    try {
      await db.createCollection(name);
      results.push({ name, status: "created" });
    } catch (error) {
      const message = String(error?.message || error?.errMsg || "");
      if (message.includes("already exists") || message.includes("CollectionAlreadyExists")) {
        results.push({ name, status: "exists" });
        continue;
      }
      if (message.includes("permission denied") || message.includes("Unauthorized")) {
        results.push({ name, status: "permission_denied" });
        continue;
      }
      results.push({ name, status: "failed", message });
    }
  }

  return results;
}

exports.main = async (event) => {
  const wxContext = cloud.getWXContext();
  if (event.action === "getOpenId") {
    return {
      openid: wxContext.OPENID,
      appid: wxContext.APPID,
      unionid: wxContext.UNIONID || ""
    };
  }
  if (event.action === "initCollections") {
    const results = await initCollections();
    return {
      ok: true,
      results
    };
  }
  return {
    ok: false,
    message: "unknown action"
  };
};
