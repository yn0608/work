/**
 * 首页
 * 路径：entry/src/main/ets/pages/Index.ets
 */
import { router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';
import { SaveData } from '../model/GameTypes';
import { SaveManager } from '../model/SaveManager';
import { ENDINGS } from '../model/GameEngine';

@Entry
@Component
struct Index {
  @State hasSave: boolean = false;
  @State unlockedCount: number = 0;
  @State rounds: number = 0;
  @State lastChapter: string = '';

  aboutToAppear(): void {
    SaveManager.load().then((data: SaveData) => {
      this.hasSave = data.state.step > 0 && data.state.nodeId !== 'END';
      this.unlockedCount = data.unlocked.length;
      this.rounds = data.rounds;
      this.lastChapter = data.state.step > 0 ? `第 ${data.state.step} 次抉择之后` : '';
    });
  }

  build() {
    Column() {
      // 顶部标题区
      Column() {
        Row() {
          Text('青春')
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1D2129')
          Text('抉择')
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.PRIMARY)
        }
        Text('四年时间，每一次选择都在改写结局')
          .fontSize(13)
          .fontColor(Theme.TEXT_SUB)
          .margin({ top: 10 })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding({ left: 28, right: 28, top: 72 })

      // 数据卡片
      Row() {
        Column() {
          Text(`${this.unlockedCount}/${ENDINGS.length}`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.PRIMARY)
          Text('结局收集')
            .fontSize(11)
            .fontColor(Theme.TEXT_SUB)
            .margin({ top: 4 })
        }
        .layoutWeight(1)

        Divider().vertical(true).height(28).color('#EDEFF3')

        Column() {
          Text(`${this.rounds}`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.ACCENT)
          Text('通关次数')
            .fontSize(11)
            .fontColor(Theme.TEXT_SUB)
            .margin({ top: 4 })
        }
        .layoutWeight(1)
      }
      .width('100%')
      .padding(18)
      .margin({ top: 28, left: 28, right: 28 })
      .backgroundColor('#FFFFFF')
      .borderRadius(18)
      .shadow({ radius: 24, color: '#1A3B6EF6', offsetY: 8 })

      Blank()

      // 操作区
      Column({ space: 12 }) {
        Button(this.hasSave ? '继续我的四年' : '开始新的四年')
          .width('100%')
          .height(50)
          .fontSize(16)
          .fontColor('#FFFFFF')
          .backgroundColor(Theme.PRIMARY)
          .borderRadius(25)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/GamePage',
              params: { mode: this.hasSave ? 'continue' : 'new' }
            });
          })

        Text(this.hasSave ? this.lastChapter : '从大一的第一个晚上开始')
          .fontSize(11)
          .fontColor(Theme.TEXT_SUB)

        Row({ space: 12 }) {
          Button('重新开始')
            .layoutWeight(1)
            .height(44)
            .fontSize(14)
            .fontColor(Theme.PRIMARY)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .border({ width: 1, color: '#DCE4F7' })
            .onClick(() => {
              SaveManager.clear();
              this.hasSave = false;
              this.lastChapter = '';
              router.pushUrl({ url: 'pages/GamePage', params: { mode: 'new' } });
            })

          Button('结局图鉴')
            .layoutWeight(1)
            .height(44)
            .fontSize(14)
            .fontColor(Theme.TEXT_MAIN)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .border({ width: 1, color: '#EBEEF5' })
            .onClick(() => {
              router.pushUrl({ url: 'pages/CollectionPage' });
            })
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .width('100%')
      .padding({ left: 28, right: 28, bottom: 20 })

      Text('《移动应用开发基础》期末大作业 · 杨诺 20240313201')
        .fontSize(10)
        .fontColor('#C0C4CC')
        .margin({ bottom: 18 })
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 165,
      colors: [[Theme.BG_TOP, 0], [Theme.BG_BOTTOM, 1]]
    })
  }
}