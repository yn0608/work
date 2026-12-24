/**
 * 选项卡片组件
 * 路径：entry/src/main/ets/view/ChoiceCard.ets
 * 说明：选项的点击事件通过回调函数上抛给页面，组件本身不持有业务状态。
 */
import { Theme } from '../common/Theme';

@Component
export struct ChoiceCard {
  @Prop text: string = '';
  @Prop tip: string = '';
  @Prop effectText: string = '';
  @Prop enabled: boolean = true;
  @Prop lockText: string = '';
  onSelect: () => void = () => {};

  build() {
    Column() {
      Row() {
        Text(this.text)
          .fontSize(15)
          .fontColor(this.enabled ? Theme.TEXT_MAIN : Theme.DISABLED)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .maxLines(2)
        Text('›')
          .fontSize(18)
          .fontColor(this.enabled ? Theme.PRIMARY : Theme.DISABLED)
      }
      .width('100%')

      Row() {
        Text(this.tip)
          .fontSize(11)
          .fontColor(Theme.TEXT_SUB)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor('#F2F4F8')
          .borderRadius(4)
        Text(this.effectText)
          .fontSize(11)
          .fontColor(this.enabled ? Theme.ACCENT : Theme.DISABLED)
          .margin({ left: 8 })
        Blank()
        if (!this.enabled) {
          Text(this.lockText)
            .fontSize(11)
            .fontColor(Theme.DISABLED)
        }
      }
      .width('100%')
      .margin({ top: 8 })
    }
    .width('100%')
    .padding(14)
    .borderRadius(14)
    .backgroundColor(this.enabled ? Theme.CARD : '#F7F8FA')
    .border({ width: 1, color: this.enabled ? '#EBEEF5' : '#F2F3F5' })
    .onClick(() => {
      if (this.enabled) {
        this.onSelect();
      }
    })
  }
}