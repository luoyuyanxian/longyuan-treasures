/**
 * 陇原风物 - 数据契约层
 * 字段按 Pixso 设计稿 8 个页面逐页抽取，后续后端接口按同一结构返回即可。
 * 说明：设计稿中同名商品在「特产商城」与「商品详情」页价格不同（不同规格/店铺），
 * 本层按原稿分别保留，等产品侧统一规格体系后再收敛。
 */

export interface ScenicItem {
  id: string;
  name: string;
  city: string;
  summary: string;
  tag: string;
  level: string;
  location: string;
  openTime: string;
  ticketPrice: number;
  ticketNote: string;
  tips: string[];
  intro: string;
  imageLabel: string;
  tone: string;
  imageUrl: string; // 实景图 URL；为空时页面回落「色块 + imageLabel」占位
}

export interface GoodsItem {
  id: string;
  name: string;
  origin: string;
  price: number;
  unit: string;
  spec: string;
  shopName: string;
  category: string;
  imageLabel: string;
  tone: string;
  imageUrl: string; // 商品图 URL；为空时页面回落「色块 + imageLabel」占位
}

export interface CartItem {
  id: string;
  goodsId: string;
  name: string;
  spec: string;
  price: number;
  count: number;
  selected: boolean;
  valid: boolean;
  shopName: string;
  tone: string;
}

export interface ShopGroup {
  shopId: string;
  shopName: string;
  promotion: string;
  items: CartItem[];
}

export interface OrderLine {
  name: string;
  spec: string;
  price: number;
  count: number;
}

export interface OrderInfo {
  orderId: string;
  status: string;
  paidAmount: number;
  goodsAmount: number;
  freight: number;
  couponAmount: number;
  receiverName: string;
  receiverPhone: string;
  receiverAddress: string;
  logistics: string;
  estimateShip: string;
  lines: OrderLine[];
  createdAt: string;
  payMethod: string;
  note: string;
  orderType: string; // 'goods' | 'ticket'，订单详情页据此切换文案与信息卡
  visitDate: string; // 门票订单的游玩日期，商品订单为空串
}

export interface UserInfo {
  nickname: string;
  level: string;
  levelLabel: string;
  slogan: string;
  favorites: number;
  footprints: number;
  coupons: number;
}

export interface PromoRule {
  threshold: number;
  discount: number;
  label: string;
}

export interface TabItem {
  index: number;
  name: string;
  icon: Resource; // 24×24 SVG 图标资源，由 tabBarBuilder 交给 Image 显示
}

export interface MineFunctionItem {
  key: string;
  title: string;
}

export interface OrderStatusItem {
  key: string;
  title: string;
}

/** 收银台跳转参数：区分「购物车结算」与「商品详情立即购买」，接收处用 as 断言解析 */
export interface CheckoutParam {
  source: string; // 'cart' | 'buyNow'
  goodsId: string; // buyNow 时的商品 id
  spec: string; // buyNow 时选中的规格
  count: number; // buyNow 时的数量
}

/** 收银台展示与结算共用的一行商品 */
export interface CheckoutLine {
  name: string;
  spec: string;
  price: number;
  count: number;
  shopName: string;
  tone: string;
}

/** 支付方式选项 */
export interface PayMethodItem {
  key: string;
  name: string;
  desc: string;
}

/** 订单列表页跳转参数：指定初始选中的状态标签 */
export interface OrderListParam {
  tabKey: string; // 'all' | ORDER_STATUSES 的 key | 'ticket'
}

/** 门票下单页跳转参数：由景点详情的「预订门票」按钮传入 */
export interface TicketOrderParam {
  scenicId: string;
}

/** 票种选项：价格由页面按景点 ticketPrice 动态生成，避免与景点数据脱节 */
export interface TicketTypeItem {
  key: string;
  name: string;
  desc: string;
  price: number;
}

/** 门票页确认后的提交数据，作为 repository 生成订单的入参 */
export interface TicketSubmitParam {
  scenicName: string;
  location: string;
  ticketName: string;
  ticketPrice: number;
  count: number;
  visitDate: string;
  payMethod: string;
  contactName: string;
  contactPhone: string; // 已脱敏，仅用于展示
  note: string;
}

/**
 * 「我的」页功能项落地页的统一跳转参数。
 * 5 个入口共用一张 MineInfoPage，用 key 区分内容，避免为设计稿未给出的页面各建一页。
 */
export interface MineInfoParam {
  key: string; // 'favorites' | 'trips' | 'address' | 'service' | 'settings'
}

/** 收货地址（演示环境只有一条默认地址，取自设计稿订单详情） */
export interface AddressItem {
  name: string;
  phone: string;
  detail: string;
  tag: string;
}

/** 在线客服常见问题 */
export interface FaqItem {
  question: string;
  answer: string;
}
