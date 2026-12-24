/**
 * 抉择引擎
 * 路径：entry/src/main/ets/model/GameEngine.ets
 * 说明：本模块不依赖任何 ArkUI / ohos 能力，纯函数式处理数值变化、条件判定与结局结算。
 *      因此可以直接被单元测试（Mock）调用，也便于在 Node 环境下跑用例。
 */
import {
  Choice, Condition, Effect, Ending, HistoryItem, PlayerState,
  INITIAL_MOOD, INITIAL_SOCIAL, INITIAL_STUDY, START_NODE, STAT_MAX, STAT_MIN
} from './GameTypes';

/** 结局配置表：按优先级从上到下匹配，命中即结算 */
export const ENDINGS: Ending[] = [
  {
    id: 'e_baoyan',
    name: '保研上岸',
    level: 'S',
    summary: '你以专业前 5% 的绩点拿到了推免资格，九月去了一千公里外的另一所大学，继续泡在实验室。',
    comment: '学业值 ≥ 85 且心情值 ≥ 55：目标明确，也没有把自己熬坏。',
    advice: '读研只是换了一条更长的跑道，记得把"为什么出发"也写进新学期的计划里。',
    color: '#3B6EF6'
  },
  {
    id: 'e_offer',
    name: '大厂实习转正',
    level: 'A',
    summary: '实习第三个月你转正了，工牌上印着你的名字和"研发工程师"。你的社交圈帮你拿到了内推，也让组里的人都认识了你。',
    comment: '社交值 ≥ 70 且学业值 ≥ 60：会做事，也会让别人知道你能做事。',
    advice: '职场是长跑，前三年多攒"能写进简历的项目"，少攒"陪到深夜的会议"。',
    color: '#F2994A'
  },
  {
    id: 'e_steady',
    name: '稳稳的普通结局',
    level: 'A',
    summary: '你去了一家不算顶尖但很稳定的公司，周末还能打球、还能约朋友。四年里你没拿到最亮的那个结果，但也没丢掉自己。',
    comment: '心情值 ≥ 80 且学业值 ≥ 60：节奏不快，但没有脱轨。',
    advice: '别被别人的进度条影响。你要的如果是"过得好"，那就已经是满分。',
    color: '#27AE60'
  },
  {
    id: 'e_burnout',
    name: '得到了结果，弄丢了自己',
    level: 'B',
    summary: '你确实拿到了想要的那个名额，可毕业照上你的笑很勉强。校医院的复查单还夹在书里，你已经很久没睡够七个小时。',
    comment: '学业值 ≥ 75 但心情值 < 40：赢了表盘，输了身体。',
    advice: '把"休息"也当成一个必须完成的任务来排进日程表。',
    color: '#9B51E0'
  },
  {
    id: 'e_regret',
    name: '遗憾：那张没交的报名表',
    level: 'C',
    summary: '毕业那天你翻出手机，看到大二那条没回的组队消息、大三那张没交的报名表。你并不后悔过完这四年，只是有点想知道，另一条路上会是什么样。',
    comment: '学业值与社交值都偏低：每一个"下次再说"，最后都变成了"算了"。',
    advice: '遗憾不是失败，是提醒。下一次机会来的时候，先答应，再想办法。',
    color: '#828282'
  }
];

/** 创建初始存档 */
export function createInitialState(): PlayerState {
  const state: PlayerState = {
    study: INITIAL_STUDY,
    mood: INITIAL_MOOD,
    social: INITIAL_SOCIAL,
    nodeId: START_NODE,
    step: 0,
    history: []
  };
  return state;
}

/** 数值裁剪到 [0, 100] */
export function clampStat(value: number): number {
  if (value < STAT_MIN) {
    return STAT_MIN;
  }
  if (value > STAT_MAX) {
    return STAT_MAX;
  }
  return value;
}

/** 读取某一维属性 */
export function getStat(state: PlayerState, key: string): number {
  if (key === 'study') {
    return state.study;
  }
  if (key === 'mood') {
    return state.mood;
  }
  if (key === 'social') {
    return state.social;
  }
  return 0;
}

/** 选项是否可选（前置条件判定） */
export function isChoiceEnabled(state: PlayerState, choice: Choice): boolean {
  const cond: Condition | undefined = choice.require;
  if (cond === undefined) {
    return true;
  }
  return getStat(state, cond.key) >= cond.min;
}

/** 选项被锁时的提示文案 */
export function lockTip(choice: Choice): string {
  const cond: Condition | undefined = choice.require;
  if (cond === undefined) {
    return '';
  }
  const name: string = cond.key === 'study' ? '学业值' : (cond.key === 'mood' ? '心情值' : '社交值');
  return `${name}需 ≥ ${cond.min} 才能选择`;
}

/** 把属性变化格式化成可读文本，如"学业 +10  心情 -4" */
export function formatEffect(effect: Effect): string {
  const parts: string[] = [];
  if (effect.study !== 0) {
    parts.push(`学业 ${effect.study > 0 ? '+' : ''}${effect.study}`);
  }
  if (effect.mood !== 0) {
    parts.push(`心情 ${effect.mood > 0 ? '+' : ''}${effect.mood}`);
  }
  if (effect.social !== 0) {
    parts.push(`社交 ${effect.social > 0 ? '+' : ''}${effect.social}`);
  }
  return parts.join('   ');
}

/**
 * 执行一次抉择：返回新的状态对象（不改动入参，保证可回溯）
 * 若选项被锁，则原样返回旧状态。
 */
export function applyChoice(state: PlayerState, choice: Choice, nodeTitle: string): PlayerState {
  if (!isChoiceEnabled(state, choice)) {
    return state;
  }
  const item: HistoryItem = {
    nodeTitle: nodeTitle,
    choiceText: choice.text,
    effectText: formatEffect(choice.effect)
  };
  const history: HistoryItem[] = state.history.slice();
  history.push(item);
  const nextState: PlayerState = {
    study: clampStat(state.study + choice.effect.study),
    mood: clampStat(state.mood + choice.effect.mood),
    social: clampStat(state.social + choice.effect.social),
    nodeId: choice.next,
    step: state.step + 1,
    history: history
  };
  return nextState;
}

/** 综合评分：学业 50% + 社交 30% + 心情 20%，用于结局页展示 */
export function totalScore(state: PlayerState): number {
  return Math.round(state.study * 0.5 + state.social * 0.3 + state.mood * 0.2);
}

/** 结局结算：按配置表顺序匹配第一条满足条件的结局 */
export function judgeEnding(state: PlayerState): Ending {
  if (state.study >= 85 && state.mood >= 55) {
    return ENDINGS[0];
  }
  if (state.social >= 70 && state.study >= 60) {
    return ENDINGS[1];
  }
  if (state.mood >= 80 && state.study >= 60) {
    return ENDINGS[2];
  }
  if (state.study >= 75 && state.mood < 40) {
    return ENDINGS[3];
  }
  return ENDINGS[4];
}

/** 按 id 取结局，供图鉴页使用 */
export function findEnding(endingId: string): Ending | undefined {
  for (let i = 0; i < ENDINGS.length; i++) {
    if (ENDINGS[i].id === endingId) {
      return ENDINGS[i];
    }
  }
  return undefined;
}