/**
 * 游戏基础数据模型
 * 路径：entry/src/main/ets/model/GameTypes.ets
 * 说明：所有界面与引擎共用的类型定义，保持纯数据、无UI依赖，便于单元测试（Mock）。
 */

/** 三围属性变化量，可为负值 */
export interface Effect {
  study: number;   // 学业值
  mood: number;    // 心情值
  social: number;  // 社交值
}

/** 选项的前置条件，未满足时选项置灰并给出锁提示 */
export interface Condition {
  key: string;     // 'study' | 'mood' | 'social'
  min: number;     // 最低要求
}

/** 一次抉择 */
export interface Choice {
  id: string;
  text: string;       // 选项文案
  tip: string;        // 选项占位说明（价值取向）
  effect: Effect;
  next: string;       // 跳转到的下一节点 id
  result: string;     // 选择后的即时反馈文案
  require?: Condition;
}

/** 剧情节点 */
export interface StoryNode {
  id: string;
  chapter: string;    // 章节名，用于顶部进度展示
  title: string;
  text: string;
  choices: Choice[];
}

/** 玩家状态（存档主体） */
export interface PlayerState {
  study: number;
  mood: number;
  social: number;
  nodeId: string;
  step: number;              // 已做出的抉择次数
  history: HistoryItem[];    // 抉择轨迹
}

/** 一次抉择的历史记录 */
export interface HistoryItem {
  nodeTitle: string;
  choiceText: string;
  effectText: string;
}

/** 结局定义 */
export interface Ending {
  id: string;
  name: string;
  level: string;      // 结局评级：S/A/B/C
  summary: string;
  comment: string;    // 生涯点评
  advice: string;     // 给玩家的建议
  color: string;      // 结局主题色
}

/** 存档结构：当前进度 + 已解锁结局 + 总抉择数 */
export interface SaveData {
  state: PlayerState;
  unlocked: string[];
  rounds: number;
}

/** 数值上下限 */
export const STAT_MIN: number = 0;
export const STAT_MAX: number = 100;
export const INITIAL_STUDY: number = 50;
export const INITIAL_MOOD: number = 60;
export const INITIAL_SOCIAL: number = 40;
export const START_NODE: string = 'n1_classroom';