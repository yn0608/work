import { describe, it, expect } from '@ohos/hypium';
import { applyChoice, clampStat, createInitialState, isChoiceEnabled, judgeEnding, totalScore } from '../../../main/ets/model/GameEngine';
import { Choice, PlayerState } from '../../../main/ets/model/GameTypes';
import { findNode } from '../../../main/ets/model/StoryData';

const NORMAL: Choice = {
  id: 't1',
  text: '去自习室',
  tip: '测试用例',
  effect: { study: 10, mood: -4, social: -2 },
  next: 'n2_club',
  result: 'ok'
};

const LOCKED: Choice = {
  id: 't2',
  text: '投大厂实习',
  tip: '需要社交值',
  effect: { study: 4, mood: 4, social: 10 },
  next: 'n10_ddl',
  result: 'ok',
  require: { key: 'social', min: 50 }
};

export default function gameEngineTest() {
  describe('GameEngineTest', () => {
    // 正常：初始状态执行一次抉择，数值按配置变化，节点跳转正确
    it('normal_applyChoice', 0, () => {
      const init: PlayerState = createInitialState();
      const next: PlayerState = applyChoice(init, NORMAL, '挂科率 15%');
      expect(next.study).assertEqual(60);
      expect(next.mood).assertEqual(56);
      expect(next.social).assertEqual(38);
      expect(next.nodeId).assertEqual('n2_club');
      expect(next.step).assertEqual(1);
      expect(next.history.length).assertEqual(1);
      // 原状态不被修改，保证可回溯
      expect(init.study).assertEqual(50);
    });

    // 边界：上限 100 / 下限 0 均被裁剪
    it('boundary_clamp', 0, () => {
      expect(clampStat(105)).assertEqual(100);
      expect(clampStat(-8)).assertEqual(0);
      const high: PlayerState = { study: 98, mood: 3, social: 50, nodeId: 'n1_classroom', step: 2, history: [] };
      const after: PlayerState = applyChoice(high, NORMAL, '边界');
      expect(after.study).assertEqual(100);
      expect(after.mood).assertEqual(0);
    });

    // 异常：前置条件不满足时选项不可选，状态保持不变
    it('exception_lockedChoice', 0, () => {
      const state: PlayerState = createInitialState(); // social = 40 < 50
      expect(isChoiceEnabled(state, LOCKED)).assertFalse();
      const after: PlayerState = applyChoice(state, LOCKED, '实习');
      expect(after.step).assertEqual(0);
      expect(after.nodeId).assertEqual('n1_classroom');
    });

    // 异常：不存在的节点返回 undefined，页面据此回退到第一章
    it('exception_missingNode', 0, () => {
      expect(findNode('n_not_exist') === undefined).assertTrue();
      expect(findNode('n1_classroom') !== undefined).assertTrue();
    });

    // 结局判定：学业 90 / 心情 60 → 保研
    it('ending_baoyan', 0, () => {
      const s: PlayerState = { study: 90, mood: 60, social: 40, nodeId: 'END', step: 12, history: [] };
      expect(judgeEnding(s).id).assertEqual('e_baoyan');
      expect(totalScore(s)).assertEqual(69);
    });
  });
}