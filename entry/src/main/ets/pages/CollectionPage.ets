/**
 * 结局图鉴页
 * 路径：entry/src/main/ets/pages/CollectionPage.ets
 * 说明：读取存档中的已解锁结局 id 列表，未解锁的结局以灰态展示。
 */
import { router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';
import { Ending, SaveData } from '../model/GameTypes';
import { ENDINGS } from '../model/GameEngine';
import { SaveManager } from '../model/SaveManager';

@Entry
@Component
struct CollectionPage {
  @State unlocked: string[] = [];
  @State rounds: number = 0;

  aboutToAppear(): void {
    SaveManager.load().then((data: SaveData) => {
      this.unlocked = data.unlocked;
      this.rounds = data.rounds;
    });
  }

  isOpen(id: string): boolean {
    return this.unlocked.indexOf(id) >= 0;
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(26)
          .fontColor(Theme.TEXT_MAIN)
          .width(32)
          .onClick(() => {
            router.back();
          })
        Text('结局图鉴')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.TEXT_MAIN)
        Blank()
        Text(`${this.unlocked.length} / ${ENDINGS.length}`)
          .fontSize(12)
          .fontColor(Theme.PRIMARY)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16, bottom: 10 })

      Text(`四年里你走过了 ${this.unlocked.length} 条路，还有 ${ENDINGS.length - this.unlocked.length} 种可能没被遇见。`)
        .fontSize(12)
        .fontColor(Theme.TEXT_SUB)
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 12 })

      List({ space: 12 }) {
        ForEach(ENDINGS, (item: Ending) => {
          ListItem() {
            Row() {
              Column() {
                Text(this.isOpen(item.id) ? item.level : '?')
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
              }
              .width(48)
              .height(48)
              .justifyContent(FlexAlign.Center)
              .borderRadius(12)
              .backgroundColor(this.isOpen(item.id) ? item.color : '#D8DCE3')

              Column() {
                Text(this.isOpen(item.id) ? item.name : '未解锁的结局')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.isOpen(item.id) ? Theme.TEXT_MAIN : Theme.DISABLED)
                Text(this.isOpen(item.id) ? item.comment : '继续你的四年，也许就会遇见它')
                  .fontSize(11)
                  .fontColor(Theme.TEXT_SUB)
                  .margin({ top: 4 })
                  .maxLines(2)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ left: 14 })
            }
            .width('100%')
            .padding(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .opacity(this.isOpen(item.id) ? 1 : 0.75)
          }
        }, (item: Ending) => item.id)
      }
      .layoutWeight(1)
      .padding({ left: 20, right: 20 })
      .scrollBar(BarState.Off)

      Button('回到首页')
        .width('100%')
        .height(46)
        .fontSize(15)
        .fontColor(Theme.PRIMARY)
        .backgroundColor('#FFFFFF')
        .borderRadius(23)
        .border({ width: 1, color: '#DCE4F7' })
        .margin({ left: 20, right: 20, top: 10, bottom: 20 })
        .onClick(() => {
          router.replaceUrl({ url: 'pages/Index' });
        })
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 180,
      colors: [[Theme.BG_TOP, 0], ['#FDF9F6', 1]]
    })
  }
}