/**
 * 剧情与抉择页
 * 路径：entry/src/main/ets/pages/GamePage.ets
 * 说明：页面只负责渲染与事件转发，数值计算全部交给 GameEngine，
 *      每次抉择后立即写入 preferences，退出应用再进来可以续上。
 */
import { router, promptAction } from '@kit.ArkUI';
import { Theme } from '../common/Theme';
import { Choice, PlayerState, SaveData, StoryNode } from '../model/GameTypes';
import { findNode, totalNodes } from '../model/StoryData';
import { applyChoice, createInitialState, isChoiceEnabled, judgeEnding, lockTip } from '../model/GameEngine';
import { SaveManager } from '../model/SaveManager';
import { StatBar } from '../view/StatBar';
import { ChoiceCard } from '../view/ChoiceCard';

@Entry
@Component
struct GamePage {
  @State state: PlayerState = createInitialState();
  @State chapter: string = '';
  @State title: string = '';
  @State storyText: string = '';
  @State choices: Choice[] = [];
  @State feedback: string = '';
  @State feedbackEffect: string = '';
  @State unlocked: string[] = [];
  @State rounds: number = 0;
  private mode: string = 'new';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params !== null && params['mode'] !== undefined) {
      this.mode = params['mode'] as string;
    }
    if (this.mode === 'new') {
      SaveManager.clear().then(() => {
        this.state = createInitialState();
        this.loadNode(this.state.nodeId);
      });
    } else {
      SaveManager.load().then((data: SaveData) => {
        this.state = data.state;
        this.unlocked = data.unlocked;
        this.rounds = data.rounds;
        this.loadNode(data.state.nodeId);
      });
    }
  }

  /** 载入节点内容到界面状态 */
  loadNode(nodeId: string): void {
    const node: StoryNode | undefined = findNode(nodeId);
    if (node === undefined) {
      promptAction.showToast({ message: '剧情数据缺失，已回到第一章' });
      this.loadNode('n1_classroom');
      return;
    }
    this.chapter = node.chapter;
    this.title = node.title;
    this.storyText = node.text;
    this.choices = node.choices;
  }

  /** 选项点击：判定条件 → 结算数值 → 展示反馈 → 持久化 */
  onChoose(choice: Choice): void {
    if (!isChoiceEnabled(this.state, choice)) {
      promptAction.showToast({ message: lockTip(choice) });
      return;
    }
    const prev: PlayerState = this.state;
    const next: PlayerState = applyChoice(prev, choice, this.title);
    this.state = next;
    this.feedback = choice.result;
    this.feedbackEffect = this.deltaText(prev, next);
    const save: SaveData = { state: next, unlocked: this.unlocked, rounds: this.rounds };
    SaveManager.save(save).then((ok: boolean) => {
      if (!ok) {
        promptAction.showToast({ message: '存档写入失败，请检查存储权限' });
      }
    });
  }

  /** 对比前后状态，拼出"学业 +10  心情 -4"文本；被裁剪到边界时给出提示 */
  deltaText(prev: PlayerState, next: PlayerState): string {
    const ds: number = next.study - prev.study;
    const dm: number = next.mood - prev.mood;
    const dc: number = next.social - prev.social;
    const sign = (v: number): string => (v > 0 ? `+${v}` : `${v}`);
    const text: string = `学业 ${sign(ds)}  心情 ${sign(dm)}  社交 ${sign(dc)}`;
    if (next.study === 0 || next.study === 100 || next.mood === 0 || next.mood === 100) {
      return `${text}（已达上下限）`;
    }
    return text;
  }

  /** 反馈卡片上的"继续" */
  onContinue(): void {
    this.feedback = '';
    if (this.state.nodeId === 'END') {
      this.goEnding();
      return;
    }
    this.loadNode(this.state.nodeId);
  }

  /** 进入结局结算 */
  goEnding(): void {
    const endingId: string = judgeEnding(this.state).id;
    const unlocked: string[] = this.unlocked.slice();
    if (unlocked.indexOf(endingId) < 0) {
      unlocked.push(endingId);
    }
    const save: SaveData = { state: this.state, unlocked: unlocked, rounds: this.rounds + 1 };
    SaveManager.save(save);
    AppStorage.setOrCreate<PlayerState>('lastState', this.state);
    AppStorage.setOrCreate<string>('lastEndingId', endingId);
    router.replaceUrl({ url: 'pages/EndingPage' });
  }

  build() {
    Column() {
      // 顶部：返回 + 章节 + 进度
      Row() {
        Text('‹')
          .fontSize(26)
          .fontColor(Theme.TEXT_MAIN)
          .width(32)
          .onClick(() => {
            router.back();
          })
        Column() {
          Text(this.chapter)
            .fontSize(13)
            .fontColor(Theme.TEXT_MAIN)
            .fontWeight(FontWeight.Medium)
          Text(`抉择 ${this.state.step} / ${totalNodes() - 1}`)
            .fontSize(10)
            .fontColor(Theme.TEXT_SUB)
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Blank()
        Text('存档已同步')
          .fontSize(10)
          .fontColor('#27AE60')
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .backgroundColor('#EAF7EF')
          .borderRadius(8)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16 })

      // 属性面板
      Column({ space: 6 }) {
        StatBar({ label: '学业', value: this.state.study, accent: Theme.STUDY })
        StatBar({ label: '心情', value: this.state.mood, accent: Theme.MOOD })
        StatBar({ label: '社交', value: this.state.social, accent: Theme.SOCIAL })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 12 })
      .margin({ left: 20, right: 20, top: 14 })
      .backgroundColor('#FFFFFF')
      .borderRadius(16)

      // 剧情正文
      Scroll() {
        Column() {
          Text(this.title)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
            .width('100%')
          Text(this.storyText)
            .fontSize(15)
            .lineHeight(26)
            .fontColor('#40485A')
            .margin({ top: 14 })
            .width('100%')

          Text('你打算怎么做？')
            .fontSize(12)
            .fontColor(Theme.TEXT_SUB)
            .margin({ top: 22, bottom: 10 })
            .width('100%')

          ForEach(this.choices, (item: Choice) => {
            Column() {
              ChoiceCard({
                text: item.text,
                tip: item.tip,
                effectText: this.effectLabel(item),
                enabled: isChoiceEnabled(this.state, item),
                lockText: lockTip(item),
                onSelect: () => {
                  this.onChoose(item);
                }
              })
            }
            .margin({ bottom: 10 })
          }, (item: Choice) => item.id)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 18, bottom: 24 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // 选择后的即时反馈
      if (this.feedback.length > 0) {
        Column() {
          Row() {
            Text('决定已生效')
              .fontSize(11)
              .fontColor('#FFFFFF')
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor('#FFFFFF33')
              .borderRadius(6)
            Blank()
            Text(this.feedbackEffect)
              .fontSize(11)
              .fontColor('#FFFFFFCC')
          }
          .width('100%')

          Text(this.feedback)
            .fontSize(14)
            .lineHeight(22)
            .fontColor('#FFFFFF')
            .margin({ top: 8 })
            .width('100%')

          Button('继续')
            .width('100%')
            .height(42)
            .fontSize(14)
            .fontColor(Theme.PRIMARY_DEEP)
            .backgroundColor('#FFFFFF')
            .borderRadius(21)
            .margin({ top: 12 })
            .onClick(() => {
              this.onContinue();
            })
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#2F3A4F')
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 180,
      colors: [[Theme.BG_TOP, 0], ['#FBFCFE', 1]]
    })
  }

  /** 选项上的数值提示文案 */
  effectLabel(choice: Choice): string {
    const parts: string[] = [];
    if (choice.effect.study !== 0) {
      parts.push(`学业${choice.effect.study > 0 ? '+' : ''}${choice.effect.study}`);
    }
    if (choice.effect.mood !== 0) {
      parts.push(`心情${choice.effect.mood > 0 ? '+' : ''}${choice.effect.mood}`);
    }
    if (choice.effect.social !== 0) {
      parts.push(`社交${choice.effect.social > 0 ? '+' : ''}${choice.effect.social}`);
    }
    return parts.join(' ');
  }
}