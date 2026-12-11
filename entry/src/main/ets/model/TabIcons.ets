/**
 * 底部 Tab 线性图标资源（24 × 24 viewBox 的 SVG）
 *
 * 用 Image 加载 SVG 资源而不是 Shape + Path：Path.commands 的单位是 px，
 * 与组件 width/height 的 vp 基准不同，在不同屏幕密度下会被缩小；
 * SVG 的 viewBox 是纯虚拟坐标，由 Image 的 width/height 等比映射，尺寸稳定。
 * 同名资源在 dark/media 下另有一份，深浅色模式由系统自动匹配。
 */

/** 首页：房子外轮廓 + 中间的门 */
export const TAB_ICON_HOME: Resource = $r('app.media.tab_home');

/** 景点：两座山峰，中间带一个 V 形凹口 */
export const TAB_ICON_SCENIC: Resource = $r('app.media.tab_scenic');

/** 特产：购物袋外框 + 顶部袋口 + 袋身里的 U 形弧 */
export const TAB_ICON_GOODS: Resource = $r('app.media.tab_goods');

/** 我的：圆形头像 + 半圆肩线 */
export const TAB_ICON_MINE: Resource = $r('app.media.tab_mine');
