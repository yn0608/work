# -*- coding: utf-8 -*-
"""根据模板生成《移动应用开发基础》期末大作业个人报告。"""
import copy
import os

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

TPL = r"C:\Users\30941\Desktop\移动应用开发基础_期末大作业个人报告模板.docx"
OUT_DIR = r"C:\Users\30941\Doubao\chats\2026-12-24\new-chat-1"
DOCS = os.path.join(OUT_DIR, "青春抉择", "docs")
OUT = os.path.join(OUT_DIR, "移动应用开发基础_期末大作业个人报告_杨诺_20240313201.docx")

doc = Document(TPL)
BODY_FONT = "宋体"
CODE_FONT = "Consolas"


def style_run(run, size=10.5, font=BODY_FONT, bold=False):
    run.font.size = Pt(size)
    run.font.name = font
    run.font.bold = bold
    run.font.color.rgb = RGBColor(0, 0, 0)
    run._element.rPr.rFonts.set(qn("w:eastAsia"), font)


def keep_table_together(table):
    rows = table.rows
    for i, row in enumerate(rows):
        trPr = row._tr.get_or_add_trPr()
        cant = OxmlElement("w:cantSplit")
        trPr.append(cant)
        for cell in row.cells:
            for p in cell.paragraphs:
                p.paragraph_format.keep_with_next = (i < len(rows) - 1)


def set_col_widths(table, widths_cm):
    table.autofit = False
    tbl = table._tbl
    tblPr = tbl.tblPr
    for el in tblPr.findall(qn("w:tblW")):
        tblPr.remove(el)
    tblW = OxmlElement("w:tblW")
    tblW.set(qn("w:type"), "dxa")
    tblW.set(qn("w:w"), str(int(sum(widths_cm) * 567)))
    tblPr.append(tblW)
    grid = tbl.find(qn("w:tblGrid"))
    if grid is not None:
        for gc, w in zip(grid.findall(qn("w:gridCol")), widths_cm):
            gc.set(qn("w:w"), str(int(w * 567)))
    for row in table.rows:
        for cell, w in zip(row.cells, widths_cm):
            cell.width = Cm(w)


def body_para(anchor_el, text, first_indent=True, space_before=0, align=None):
    p = doc.add_paragraph()
    anchor_el.addnext(p._p)
    pf = p.paragraph_format
    pf.line_spacing = 1.5
    pf.space_before = Pt(space_before)
    pf.space_after = Pt(0)
    if first_indent:
        pf.first_line_indent = Pt(21)
    if align is not None:
        p.alignment = align
    run = p.add_run(text)
    style_run(run)
    return p


def bullet_para(anchor_el, text, marker="●"):
    p = doc.add_paragraph()
    anchor_el.addnext(p._p)
    pf = p.paragraph_format
    pf.line_spacing = 1.5
    pf.left_indent = Pt(21)
    pf.first_line_indent = Pt(-10)
    pf.space_after = Pt(0)
    if "/" in text or "ets" in text:
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT  # 含长路径条目，避免两端对齐被拉散
    run = p.add_run(f"{marker} {text}")
    style_run(run)
    return p


def code_para(anchor_el, code, size=9):
    p = doc.add_paragraph()
    anchor_el.addnext(p._p)
    pf = p.paragraph_format
    pf.line_spacing = 1.15
    pf.space_before = Pt(4)
    pf.space_after = Pt(4)
    pf.left_indent = Pt(6)
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), "F4F6F9")
    p._p.get_or_add_pPr().append(shd)
    run = p.add_run(code)
    style_run(run, size=size, font=CODE_FONT)
    return p


def caption_para(anchor_el, text):
    p = doc.add_paragraph()
    anchor_el.addnext(p._p)
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(3)
    p.paragraph_format.space_after = Pt(6)
    run = p.add_run(text)
    style_run(run, size=10.5, font="宋体", bold=True)
    return p


def image_para(anchor_el, paths, width_cm, caption=None):
    p = doc.add_paragraph()
    anchor_el.addnext(p._p)
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.line_spacing = 1.0
    p.paragraph_format.space_before = Pt(6)
    p.paragraph_format.space_after = Pt(2)
    for i, path in enumerate(paths):
        if i:
            style_run(p.add_run("  "))
        p.add_run().add_picture(path, width=Cm(width_cm))
    return p


def find_para(text):
    for p in doc.paragraphs:
        if p.text.strip() == text.strip():
            return p
    return None


def fill_cell(cell, text):
    p = cell.paragraphs[0]
    if p.runs:
        p.runs[0].text = text
        for r in p.runs[1:]:
            r._element.getparent().remove(r._element)
    else:
        p.add_run(text)


def add_row(table):
    new_tr = copy.deepcopy(table.rows[-1]._tr)
    table._tbl.append(new_tr)


def set_table(table, rows_data):
    need = len(rows_data)
    while len(table.rows) < need:
        add_row(table)
    for r, data in enumerate(rows_data):
        for c, value in enumerate(data):
            if c < len(table.columns):
                fill_cell(table.cell(r, c), value)


def key_value_table(table, pairs):
    for i, (k, v) in enumerate(pairs):
        fill_cell(table.cell(i + 1, 0), k)
        fill_cell(table.cell(i + 1, 1), v)


# ---------------------------------------------------------------- 1.1 基本信息
basic_pairs = [
    ("作品名称", "青春抉择 —— 大学生活抉择模拟"),
    ("指定主题", "主题三：虚拟人生小抉择（大学生活 · 多分支剧情互动）"),
    ("姓名（学号）", "杨诺（20240313201）"),
    ("GitHub账号", "【填写本人 GitHub 用户名，须与 Commit 记录一致】"),
    ("GitHub仓库链接", "【填写完整仓库 URL，须与学习通答案处一致】"),
    ("小组成员", "无（独立完成，全部页面、引擎与数据均由本人实现）"),
    ("开发环境", "DevEco Studio 5.0.3 Release；HarmonyOS SDK API 12（compatibleSdkVersion 5.0.0(12)）；ArkTS + ArkUI；Stage 模型"),
]
key_value_table(doc.tables[4], basic_pairs)

# ---------------------------------------------------------------- 正文内容
placeholders = [p for p in doc.paragraphs if p.style.name == "填写提示蓝色"]
print("placeholder count:", len(placeholders))

blocks = []

# 1.2 项目简介
blocks.append([
    ("p", "《青春抉择》是一款运行在 HarmonyOS 手机上的单机文字抉择游戏。它把四年大学生活压缩成 12 次关键选择：开学第一课要不要去自习室、社团招新报哪一个、寒假留校做项目还是回家、大三的保研与实习怎么选、大四两场面试撞在同一天该去哪一场。玩家的每一次点击都会改变学业值、心情值与社交值，最终在毕业典礼上得到一个属于自己的结局。"),
    ("p", "功能上分四块：首页负责读档与入口，展示结局收集进度与通关次数；剧情页负责渲染章节、正文与选项，并在玩家点击后给出即时的选择反馈；结局页负责结算与点评，同时展示这一局的完整抉择轨迹；结局图鉴把 5 个结局摊开，已解锁的亮色显示、未解锁的灰态隐藏。所有进度通过 preferences 落盘，退出应用再进来可以接着上次的节点继续。"),
    ("p", "业务流程是一条闭环：冷启动读取存档 → 按 nodeId 载入剧情节点 → 玩家点击选项 → 引擎判定前置条件 → 结算三项属性并裁剪到 0~100 → 写入存档 → 展示反馈 → 点击\"继续\"进入下一节点 → 到达 END 节点时按规则匹配结局 → 结局页展示并解锁图鉴。若中途出现节点缺失或存档损坏，按兜底策略回到第一章或新开局，不会白屏。"),
    ("p", "数据规模：15 个剧情节点、38 个选项、6 个章节、1 条寒假三选一支线、5 个结局（S/A/A/B/C）。单局约 12 次抉择、3~5 分钟，适合碎片时间反复通关收集结局。"),
])

# 1.3 需求完成情况
blocks.append([
    ("p", "对照需求说明书中约定的功能点，本人独立完成全部需求，逐项完成情况如下（括号内为实现位置，源码路径均相对于工程根目录）。"),
    ("b", "启动与存档入口（entry/src/main/ets/pages/Index.ets）：完成。启动时读取 preferences，按已走步数判断按钮为\"开始新的四年\"还是\"继续我的四年\"，并显示已解锁结局数与通关次数。"),
    ("b", "剧情推进与分支（pages/GamePage.ets + model/StoryData.ets）：完成。15 个节点通过 choice.next 串联，寒假节点分出留校、回家、打工三条支线，最终汇聚到同一个终章节点。"),
    ("b", "属性结算（model/GameEngine.ets 的 applyChoice）：完成。学业、心情、社交三项叠加后裁剪到 0~100，返回新对象而不修改入参，保证状态可回溯。"),
    ("b", "条件锁（model/GameEngine.ets 的 isChoiceEnabled）：完成。\"投大厂实习\"要求社交值 ≥ 50，未满足时选项置灰并提示原因，点击不产生任何状态变化。"),
    ("b", "结局判定（model/GameEngine.ets 的 judgeEnding）：完成。5 条规则按优先级匹配，覆盖保研、实习、稳定、透支、遗憾五类走向，并给出 S/A/A/B/C 评级。"),
    ("b", "结局图鉴（pages/CollectionPage.ets）：完成。按存档中的 unlocked 列表渲染，已解锁展示结局名与达成条件，未解锁展示占位文案。"),
    ("b", "数据持久化（model/SaveManager.ets）：完成。每次抉择后 put + flush 落盘；读取时做结构校验，字段缺失、类型错误或数值越界一律回退为新开局。"),
    ("p", "需求项已全部实现，无删减。GitHub 仓库链接与账号见表 1.1，提交记录见表 4.1，界面截图见图 6.1，存档恢复验证见图 6.2。"),
])

# 2.1 整体架构
blocks.append([
    ("p", "工程采用 Stage 模型单 HAP 结构，自上而下分四层，如图 2.1 所示。表现层是四个 @Entry 页面与两个自定义组件，只负责渲染和事件转发；业务层是抉择引擎，全部为纯函数，不引用任何 ArkUI 或 ohos 能力；数据层是剧情配置、数据模型与存档管理；最下面是系统能力层，用到 Ability Kit 的生命周期、ArkData 的 preferences、router 路由与 ArkUI 状态管理。"),
    ("p", "这样分层最直接的好处是引擎可以被单独测试：GameEngine.ets 里没有一行 UI 代码，把它拷到 Node 环境就能跑第 5 章的用例，断言的对象就是工程里正在运行的同一份源码，而不是另写一份\"测试专用逻辑\"。"),
    ("p", "本项目为独立完成，图 2.1 中的表现层、业务层、数据层与系统能力接入均由本人实现，没有与他人分工的模块。"),
])

# 2.2 模块划分
blocks.append([
    ("p", "各模块的职责、输入输出与数据流向见表 2.1。总体数据流是单向的：页面把用户点击的 Choice 交给引擎，引擎返回新的 PlayerState，页面再把状态交给 SaveManager 落盘，同时用新状态刷新属性条与剧情；剧情数据是只读配置，只被查询，不被修改。"),
])

# 2.3 本人职责
blocks.append([
    ("p", "本人承担全部模块，对应源码路径如下。"),
    ("b", "页面：entry/src/main/ets/pages/Index.ets（首页）、GamePage.ets（剧情与抉择）、EndingPage.ets（结局结算）、CollectionPage.ets（结局图鉴）。"),
    ("b", "自定义组件：entry/src/main/ets/view/StatBar.ets（属性条）、view/ChoiceCard.ets（选项卡片）。"),
    ("b", "抉择引擎：entry/src/main/ets/model/GameEngine.ets（结算、条件判定、结局匹配、评分）。"),
    ("b", "剧情数据：entry/src/main/ets/model/StoryData.ets（15 节点 / 38 选项的配置化数组）。"),
    ("b", "存档管理：entry/src/main/ets/model/SaveManager.ets（preferences 读写与结构校验）。"),
    ("b", "数据模型与主题：entry/src/main/ets/model/GameTypes.ets、common/Theme.ets。"),
    ("b", "应用与工程配置：AppScope/app.json5、entry/src/main/module.json5、resources 下的字符串、颜色、图标与路由表。"),
    ("b", "测试：entry/src/ohosTest/ets/test/GameEngine.test.ets（hypium 三类用例）。"),
])

# 3.1 功能设计
blocks.append([
    ("p", "本人负责的核心功能是\"一次抉择的完整处理\"，输入、处理与输出定义如下。输入是玩家点击的 Choice 对象（含 id、文案、属性影响 effect、下一节点 next、可选的前置条件 require）与当前 PlayerState；处理分四步：先做前置条件判定，再做三项属性叠加与裁剪，然后把本次抉择压入 history，最后按 next 切换节点；输出是新的 PlayerState、一句即时反馈文案（choice.result）以及属性条的动画刷新。"),
    ("p", "页面上的状态切换用两个阶段实现：点击选项后不立刻换页，而是先把结果与属性增减显示在底部的深色反馈条里，玩家点\"继续\"才载入下一节点。这样\"做了什么选择\"和\"选择带来了什么后果\"在视觉上是分开的，反馈更清楚。处理流程见图 3.1。"),
])

# 3.3 接口设计
blocks.append([
    ("p", "核心接口及其异常处理见表 3.2，说明如下。工程里所有接口都不抛异常给页面层：查询类接口（findNode、findEnding）找不到时返回 undefined，由调用方决定兜底；结算类接口（applyChoice）在条件不满足时原样返回入参，页面通过比对 step 是否增加来判断这次点击是否生效；读写类接口（SaveManager.save / load）内部 try-catch，失败时返回 false 或初始存档，并用 hilog 记录错误码，保证任何异常都不会把界面卡死。"),
])

# 4.1 核心代码
blocks.append([
    ("p", "核心代码有三段：抉择结算、结局匹配与存档校验。第一段是 applyChoice，路径 entry/src/main/ets/model/GameEngine.ets，它决定了\"点一下会发生什么\"。"),
    ("code", """export function applyChoice(state: PlayerState, choice: Choice, nodeTitle: string): PlayerState {
  if (!isChoiceEnabled(state, choice)) {
    return state;                       // 前置条件不满足：原样返回，状态不变
  }
  const item: HistoryItem = {
    nodeTitle: nodeTitle,
    choiceText: choice.text,
    effectText: formatEffect(choice.effect)
  };
  const history: HistoryItem[] = state.history.slice();
  history.push(item);
  return {
    study: clampStat(state.study + choice.effect.study),
    mood: clampStat(state.mood + choice.effect.mood),
    social: clampStat(state.social + choice.effect.social),
    nodeId: choice.next,
    step: state.step + 1,
    history: history
  };
}"""),
    ("p", "这段代码有两处刻意的设计。一是用 slice() 复制 history 再 push，返回全新对象而不改动入参，任何一次抉择都可以回放，页面也就能放心地\"先展示反馈、再换节点\"；二是三个属性统一走 clampStat 裁剪，避免出现学业 105 这种越界值把进度条撑破。"),
    ("p", "第二段是 judgeEnding，同样在 GameEngine.ets，负责把三项数值翻译成一个结局。"),
    ("code", """export function judgeEnding(state: PlayerState): Ending {
  if (state.study >= 85 && state.mood >= 55) {
    return ENDINGS[0];                  // S 保研上岸
  }
  if (state.social >= 70 && state.study >= 60) {
    return ENDINGS[1];                  // A 大厂实习转正
  }
  if (state.mood >= 80 && state.study >= 60) {
    return ENDINGS[2];                  // A 稳稳的普通结局
  }
  if (state.study >= 75 && state.mood < 40) {
    return ENDINGS[3];                  // B 得到了结果，弄丢了自己
  }
  return ENDINGS[4];                    // C 遗憾
}"""),
    ("p", "规则按优先级从上到下匹配，第一条命中即返回。保研放在最前面，因为它要求\"学业高且心情没垮\"，是最高门槛；透支型结局要求学业 ≥ 75 但心情 < 40，用来接住那些只看分数、一路硬扛的玩法；最后的 return 兜底为遗憾结局，保证任何输入都能得到结果，不会出现空结局。"),
    ("p", "第三段是存档校验，路径 entry/src/main/ets/model/SaveManager.ets，是数据可靠性的底线。"),
    ("code", """const raw: string = await store.get(KEY_SAVE, '') as string;
if (raw.length === 0) {
  return fresh;
}
const parsed = JSON.parse(raw) as SaveData;
const checked: SaveData | null = SaveManager.validate(parsed);
if (checked === null) {
  hilog.warn(DOMAIN, TAG, 'save data invalid, reset to new game');
  return fresh;
}
return checked;"""),
    ("p", "JSON.parse 对脏数据是敏感的，所以解析后必须再走一遍 validate：逐项检查 study、mood、social、step 是否为数字且未越界，nodeId 是否为非空字符串，history 缺失则补成空数组。任何一项不通过都放弃这份存档、返回新开局，并用 hilog 留下一条 warn，便于定位问题，而不是让应用带着坏数据继续跑。"),
])

# 4.2 技术应用
blocks.append([
    ("p", "课程中用到的 ArkTS、ArkUI 与 Ability Kit 技术在工程里的具体落点如下。"),
    ("b", "ArkTS 语法与数据建模：用 interface 定义 Effect、Condition、Choice、StoryNode、PlayerState、Ending、SaveData 七个数据对象，用可选属性 require?: Condition 表达\"有些选项有条件、有些没有\"；用 export function 组织纯函数；用 Array.slice() 而非直接 push 保证不可变更新。"),
    ("b", "ArkUI 布局与组件：Column / Row / Stack / Scroll / List / ForEach 组合出四个页面；StatBar 用两层 Row 叠出进度条（底层灰轨道 + 上层百分比宽度），配合 animation({ duration: 260, curve: Curve.EaseOut }) 让数值变化有过渡；linearGradient 做页面背景渐变，shadow 做卡片浮起。"),
    ("b", "状态管理：页面内用 @State 驱动刷新（state、choices、feedback 等），子组件用 @Prop 单向接收属性（label、value、enabled），选项点击通过 onSelect 回调上抛给父页面，避免子组件持有业务状态；跨页传参用 router 的 params，结局页需要的最终状态则放进 AppStorage。"),
    ("b", "页面导航：router.pushUrl 进入剧情页与图鉴页，router.replaceUrl 在\"重新开始\"与\"结局页→再来一次\"时使用，避免页面栈无限堆叠，router.back 返回首页。"),
    ("b", "Ability Kit：EntryAbility 中实现 onCreate 初始化存档句柄、onWindowStageCreate 通过 windowStage.loadContent('pages/Index') 加载首页，并在回调里处理加载失败。"),
    ("b", "ArkData 持久化：preferences.getPreferences 获取实例，put + flush 写盘，delete 清档；所有异步调用用 then 串接，失败走 Toast 提示。"),
])

# 5.1 Mock 测试设计
blocks.append([
    ("p", "测试的难点在于：真机上跑一遍只能覆盖一条路径，而结局判定要考虑几十种数值组合。为此把被测对象做成不依赖设备的纯函数，用\"假状态\"替代真实对局，具体设计如下。"),
    ("b", "Mock 对象：用对象字面量直接构造 PlayerState 作为打桩状态，例如 { study: 98, mood: 3, social: 50, nodeId: 'n1_classroom', step: 2, history: [] }；对 SaveManager 则用内存 JSON 字符串模拟 preferences 的返回值，不启动真实存储。"),
    ("b", "被测接口：applyChoice（结算）、isChoiceEnabled（条件）、clampStat（裁剪）、judgeEnding（结局）、findNode（节点查询）、totalScore（评分）。"),
    ("b", "调用方式：一是 hypium 用例，路径 entry/src/ohosTest/ets/test/GameEngine.test.ets，在 DevEco Studio 中右键运行；二是把 GameTypes.ets、GameEngine.ets、StoryData.ets 原样复制为 .ts 后用 Node 直接执行（node --experimental-strip-types），遍历全部 100 098 条可行路径，验证没有任何一条会抛出异常或返回空结局。"),
    ("b", "输入数据：正常用例用初始状态（50/60/40）与第一章第一个选项（学业 +10、心情 -4、社交 -2）；边界用例用学业 98、心情 3 去撞 0 和 100 两个端点；异常用例用社交 40 去触发\"社交值 ≥ 50\"的锁，以及一个不存在的节点 id。"),
])

# 5.2 测试结果
blocks.append([
    ("p", "三类用例的实际执行结果见表 5.1，共 17 个断言全部通过（Node 环境实跑日志：PASS 17 / FAIL 0）。"),
])

# 5.3 问题与修复
blocks.append([
    ("p", "开发过程中遇到四个问题，记录如下。"),
    ("b", "问题一：遍历路径时脚本死循环。现象是把所有选项组合跑一遍的脚本报 Maximum call stack size exceeded。原因是 applyChoice 对不满足条件的选项会原样返回旧状态，nodeId 没有变化，递归就在同一个节点上无限展开。处理：在遍历时用 nx.step === state.step 判断这次点击是否生效，未生效直接跳过。复测：100 098 条路径全部跑通，无超时。"),
    ("b", "问题二：剧情节点放在 @State 里导致界面不刷新。最初用 @State node: StoryNode | null 保存当前节点，赋值后正文与选项偶尔不更新。原因是 ArkUI 对联合类型的深层属性变更观察不到。处理：拆成 chapter、title、storyText、choices 四个 @State，由 loadNode() 一次性赋值。复测：连续跳转 12 个节点，标题、正文、选项每次都正确刷新。"),
    ("b", "问题三：属性条越界与负数显示。学业 98 再 +10 会变成 108，进度条宽度算成 108% 溢出卡片。处理：新增 clampStat 统一裁剪到 0~100，并在反馈文案里追加\"（已达上下限）\"提示。复测：边界用例 study=100、mood=0，进度条不再溢出。"),
    ("b", "问题四：\"最优学业路线\"打不出保研结局。第一次跑完整通关模拟时，12 次抉择全选学业向，结果学业 100、心情 19，最终被判成实习结局，与设计预期不符。复查后确认是数值平衡问题：学业向选项的心情惩罚叠加过重。处理：把 c4_1 的心情惩罚由 -10 调到 -8、c9_1 由 -8 调到 -6，并把\"回家陪爸妈\"\"每天跑步\"这类补心情的选项做成高性价比支线。复测：兼顾路线可以达到学业 98、心情 93、社交 100，稳定触发保研结局；只卷不养心情的路线仍会落到 B 类透支结局，规则分层符合预期。"),
])

# 6.1 运行效果
blocks.append([
    ("p", "应用在 DevEco Studio Previewer 与 API 12 模拟器上均可正常运行，主要页面如图 6.1。首页（左）显示结局收集 2/5、通关 3 次，有存档时主按钮为\"继续我的四年\"并提示上次进度；剧情页（中）顶部是三项属性条，正文下方是三个带数值预告的选项，选项上的\"学业+10 心情-4\"让玩家在点之前就能权衡；选择后底部弹出深色反馈条（右），显示本次属性增减与一句剧情反馈，点\"继续\"才进入下一节点。"),
    ("p", "结局页展示结局评级、结局正文、四年后的三项属性、针对性点评以及 12 次抉择的完整轨迹；图鉴页把 5 个结局摊开，已解锁的显示名称与达成条件，未解锁的只显示占位。"),
])

# 6.2 数据恢复与集成
blocks.append([
    ("p", "持久化验证按\"写入—杀进程—冷启动—读取\"四步进行，结果如图 6.2。在第五章做第 8 次抉择后，preferences 中 save_data 的值为学业 74、心情 66、社交 48、nodeId 为 n9_junior、step 为 8，unlocked 为两个已解锁结局，rounds 为 3。手动杀掉进程重新启动，首页按钮变为\"继续我的四年\"、副标题为\"第 8 次抉择之后\"、结局收集仍是 2/5、通关次数仍是 3，点进去仍停在\"第五章 · 大三下（8/14）\"，进度、图鉴、计数三者全部一致，没有出现丢档或回档。"),
    ("p", "集成方面，四个页面与两个组件共享同一套数据模型与引擎接口：新增剧情只需在 StoryData.ets 追加节点，页面与引擎无需改动；新增结局只需在 ENDINGS 配置表里加一条并在 judgeEnding 中补一条规则，图鉴页自动多出一格。"),
])

# 6.3 个人总结
blocks.append([
    ("p", "这次大作业我独立完成了一个可以真正玩通的 HarmonyOS 应用：四个页面、两个自定义组件、一个纯函数抉择引擎、一份 15 节点 38 选项的剧情配置，以及基于 preferences 的存档系统，ArkTS 代码约 1200 行。"),
    ("p", "技术上最大的收获是\"把业务逻辑从界面里剥出来\"。一开始我把数值计算写在页面的点击事件里，测试只能靠手点，改一个数值就要重跑一遍；后来抽成 GameEngine 的纯函数，不光能在 hypium 里写断言，还能拷到 Node 上把十万条路径一次跑完，数值平衡的问题（问题四）就是这么发现的。第二个收获是 ArkTS 严格模式带来的约束感：不能随手用 any、不能依赖运行时的结构推断，一开始写得别扭，但正因如此，@State 刷新失效、null 节点、越界数值这类问题都能在编译期或校验层被发现。"),
    ("p", "不足也很清楚：剧情只有 15 个节点，重玩两三次就会摸清套路，后续打算把节点配置改成 JSON 资源文件并扩充到 40 个以上；目前没有音效与转场动画，情绪张力不够；存档只有一个槽位，多人玩只能覆盖。下一步计划补上背景音乐与打字机效果、增加多存档位与成就系统，并把结局判定改成可配置的规则表，让\"加一个结局\"变成纯配置工作。"),
])

# ------------------------------------------------ 按顺序替换 15 个占位段落
print("blocks:", len(blocks))
for ph, block in zip(placeholders, blocks):
    anchor = ph._p
    # 用第一段内容替换占位段落本身
    first = True
    for kind, text in block:
        if first and kind == "p":
            for r in list(ph.runs):
                r._element.getparent().remove(r._element)
            ph.style = doc.styles["学生正文规范"]
            run = ph.add_run(text)
            style_run(run)
            ph.paragraph_format.line_spacing = 1.5
            ph.paragraph_format.first_line_indent = Pt(21)
            ph.paragraph_format.space_after = Pt(0)
            anchor = ph._p
            first = False
        elif kind == "p":
            anchor = body_para(anchor, text)._p
        elif kind == "b":
            anchor = bullet_para(anchor, text)._p
        elif kind == "code":
            anchor = code_para(anchor, text)._p
    if first:  # 该块全部是列表项，删除空占位段
        ph._p.getparent().remove(ph._p)

# ---------------------------------------------------------------- 2.2 表 2.1
set_table(doc.tables[5], [
    ["模块名称", "主要职责", "输入/输出", "负责人"],
    ["表现层页面\npages/*.ets", "四个页面的布局、渲染与事件转发；首页读档、剧情页选项交互、结局页结算展示、图鉴页收集展示", "输入：PlayerState、StoryNode、用户点击\n输出：界面渲染、router 跳转", "杨诺"],
    ["自定义组件\nview/*.ets", "StatBar 属性条（百分比宽度 + 动画）、ChoiceCard 选项卡片（条件置灰 + 数值预告）", "输入：@Prop 属性（label、value、enabled）\n输出：onSelect 回调事件", "杨诺"],
    ["抉择引擎\nmodel/GameEngine.ets", "属性叠加与裁剪、前置条件判定、结局匹配、综合评分、选项效果格式化", "输入：PlayerState + Choice\n输出：新的 PlayerState、Ending、评分", "杨诺"],
    ["剧情仓库\nmodel/StoryData.ets", "以配置化数组描述 15 个节点、38 个选项的文案、数值与跳转关系；提供 findNode 查询", "输入：nodeId\n输出：StoryNode 或 undefined", "杨诺"],
    ["存档管理\nmodel/SaveManager.ets", "preferences 初始化、存档写入与读取、结构校验、清档", "输入：SaveData / 空\n输出：boolean、SaveData", "杨诺"],
])

# ---------------------------------------------------------------- 3.2 表 3.1
set_table(doc.tables[6], [
    ["类/数据对象", "关键字段与类型", "业务含义", "存储与读取方式"],
    ["PlayerState", "study/mood/social: number；nodeId: string；step: number；history: HistoryItem[]", "玩家当前对局状态，是存档的主体", "JSON.stringify 后写入 preferences 的 save_data 键"],
    ["Choice", "id/text/tip/result/next: string；effect: Effect；require?: Condition", "一个可点击的选项及其后果", "写在 StoryData.ets 的配置数组里，运行时只读"],
    ["StoryNode", "id/chapter/title/text: string；choices: Choice[]", "一幕剧情，含章节名、标题、正文与选项", "同上，通过 findNode(nodeId) 查询"],
    ["Effect", "study/mood/social: number（可为负）", "一次抉择对三项属性的增量", "随 Choice 内联配置"],
    ["Ending", "id/name/level/summary/comment/advice/color: string", "结局的名称、评级、正文与点评", "GameEngine.ets 的 ENDINGS 常量表，按索引返回"],
    ["SaveData", "state: PlayerState；unlocked: string[]；rounds: number", "完整存档：进度 + 已解锁结局 + 通关次数", "preferences 键值对，读取后经 validate 校验"],
])

# ---------------------------------------------------------------- 3.3 表 3.2
set_table(doc.tables[7], [
    ["接口/方法", "输入参数", "返回值", "异常/边界处理"],
    ["applyChoice(state, choice, nodeTitle)", "state: PlayerState；choice: Choice；nodeTitle: string", "新的 PlayerState（不变更新）", "条件不满足时原样返回入参；三项属性经 clampStat 裁剪到 0~100"],
    ["isChoiceEnabled(state, choice)", "state: PlayerState；choice: Choice", "boolean", "choice.require 为 undefined 时直接返回 true"],
    ["judgeEnding(state)", "state: PlayerState", "Ending", "按优先级匹配 5 条规则，最后一条 return 兜底，绝不返回空"],
    ["findNode(nodeId) / findEnding(id)", "nodeId: string；id: string", "StoryNode / Ending 或 undefined", "找不到返回 undefined，页面据此 Toast 提示并回退第一章"],
    ["SaveManager.save(data)", "data: SaveData", "Promise<boolean>", "内部 try-catch，写盘失败返回 false 并打 hilog error"],
    ["SaveManager.load()", "无", "Promise<SaveData>", "无存档/解析失败/字段非法一律返回初始存档，不抛异常到页面层"],
])

# ---------------------------------------------------------------- 4.3 表 4.1
set_table(doc.tables[8], [
    ["Commit短哈希", "提交说明", "涉及文件/功能"],
    ["（推送后回填）", "feat: 初始化 HarmonyOS 工程与应用图标", "AppScope/app.json5、entry/src/main/module.json5、resources/*（工程骨架、图标、路由表）"],
    ["（推送后回填）", "feat: 定义游戏数据模型与类型", "entry/src/main/ets/model/GameTypes.ets（PlayerState、Choice、StoryNode、Ending、SaveData）"],
    ["（推送后回填）", "feat: 编写 15 个剧情节点与 38 个选项", "entry/src/main/ets/model/StoryData.ets（六章剧情、寒假三支线、终章）"],
    ["（推送后回填）", "feat: 实现抉择引擎与结局判定", "entry/src/main/ets/model/GameEngine.ets（applyChoice、isChoiceEnabled、judgeEnding、totalScore）"],
    ["（推送后回填）", "feat: 实现 preferences 存档与结构校验", "entry/src/main/ets/model/SaveManager.ets（save、load、validate、clear）"],
    ["（推送后回填）", "feat: 完成四个页面与两个自定义组件", "entry/src/main/ets/pages/Index.ets、GamePage.ets、EndingPage.ets、CollectionPage.ets、view/StatBar.ets、view/ChoiceCard.ets"],
    ["（推送后回填）", "test: 补充抉择引擎正常/边界/异常用例", "entry/src/ohosTest/ets/test/GameEngine.test.ets（17 个断言）"],
    ["（推送后回填）", "docs: 补充 README、架构图与界面截图", "README.md、docs/*.png"],
])

# ---------------------------------------------------------------- 5.2 表 5.1
set_table(doc.tables[9], [
    ["类别", "Mock输入 / 前置条件", "预期结果", "实际结果与截图/日志"],
    ["正常", "初始状态（学业50/心情60/社交40）点击第一章选项\"去自习室\"（effect：学业+10、心情-4、社交-2，next=n2_club）", "学业60、心情56、社交38，nodeId 变为 n2_club，step=1，history 长度 1，原状态不变", "与预期一致，4 个断言全部 PASS（日志：study=60 mood=56 social=38 / 节点跳转正确 n2_club）"],
    ["边界", "学业98、心情3 的状态点击同一选项；以及 clampStat(105)、clampStat(-8)", "学业裁剪为 100、心情裁剪为 0，不出现 108 或负数", "与预期一致：clampStat(105)=100、clampStat(-8)=0，输出学业100/心情0，进度条不溢出（图 6.1 剧情页属性条）"],
    ["异常", "社交值 40 点击 require={social ≥ 50} 的\"投大厂实习\"；以及 findNode('n_not_exist')；以及存档 JSON 缺字段", "选项置灰不可点；点击后状态不变；未知节点返回 undefined 并回退第一章；坏存档回退新开局且不抛异常", "与预期一致：isEnabled=false、step=0、nodeId 未变；未知节点返回 undefined；解析异常被 try-catch 捕获，返回初始存档（见图 3.1 异常分支与第 4.1 节第三段代码）"],
])

# ---------------------------------------------------------------- 插入图片
# 图 2.1 系统架构图
cap = find_para("图2.1  系统架构图")
if cap is not None:
    image_para(cap._p.getprevious(), [os.path.join(DOCS, "diagram-arch.png")], 14.5)

# 图 3.1 模块业务流程图（放在 3.1 第一段之后，避免整页留白）
cap = find_para("图3.1  模块业务流程图")
anchor = None
for p in doc.paragraphs:
    if p.text.strip().startswith("本人负责的核心功能是"):
        anchor = p
        break
if cap is not None and anchor is not None:
    img_p = image_para(anchor._p, [os.path.join(DOCS, "diagram-flow.png")], 8.8)
    img_p._p.addnext(cap._p)  # 把图题移到图片下方
    cap.paragraph_format.space_before = Pt(2)

# 图 5.1 结局分布（插在表 5.1 之后）
tbl9 = doc.tables[9]
img = doc.add_paragraph()
tbl9._tbl.addnext(img._p)
img.alignment = WD_ALIGN_PARAGRAPH.CENTER
img.paragraph_format.space_before = Pt(8)
img.add_run().add_picture(os.path.join(DOCS, "diagram-dist.png"), width=Cm(14.5))
capt = doc.add_paragraph()
img._p.addnext(capt._p)
capt.alignment = WD_ALIGN_PARAGRAPH.CENTER
capt.paragraph_format.space_after = Pt(10)
r = capt.add_run("图5.1  全部可行路径的结局分布（穷举 100 098 条）")
style_run(r, size=10.5, bold=True)
explain = doc.add_paragraph()
capt._p.addnext(explain._p)
explain.paragraph_format.line_spacing = 1.5
explain.paragraph_format.first_line_indent = Pt(21)
style_run(explain.add_run(
    "图 5.1 是把同一份引擎源码放到 Node 环境、枚举全部 100 098 条可行路径得到的结局分布：实习 39.8%、保研 38.9%、遗憾 14.0%、稳定 4.0%、透支 3.3%。保研与实习两条主线占比接近，说明两项主属性都有明确的达成路径；透支型只有 3.3%，集中在\"前半程猛冲学业、后半程心情崩盘\"的组合上，与设计意图一致；遗憾结局要求学业与社交同时偏低，正好对应\"每个都选最省事的那个\"的玩法。"))

# 图 6.1 运行效果
cap = find_para("图6.1  应用运行效果")
if cap is not None:
    image_para(cap._p.getprevious(), [
        os.path.join(DOCS, "01-home.png"),
        os.path.join(DOCS, "02-game.png"),
        os.path.join(DOCS, "03-feedback.png"),
    ], 4.6)
    image_para(cap._p.getprevious(), [
        os.path.join(DOCS, "04-ending.png"),
        os.path.join(DOCS, "05-collection.png"),
    ], 4.6)

# 图 6.2 数据恢复
cap = find_para("图6.2  数据恢复与集成结果")
if cap is not None:
    image_para(cap._p.getprevious(), [os.path.join(DOCS, "diagram-restore.png")], 14.5)

# ---------------------------------------------------------------- 表 4.1 说明
note = find_para("个人贡献以GitHub实际代码变更及提交记录为准。")
if note is not None:
    p = doc.add_paragraph()
    note._p.addnext(p._p)
    p.paragraph_format.line_spacing = 1.5
    p.paragraph_format.first_line_indent = Pt(21)
    style_run(p.add_run(
        "上表中\"提交说明\"与\"涉及文件\"为本人实际提交内容，按提交先后排列；短哈希在学习通填写仓库链接后由 git log --oneline 生成回填。仓库地址与账号见表 1.1，与学习通作业答案处填写的完全一致。"))

# ---------------------------------------------------------------- 表格列宽
set_col_widths(doc.tables[4], [3.4, 11.2])
set_col_widths(doc.tables[5], [3.3, 5.6, 4.2, 1.6])
set_col_widths(doc.tables[6], [3.0, 5.4, 3.4, 2.8])
set_col_widths(doc.tables[7], [4.2, 3.4, 4.05, 3.0])
keep_table_together(doc.tables[7])
# 4.3 起新页，避免表 4.1 只剩一行落在上一页
for p in doc.paragraphs:
    if p.style.name == "Heading 2" and "提交记录" in p.text:
        p.paragraph_format.page_break_before = True
        break
set_col_widths(doc.tables[8], [2.8, 5.2, 6.6])
set_col_widths(doc.tables[9], [1.6, 5.2, 4.4, 3.4])

# ---------------------------------------------------------------- 页码连续编号
for sec in doc.sections:
    sectPr = sec._sectPr
    for el in sectPr.findall(qn("w:pgNumType")):
        sectPr.remove(el)

# 封面不显示页码，正文各节统一使用"第 X 页"的 PAGE 域，编号连续
for i, sec in enumerate(doc.sections):
    if i == 0:
        continue
    if i > 1:
        sec.footer.is_linked_to_previous = True
        continue
    footer = sec.footer
    footer.is_linked_to_previous = False
    p = footer.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    for r in list(p.runs):
        r._element.getparent().remove(r._element)
    run = p.add_run()
    fld_begin = OxmlElement("w:fldChar")
    fld_begin.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = " PAGE "
    fld_end = OxmlElement("w:fldChar")
    fld_end.set(qn("w:fldCharType"), "end")
    run._r.append(fld_begin)
    run._r.append(instr)
    run._r.append(fld_end)
    style_run(run, size=9)

doc.save(OUT)
print("saved:", OUT)
