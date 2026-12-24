/**
 * 应用入口 Ability
 * 路径：entry/src/main/ets/entryability/EntryAbility.ets
 */
import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { SaveManager } from '../model/SaveManager';

const DOMAIN: number = 0x0001;
const TAG: string = 'QingChunAbility';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    // 初始化存档句柄，页面中即可直接读写 preferences
    SaveManager.init(this.context).then(() => {
      hilog.info(DOMAIN, TAG, 'preferences ready');
    });
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err: BusinessError) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'loadContent failed: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, 'loadContent succeeded');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'window stage destroyed');
  }

  onForeground(): void {
  }

  onBackground(): void {
  }
}