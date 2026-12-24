# 青春抉择 · 大学生活抉择模拟

> 《移动应用开发基础》期末大作业 · 主题：虚拟人生小抉择
> 杨诺 / 20240313201 / 24 物联（华为班）· 独立完成

一款基于 HarmonyOS（ArkTS + ArkUI，Stage 模型）的单机文字抉择游戏。玩家扮演一名普通大学生，从大一开学第一课走到毕业典礼，在**学业、社团、交友、实习、保研**之间连续做 12 次抉择，每次抉择都会改变**学业值 / 心情值 / 社交值**，最终走向 5 种不同结局。

## 一、功能清单

| 编号 | 功能 | 说明 |
| --- | --- | --- |
| F1 | 首页与存档入口 | 显示结局收集进度、通关次数；有存档时按钮变为"继续我的四年"并提示上次进度 |
| F2 | 剧情推进 | 15 个剧情节点、38 个选项，覆盖大一至大四 6 个章节，含寒假三条支线 |
| F3 | 属性结算 | 每次抉择对学业值/心情值/社交值做叠加，结果裁剪到 0~100，属性条动画刷新 |
| F4 | 条件锁 | 部分选项有前置条件（如"投大厂实习"需要社交值 ≥ 50），未满足时置灰并提示原因 |
| F5 | 结局判定 | 按 5 条规则优先级匹配，得到 S/A/A/B/C 五个结局之一，并在结局页展示抉择轨迹 |
| F6 | 结局图鉴 | 已解锁结局亮色展示，未解锁为灰态，收集进度持久保存 |
| F7 | 数据持久化 | 基于 `@kit.ArkData` 的 preferences，每次抉择即时落盘，冷启动可续玩 |

## 二、开发环境

- DevEco Studio 5.0.3 Release
- HarmonyOS SDK：API 12（compatibleSdkVersion `5.0.0(12)`）
- 语言 / 模型：ArkTS（严格模式）、Stage 模型、单 HAP
- 设备：Phone / Tablet，竖屏

## 三、目录结构

```
青春抉择/
├─ AppScope/                            应用级配置与图标
├─ entry/
│  ├─ src/main/
│  │  ├─ ets/
│  │  │  ├─ entryability/EntryAbility.ets    UIAbility 生命周期、存档初始化
│  │  │  ├─ pages/Index.ets                  首页
│  │  │  ├─ pages/GamePage.ets               剧情与抉择页
│  │  │  ├─ pages/EndingPage.ets             结局结算页
│  │  │  ├─ pages/CollectionPage.ets         结局图鉴页
│  │  │  ├─ view/StatBar.ets                 属性条自定义组件
│  │  │  ├─ view/ChoiceCard.ets              选项卡片自定义组件
│  │  │  ├─ model/GameTypes.ets              数据模型（接口定义）
│  │  │  ├─ model/StoryData.ets              剧情配置（15 节点 / 38 选项）
│  │  │  ├─ model/GameEngine.ets             抉择引擎（纯函数，可单测）
│  │  │  ├─ model/SaveManager.ets            preferences 存档读写与校验
│  │  │  └─ common/Theme.ets                 主题常量
│  │  ├─ resources/                          字符串、颜色、图标、页面路由表
│  │  └─ module.json5                        模块与 Ability 配置
│  └─ src/ohosTest/ets/test/GameEngine.test.ets   hypium 单元测试
├─ docs/                                 界面截图、架构图、流程图
└─ README.md
```

## 四、运行方法

1. DevEco Studio 打开工程根目录（含 `build-profile.json5`），等待 `ohpm` 同步完成；
2. 首次运行需在 `File → Project Structure → Signing Configs` 勾选自动签名；
3. 选择 `entry` 模块，设备选已连接的 HarmonyOS 真机或 Phone 模拟器（API 12），点击 ▶ Run；
4. 单元测试：右键 `GameEngine.test.ets` → Run，或在 `ohosTest` 目标下执行。

## 五、页面截图

| 首页 | 剧情抉择 | 抉择反馈 |
| --- | --- | --- |
| ![首页](docs/01-home.png) | ![剧情](docs/02-game.png) | ![反馈](docs/03-feedback.png) |

| 结局结算 | 结局图鉴 |
| --- | --- |
| ![结局](docs/04-ending.png) | ![图鉴](docs/05-collection.png) |

## 六、核心设计

**数值模型**：学业值（50）、心情值（60）、社交值（40）初始值不同，学业权重最高、心情衰减最快，逼玩家在"卷"和"活"之间权衡。综合评分 = 学业 × 50% + 社交 × 30% + 心情 × 20%。

**结局规则**（按优先级匹配）：

| 优先级 | 结局 | 条件 |
| --- | --- | --- |
| 1 | 保研上岸（S） | 学业 ≥ 85 且 心情 ≥ 55 |
| 2 | 大厂实习转正（A） | 社交 ≥ 70 且 学业 ≥ 60 |
| 3 | 稳稳的普通结局（A） | 心情 ≥ 80 且 学业 ≥ 60 |
| 4 | 得到结果，弄丢自己（B） | 学业 ≥ 75 且 心情 < 40 |
| 5 | 遗憾（C） | 其余情况 |

**可测试性**：`GameEngine.ets` 不依赖任何 UI 与系统 API，全部为纯函数，因此可以直接在 Node 环境跑同一份源码做边界与枚举验证；枚举 100 098 条可行路径的结局分布见 `docs/diagram-dist.png`。

## 七、测试结论

`entry/src/ohosTest/ets/test/GameEngine.test.ets` 覆盖正常、边界、异常三类用例，共 17 个断言；同一份引擎源码在 Node 环境实测 **17 项全部通过**，详细用例与日志见报告第 5 章。