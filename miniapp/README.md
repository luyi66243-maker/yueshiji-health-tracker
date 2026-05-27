# 月事记微信小程序（uni-app）

## 已落地内容

- 4 Tab 页面骨架：首页、日历、推荐、我的。
- 云开发接入基础：`openid` 获取、用户档案初始化、基础仓储方法。
- 核心周期算法迁移：周期天数、阶段判断、下次经期预测、排卵日计算。
- 合规文档初稿：隐私政策、用户协议、未成年人说明、数据采集清单。
- 账号能力：数据导出、清空数据、注销账号接口封装。

## 目录结构

- `src/pages` 页面实现。
- `src/services` 云函数、数据仓储、订阅消息、账号管理。
- `src/utils/cycle.ts` 周期计算核心逻辑。
- `docs/compliance` 合规与审核文档。
- `cloudfunctions/common` 基础云函数（获取 `openid`）。

## 下一步运行方式

1. 在微信开发者工具或 HBuilderX 打开 `miniapp`。
2. 在 `manifest.json` 填写真实 `AppID`。
3. 在云开发中创建对应集合并设置权限规则。
4. 上传并部署 `cloudfunctions/common`。
5. 本地验证：执行 `npm run test:cycle` 校验算法脚本。
