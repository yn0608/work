/**
 * 存档管理（数据持久化）
 * 路径：entry/src/main/ets/model/SaveManager.ets
 * 说明：基于 @kit.ArkData 的 preferences 实现轻量键值持久化，
 *      存档以 JSON 字符串写入，读取时做结构校验，损坏则回退到新开局。
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { HistoryItem, PlayerState, SaveData, START_NODE } from './GameTypes';
import { createInitialState } from './GameEngine';

const DOMAIN: number = 0x0001;
const TAG: string = 'QingChunSave';
const STORE_NAME: string = 'qingchun_store';
const KEY_SAVE: string = 'save_data';

export class SaveManager {
  private static store: preferences.Preferences | null = null;

  /** 在 EntryAbility.onCreate 中调用一次 */
  static async init(context: common.Context): Promise<void> {
    if (SaveManager.store !== null) {
      return;
    }
    const options: preferences.Options = { name: STORE_NAME };
    SaveManager.store = await preferences.getPreferences(context, options);
  }

  /** 写入存档，返回是否成功 */
  static async save(data: SaveData): Promise<boolean> {
    const store = SaveManager.store;
    if (store === null) {
      hilog.error(DOMAIN, TAG, 'save failed: store not initialized');
      return false;
    }
    try {
      const raw: string = JSON.stringify(data);
      await store.put(KEY_SAVE, raw);
      await store.flush();
      hilog.info(DOMAIN, TAG, 'save ok, choices=%{public}d', data.state.step);
      return true;
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'save error: %{public}s', JSON.stringify(err));
      return false;
    }
  }

  /** 读取存档；没有存档或存档损坏时返回全新存档 */
  static async load(): Promise<SaveData> {
    const store = SaveManager.store;
    const fresh: SaveData = { state: createInitialState(), unlocked: [], rounds: 0 };
    if (store === null) {
      return fresh;
    }
    try {
      const raw: string = await store.get(KEY_SAVE, '') as string;
      if (raw.length === 0) {
        return fresh;
      }
      const parsed = JSON.parse(raw) as SaveData;
      const checked: SaveData | null = SaveManager.validate(parsed);
      if (checked === null) {
        hilog.warn(DOMAIN, TAG, 'save data invalid, reset to new game');
        return fresh;
      }
      return checked;
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'load error: %{public}s', JSON.stringify(err));
      return fresh;
    }
  }

  /** 清空存档（重新开始时使用） */
  static async clear(): Promise<void> {
    const store = SaveManager.store;
    if (store === null) {
      return;
    }
    await store.delete(KEY_SAVE);
    await store.flush();
  }

  /** 结构校验：字段缺失、类型不对、数值越界都视为无效存档 */
  private static validate(data: SaveData | null): SaveData | null {
    if (data === null || data === undefined) {
      return null;
    }
    const st: PlayerState = data.state;
    if (st === null || st === undefined) {
      return null;
    }
    const nums: number[] = [st.study, st.mood, st.social, st.step];
    for (let i = 0; i < nums.length; i++) {
      if (typeof nums[i] !== 'number' || Number.isNaN(nums[i])) {
        return null;
      }
    }
    if (st.study < 0 || st.study > 100 || st.mood < 0 || st.mood > 100 || st.social < 0 || st.social > 100) {
      return null;
    }
    if (typeof st.nodeId !== 'string' || st.nodeId.length === 0) {
      return null;
    }
    let history: HistoryItem[] = st.history;
    if (history === null || history === undefined) {
      history = [];
    }
    const result: SaveData = {
      state: {
        study: st.study, mood: st.mood, social: st.social,
        nodeId: st.nodeId === '' ? START_NODE : st.nodeId,
        step: st.step, history: history
      },
      unlocked: data.unlocked === undefined || data.unlocked === null ? [] : data.unlocked,
      rounds: data.rounds === undefined || data.rounds === null ? 0 : data.rounds
    };
    return result;
  }
}