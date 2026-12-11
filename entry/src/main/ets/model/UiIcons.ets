/**
 * 通用 UI 图标资源（24 × 24 viewBox 的 SVG）。
 *
 * 与 TabIcons / MineIcons 同一套做法：Image 加载 SVG，viewBox 由组件宽高等比映射；
 * 同名资源在 dark/media 下另有一份，深浅色模式由系统自动匹配。
 */

/** 心形（空心描边，未收藏态） */
export const ICON_HEART: Resource = $r('app.media.ic_heart');
/** 心形（实心，已收藏态） */
export const ICON_HEART_FILL: Resource = $r('app.media.ic_heart_fill');
/** 返回箭头（向左） */
export const ICON_BACK: Resource = $r('app.media.ic_back');
/** 放大镜（搜索） */
export const ICON_SEARCH: Resource = $r('app.media.ic_search');
/** 铃铛（通知） */
export const ICON_BELL: Resource = $r('app.media.ic_bell');
/** 购物袋（购物车入口） */
export const ICON_BAG: Resource = $r('app.media.ic_bag');
/** 定位 pin */
export const ICON_LOCATION: Resource = $r('app.media.ic_location');
/** 时钟 */
export const ICON_CLOCK: Resource = $r('app.media.ic_clock');
