/**
 * 状态条组件
 * 路径：entry/src/main/ets/view/StatBar.ets
 * 说明：自定义组件，用 @Prop 接收父组件传入的属性值，数值变化驱动进度条宽度重绘。
 */
import { Theme } from '../common/Theme';

@Component
export struct StatBar {
  @Prop label: string = '';
  @Prop value: number = 0;
  @Prop accent: string = Theme.PRIMARY;

  build() {
    Row() {
      Text(this.label)
        .fontSize(11)
        .fontColor(Theme.TEXT_SUB)
        .width(34)

      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(6)
          .borderRadius(3)
          .backgroundColor('#EDEFF3')
        Row()
          .width(`${this.value}%`)
          .height(6)
          .borderRadius(3)
          .backgroundColor(this.accent)
          .animation({ duration: 260, curve: Curve.EaseOut })
      }
      .layoutWeight(1)
      .height(6)

      Text(`${this.value}`)
        .fontSize(11)
        .fontColor(this.accent)
        .fontWeight(FontWeight.Medium)
        .width(28)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .height(16)
  }
}