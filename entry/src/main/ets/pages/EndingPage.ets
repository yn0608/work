/**
 * 结局结算页
 * 路径：entry/src/main/ets/pages/EndingPage.ets
 */
import { router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';
import { Ending, HistoryItem, PlayerState } from '../model/GameTypes';
import { ENDINGS, findEnding, judgeEnding, totalScore } from '../model/GameEngine';
import { StatBar } from '../view/StatBar';

@Entry
@Component
struct EndingPage {
  @State state: PlayerState = { study: 0, mood: 0, social: 0, nodeId: 'END', step: 0, history: [] };
  @State ending: Ending = ENDINGS[4];
  @State score: number = 0;

  aboutToAppear(): void {
    const st: PlayerState | undefined = AppStorage.get<PlayerState>('lastState');
    if (st !== undefined && st !== null) {
      this.state = st;
      const id: string | undefined = AppStorage.get<string>('lastEndingId');
      const e: Ending | undefined = id === undefined ? undefined : findEnding(id);
      this.ending = e === undefined ? judgeEnding(st) : e;
      this.score = totalScore(st);
    }
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          // 结局徽章
          Column() {
            Text(this.ending.level)
              .fontSize(34)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Text('结局等级')
              .fontSize(10)
              .fontColor('#FFFFFFB3')
              .margin({ top: 2 })
          }
          .width(88)
          .height(88)
          .justifyContent(FlexAlign.Center)
          .borderRadius(44)
          .backgroundColor(this.ending.color)
          .margin({ top: 40 })

          Text(this.ending.name)
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
            .margin({ top: 18 })

          Text(`${this.state.step} 次抉择 · 综合评分 ${this.score}`)
            .fontSize(12)
            .fontColor(Theme.TEXT_SUB)
            .margin({ top: 6 })

          // 结局正文
          Text(this.ending.summary)
            .fontSize(14)
            .lineHeight(24)
            .fontColor('#40485A')
            .padding(18)
            .width('100%')
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ top: 20 })

          // 最终属性
          Column({ space: 8 }) {
            Text('四年后的你')
              .fontSize(12)
              .fontColor(Theme.TEXT_SUB)
              .width('100%')
              .margin({ bottom: 2 })
            StatBar({ label: '学业', value: this.state.study, accent: Theme.STUDY })
            StatBar({ label: '心情', value: this.state.mood, accent: Theme.MOOD })
            StatBar({ label: '社交', value: this.state.social, accent: Theme.SOCIAL })
            Text(this.ending.comment)
              .fontSize(11)
              .fontColor(Theme.TEXT_SUB)
              .width('100%')
              .margin({ top: 6 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12 })

          // 点评
          Text(this.ending.advice)
            .fontSize(13)
            .lineHeight(22)
            .fontColor(this.ending.color)
            .padding(16)
            .width('100%')
            .backgroundColor('#F5F8FF')
            .borderRadius(14)
            .margin({ top: 12 })

          // 抉择轨迹
          Column() {
            Text('我的抉择轨迹')
              .fontSize(12)
              .fontColor(Theme.TEXT_SUB)
              .width('100%')
            ForEach(this.state.history, (item: HistoryItem, index: number) => {
              Row() {
                Text(`${index + 1}`)
                  .fontSize(10)
                  .fontColor('#FFFFFF')
                  .width(18)
                  .height(18)
                  .textAlign(TextAlign.Center)
                  .backgroundColor(Theme.PRIMARY)
                  .borderRadius(9)
                Column() {
                  Text(item.choiceText)
                    .fontSize(12)
                    .fontColor(Theme.TEXT_MAIN)
                  Text(item.effectText)
                    .fontSize(10)
                    .fontColor(Theme.TEXT_SUB)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 10 })
              }
              .width('100%')
              .margin({ top: 10 })
            }, (item: HistoryItem, index: number) => `${index}`)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      Row({ space: 12 }) {
        Button('再来一次')
          .layoutWeight(1)
          .height(46)
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor(Theme.PRIMARY)
          .borderRadius(23)
          .onClick(() => {
            router.replaceUrl({ url: 'pages/GamePage', params: { mode: 'new' } });
          })
        Button('返回首页')
          .layoutWeight(1)
          .height(46)
          .fontSize(15)
          .fontColor(Theme.TEXT_MAIN)
          .backgroundColor('#FFFFFF')
          .borderRadius(23)
          .border({ width: 1, color: '#EBEEF5' })
          .onClick(() => {
            router.replaceUrl({ url: 'pages/Index' });
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 20, top: 10 })
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 180,
      colors: [[Theme.BG_TOP, 0], ['#FFFDFB', 1]]
    })
  }
}


