# 月事记（YueNote）

一个面向女性健康管理的双端项目，包含：

- `miniapp`：微信小程序（uni-app + Vue3 + 腾讯云开发）
- `月事记`：iOS 原生应用（SwiftUI）

项目目标是围绕经期管理、每日打卡、健康指标记录与个性化建议，提供轻量、实用、可持续迭代的健康管理体验。

## 核心功能

- 微信登录与用户档案管理（昵称、头像、周期参数）
- 经期登记与日历联动（记录、预测、回显）
- 每日打卡（情绪、症状、备注）
- 健康指标记录（可持续追加与历史查看）
- 收藏与推荐内容联动
- 数据导出 / 清理 / 注销流程

## 技术栈

### 小程序端

- uni-app（Vue3 + TypeScript）
- 微信小程序云开发（Cloud Functions + Cloud Database）
- 微信开发者工具 CLI 自动构建/打开

### iOS 端

- SwiftUI
- 本地数据与业务页面体系

## 目录说明

```text
.
├── miniapp/                  # 微信小程序项目
│   ├── src/                  # 页面、服务、组合式逻辑、样式
│   ├── cloudfunctions/       # 云函数
│   └── docs/                 # 合规/发布文档
├── 月事记/                   # iOS SwiftUI 工程源码
└── README.md
```

## 小程序本地运行

```bash
# 构建微信小程序产物
npm --prefix "miniapp" run build:mp-weixin
```

然后在微信开发者工具导入：

`miniapp/dist/build/mp-weixin`

## 云开发部署（小程序）

1. 在微信云开发控制台创建环境
2. 部署云函数：`miniapp/cloudfunctions/common`
3. 创建集合：`users`、`cycle_records`、`daily_logs`、`health_metrics`、`content_favorites`
4. 配置对应数据库权限规则（见 `miniapp/docs/release` 文档）

## 项目亮点（求职视角）

- 完整的多端产品落地能力（iOS + 小程序）
- 从业务需求到数据模型、联动逻辑、上线部署全链路实践
- 真实用户场景下的状态一致性修复与可维护性优化
- UI 体系重构（可复用 token、风格统一、可持续扩展）

## 说明

本项目仅用于健康管理参考，不构成医疗诊断或治疗建议。
