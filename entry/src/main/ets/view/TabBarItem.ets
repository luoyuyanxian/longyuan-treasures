import { TabItem } from '../model/Models';
import { MOCK_TABS } from '../model/MockData';

/**
 * 底部 Tab 单项：26vp 线性图标 + 文字（不放指示线）。
 * 选中高亮已改由「页面顶部的 TabIndicator 横线」承担，
 * 这里只负责图标与文字，避免自定义 tabBar 状态刷新不可靠的问题。
 */
@Component
export struct TabBarItem {
  item: TabItem = MOCK_TABS[0];

  build() {
    Column() {
      // SVG 资源的 viewBox 由 Image 的宽高等比映射，尺寸不受屏幕密度影响
      Image(this.item.icon)
        .width(26)
        .height(26)
        .objectFit(ImageFit.Contain)
        .fillColor($r('app.color.tab_icon'))
      Text(this.item.name)
        .fontSize($r('app.float.font_size_body'))
        .fontColor($r('app.color.text_title'))
        .margin({ top: 4 })
    }
    .width('100%')
    .height(60)
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.bg_card'))
    .border({ width: { top: 0.5 }, color: $r('app.color.divider') })
  }
}
