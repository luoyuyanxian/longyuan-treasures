/**
 * 页面顶部的「当前 Tab 指示线」。
 *
 * 说明：自定义 tabBar 里用 AppStorage/@State 控制高亮在部分环境不可靠，
 * 这里改用「横线放进 TabContent 顶部」的方案——哪个页面显示，它顶上的横线就在，
 * 高亮天然跟随页面，不依赖 tabBar 的状态刷新。
 * 线的宽度用 25% 让它在视觉上居中于 tab 项上方（4 个 tab 等宽）。
 */
@Component
export struct TabIndicator {
  build() {
    Row() {
      Row()
        .width('25%')
        .height(3)
        .borderRadius(2)
        .backgroundColor($r('app.color.tab_indicator'))
    }
    .width('100%')
    .height(3)
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.bg_card'))
  }
}
