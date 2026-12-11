/**
 * 「我的」页及订单状态的线性图标资源（24 × 24 viewBox 的 SVG）。
 *
 * 与 TabIcons 同一套做法：Image 加载 SVG，viewBox 由组件宽高等比映射；
 * 同名资源在 dark/media 下另有一份，深浅色模式由系统自动匹配。
 */

/** 我的收藏：心形 */
export const ICON_FAVORITE: Resource = $r('app.media.mine_favorite');
/** 我的行程：指南针 */
export const ICON_TRIP: Resource = $r('app.media.mine_trip');
/** 门票订单：票券 */
export const ICON_TICKET: Resource = $r('app.media.mine_ticket');
/** 收货地址：定位 */
export const ICON_ADDRESS: Resource = $r('app.media.mine_address');
/** 在线客服：耳机 */
export const ICON_SERVICE: Resource = $r('app.media.mine_service');
/** 帮助与设置：齿轮 */
export const ICON_SETTINGS: Resource = $r('app.media.mine_settings');

/** 订单状态：待付款（银行卡） */
export const ICON_ORDER_UNPAID: Resource = $r('app.media.order_unpaid');
/** 订单状态：待发货（包裹） */
export const ICON_ORDER_UNSHIPPED: Resource = $r('app.media.order_unshipped');
/** 订单状态：待收货（货车） */
export const ICON_ORDER_UNRECEIVED: Resource = $r('app.media.order_unreceived');
/** 订单状态：待评价（气泡） */
export const ICON_ORDER_UNEVALUATED: Resource = $r('app.media.order_unevaluated');

/** 按功能项 key 取图标，未匹配时回退到齿轮 */
export function iconByKey(key: string): Resource {
  if (key === 'favorites') {
    return ICON_FAVORITE;
  } else if (key === 'trips') {
    return ICON_TRIP;
  } else if (key === 'tickets') {
    return ICON_TICKET;
  } else if (key === 'address') {
    return ICON_ADDRESS;
  } else if (key === 'service') {
    return ICON_SERVICE;
  }
  return ICON_SETTINGS;
}

/** 按订单状态 key 取图标，未匹配时回退到气泡 */
export function orderIconByKey(key: string): Resource {
  if (key === 'unpaid') {
    return ICON_ORDER_UNPAID;
  } else if (key === 'unshipped') {
    return ICON_ORDER_UNSHIPPED;
  } else if (key === 'unreceived') {
    return ICON_ORDER_UNRECEIVED;
  }
  return ICON_ORDER_UNEVALUATED;
}
