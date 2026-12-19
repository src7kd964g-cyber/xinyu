# 心屿 · 情侣游戏 iOS 第一版

一款原生 SwiftUI 的 iPhone 双人小游戏 App：**真心话 · 大冒险** + **情侣飞行棋**。  
整体采用深色极光背景、Apple 风格毛玻璃卡片、渐变光晕与弹性动效；无账号、无联网、无广告，昵称只保存在本机。

> App 显示名：**心屿** ｜ Bundle ID：`com.xinyu.coupleplay` ｜ 最低系统：**iOS 16.0** ｜ 仅 iPhone 竖屏

> 视觉预览：`docs/视觉素材预览.png`（应用图标与装饰素材合成图，非真机界面截图；真机画面需在安装后查看）。

---

## 一、已经做好的功能

### 1. 进游戏前的昵称门槛（两个模块都要）

- 点击首页任意模块，都会先进入「情侣昵称确认」页。
- 必须同时填写 **男生昵称** 和 **女生昵称**，任一为空时按钮禁用并提示还差哪一个。
- 第一次为空；之后自动带出上次保存的昵称，改完点「进入…」才会真正开始。
- 昵称保存在本机 `UserDefaults`，首页状态条可随时点开修改。

### 2. 真心话 · 大冒险

- **1000 条原创中文题目**，全部在 `Xinyu/Resources/tasks.json`，和飞行棋共用同一个题库：

| 类型 | 基础 | 中等 | 18+ | 合计 |
|---|---:|---:|---:|---:|
| 真心话 | 200 | 200 | 100 | 500 |
| 大冒险 | 200 | 200 | 100 | 500 |
| 合计 | 400 | 400 | 200 | **1000** |

- 可随时切换：真心话 / 大冒险 × 基础 / 中等 / 18+。
- 抽题会避开最近 80 条，避免连续重复；支持「换一题」。
- 两人轮换：顶部可切换当前抽题的人；「完成 · 换人」会累计完成数并切到下一位。
- 18+ 首次选择时弹出成年确认页：双方已成年、彼此自愿、随时可说停；可在首页设置里重新锁定。
- 18+ 内容定位为 **暧昧、亲密互动向**（拥抱、亲吻、悄悄话、氛围感），不含露骨描写。

### 3. 情侣飞行棋

- **8×8 = 64 格** 的蛇形大棋盘，两位玩家（男生蓝棋 / 女生粉棋）同屏对战。
- 棋盘上方显示双方姓名与当前所在格数，底部显示当前回合；先到 **第 64 格并完成该格任务** 的一方获胜。
- 点击「掷骰子」：骰子滚动动画 → 棋子一格格前进 → 停在哪一格就自动弹出该格任务卡。
- 超过第 64 格会 **自动回弹**（例如 61 格掷出 4：62→63→62→61）。
- **每一个格子都有三档不同任务**：
  - 棋盘上的任务全部来自真心话大冒险的共享题库，共 `64 × 3 = 192` 个互不重复的任务映射。
  - 任务卡内有 **下拉菜单**（点击「本格任务等级」区域），可在 基础 / 中等 / 18+ 间切换，题目即时变化。
  - 按棋盘格号看，第 1、3、5…（奇数格）是真心话，第 2、4、6…（偶数格）是大冒险；第 64 格完成任务后触发胜利结算与彩带爱心动画。
- **任意格子都能点开预览**：还没掷骰子时点格子，会打开同一张任务卡（仅预览模式，可下拉关闭）。
- 「完成了 · 换人」进入对方回合；非终点格也支持「跳过任务 · 换人」。

### 4. 视觉与交互

- 深靛蓝 + 粉紫极光流动背景、星尘闪烁 Canvas。
- 全屏 `.ultraThinMaterial` 毛玻璃卡片 + 高光描边 + 彩色柔光阴影。
- 3 套颜色语义：基础薄荷绿、中等星云紫、18+ 玫瑰粉；男生冰蓝、女生蜜桃粉。
- 自定义 App 图标、首页双爱心玻璃装饰图、启动页深色背景。
- 触感反馈（轻/中/成功）覆盖抽题、掷骰、落格、完成与胜利。

---

## 二、工程结构

```
Xinyu/
├── Xinyu.xcodeproj/                 # 可直接用 Xcode 打开的工程
├── Xinyu/
│   ├── XinyuApp.swift               # @main 入口
│   ├── Info.plist
│   ├── Models/GameModels.swift      # 题型、档位、玩家角色、棋盘路径
│   ├── Services/TaskBank.swift      # 题库读取 + 随机抽题 + 格子任务映射
│   ├── State/CoupleStore.swift      # 昵称、18+ 开关本地存储
│   ├── Theme/
│   │   ├── Palette.swift
│   │   └── GlassComponents.swift    # 极光背景、毛玻璃卡片、按钮样式
│   ├── Views/
│   │   ├── HomeView.swift
│   │   ├── SettingsSheetView.swift
│   │   ├── CoupleSetupView.swift    # 两个昵称必填门槛
│   │   ├── CoupleEntryFlow.swift    # 昵称页 → 对应游戏
│   │   ├── TruthDareView.swift
│   │   ├── Components/
│   │   │   ├── PlayerBadgeView.swift
│   │   │   └── AdultGateView.swift
│   │   └── Board/
│   │       ├── BoardGameView.swift
│   │       ├── BoardGameViewModel.swift
│   │       ├── BoardCellView.swift
│   │       ├── BoardTaskSheetView.swift
│   │       ├── DiceView.swift
│   │       └── WinnerOverlayView.swift
│   ├── Resources/tasks.json         # 1000 条题库
│   └── Assets.xcassets/             # AppIcon、AppMark、HeroHearts、颜色
├── .github/workflows/build-unsigned-ipa.yml  # 云端自动打无签名 IPA
├── scripts/build_unsigned_ipa.sh    # macOS 本地一键打包
└── docs/爱思助手自签安装教程.md
```

---

## 三、怎么得到可以自签的 IPA

> 说明：当前交付环境是 Linux，无法直接运行 Xcode 编译出 IPA；但工程、题库、图标、工程文件和自动构建脚本都已完整准备好。下面任选一种方式，就能生成 `Xinyu-unsigned.ipa`，再交给爱思助手自签。

### 方式 A：GitHub Actions 云端编译（不需要 Mac）

1. 在 GitHub 新建一个仓库（Private 也可以）。
2. 把本目录（`Xinyu` 整个工程，包含 `.github` 文件夹）上传到仓库默认分支 `main`。
   - 如果网页上传不方便传隐藏文件夹：先上传其余所有文件，再在仓库里点 `Add file → Create new file`，文件名填 `.github/workflows/build-unsigned-ipa.yml`，把工程里该文件的内容粘贴进去并提交。
3. 提交后 Actions 会自动运行 **Build Unsigned IPA**；也可以进 `Actions → Build Unsigned IPA → Run workflow` 手动触发。
4. 等绿色对勾出现，在本次运行页面底部 `Artifacts` 下载 **`Xinyu-unsigned-ipa`**，解压后得到 `Xinyu-unsigned.ipa`。

### 方式 B：Mac + Xcode 本地编译（Xcode 15 或更新版本）

```bash
cd Xinyu
chmod +x scripts/build_unsigned_ipa.sh
./scripts/build_unsigned_ipa.sh
```

成功后在 `dist/Xinyu-unsigned.ipa` 找到无签名 IPA。  
也可以直接双击 `Xinyu.xcodeproj`，选择模拟器运行预览，或选择真机并配置自己的 Team 调试安装。

---

## 四、爱思助手自签安装（简版）

1. 电脑安装并打开 **爱思助手**，用数据线连接 iPhone，手机上点「信任此电脑」。
2. 进入 **工具箱 → IPA 签名**（不同版本可能叫「IPA 签名 / 苹果 ID 自签」）。
3. 点「添加 IPA 文件」，选择 `Xinyu-unsigned.ipa`。
4. 点「添加 Apple ID」，登录你的 Apple ID（免费账号即可；按提示完成双重验证）。
5. 点「开始签名」，等待提示签名成功。
6. 签名成功后，用爱思助手把已签名应用安装到连接的 iPhone；或到「我的设备 → 应用游戏 → 导入安装」选择签名后的 IPA。
7. iPhone 首次打开若提示「未受信任的开发者」：  
   **设置 → 通用 → VPN 与设备管理 → 开发者 App → 选择你的 Apple ID → 信任**。
8. iOS 16 及以上若提示需要开发者模式：  
   **设置 → 隐私与安全性 → 开发者模式 → 打开 → 重启手机**。

更详细的常见问题见 `docs/爱思助手自签安装教程.md`。

---

## 五、常见问题

- **免费 Apple ID 签名能用多久？** 通常 7 天；到期后重新签名安装即可。想长期使用需要加入 Apple Developer Program 的付费账号签名。
- **提示 Bundle ID 冲突 / 无法创建描述文件？** 把工程 Target 的 `PRODUCT_BUNDLE_IDENTIFIER`（当前 `com.xinyu.coupleplay`）或构建工作流里的值改成带自己名字/数字的唯一 ID，例如 `com.xinyu.coupleplay.2026`，重新打包再签。
- **题库能改吗？** 能，直接编辑 `Xinyu/Resources/tasks.json`，保持 `truth/dare` 与 `basic/medium/adult` 结构和条目数即可；飞行棋自动使用更新后的共享题库。
- **18+ 能关掉吗？** 首页右上角齿轮 → 19+ 卡片里点「重新锁定 18+ 内容」。锁定后再次选择 18+ 会重新要求成年确认。
- **数据会上传吗？** 不会。没有网络请求，没有账号系统；昵称、18+ 开关只存在本机 `UserDefaults`。
- **为什么最低 iOS 16.0？** 使用了 `.presentationDetents`、`.scrollDismissesKeyboard`、Canvas 动效等 iOS 16 API；iPhone 8 及之后机型均支持升级到 iOS 16。