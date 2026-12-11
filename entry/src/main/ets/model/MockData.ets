import {
  ScenicItem, GoodsItem, ShopGroup, OrderInfo, UserInfo,
  PromoRule, TabItem, MineFunctionItem, OrderStatusItem, PayMethodItem,
  AddressItem, FaqItem
} from './Models';
import {
  TAB_ICON_HOME, TAB_ICON_SCENIC, TAB_ICON_GOODS, TAB_ICON_MINE
} from './TabIcons';

/**
 * 实景图 / 商品图 URL 生成器。
 * 走项目内置的 text_to_image 服务，prompt 用中文描述 + image_size 选 landscape_4_3（横版卡片）。
 * 后续接后端时，把这里换成真实 OSS URL 即可，页面层无感知。
 */
function scenicImage(name: string): string {
  return `https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=${encodeURIComponent(`中国甘肃 ${name} 风景摄影 高清 自然光`)}&image_size=landscape_4_3`;
}

function goodsImage(name: string): string {
  return `https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=${encodeURIComponent(`甘肃特产 ${name} 产品摄影 白底 高清`)}&image_size=square`;
}

/** 首页轮播主推景点（设计稿第 1 页） */
export const HERO_SCENIC: ScenicItem = {
  id: 's_mingsha',
  name: '鸣沙山月牙泉',
  city: '敦煌',
  summary: '大漠孤烟里的千年泉眼',
  tag: '热门',
  level: '5A 级景区',
  location: '甘肃省敦煌市城南 5 公里',
  openTime: '05:30 — 20:30（旺季）',
  ticketPrice: 110,
  ticketNote: '¥110 / 人 · 含景区观光车',
  tips: [
    '傍晚入园光线最好，泉面倒影最清晰。',
    '可选骑骆驼或滑沙，注意防晒补水。',
    '沙区建议租用沙套，避免鞋内进沙。'
  ],
  intro: '月牙泉被鸣沙山环抱，因水面形如一弯新月而得名。泉在流沙之中，历经千年而不被掩埋，与鸣沙山共同构成大漠奇景。景区内还有雷音寺与月泉阁，可顺路登高远眺，看沙丘起伏、泉水如镜。',
  imageLabel: '鸣沙山月牙泉',
  tone: '#D9C7A7',
  imageUrl: scenicImage('鸣沙山月牙泉 敦煌沙漠')
};

/** 首页「热门景点推荐」两条（设计稿第 1 页） */
export const HOME_SCENICS: ScenicItem[] = [
  {
    id: 's_danxia',
    name: '张掖七彩丹霞',
    city: '张掖',
    summary: '赤色山峦层层铺展，日落时分色彩最动人。',
    tag: '热门',
    level: '5A 级景区',
    location: '甘肃省张掖市临泽县',
    openTime: '06:00 — 19:00',
    ticketPrice: 75,
    ticketNote: '¥75 / 人',
    tips: ['日落前 1 小时入园色彩最浓。'],
    intro: '层叠彩丘如霞，日落色最浓。',
    imageLabel: '七彩丹霞',
    tone: '#E4C9B0',
    imageUrl: scenicImage('张掖七彩丹霞 彩色山峦日落')
  },
  {
    id: 's_jiayuguan',
    name: '嘉峪关关城',
    city: '嘉峪关',
    summary: '明长城西端起点，登城远望戈壁苍茫。',
    tag: '人文',
    level: '5A 级景区',
    location: '甘肃省嘉峪关市',
    openTime: '08:30 — 18:00',
    ticketPrice: 110,
    ticketNote: '¥110 / 人',
    tips: ['登城楼可远眺祁连雪山。'],
    intro: '明长城西端起点，戈壁苍茫。',
    imageLabel: '嘉峪关关城',
    tone: '#C4BBA6',
    imageUrl: scenicImage('嘉峪关关城 长城城楼 戈壁')
  }
];

/** 景点列表页 6 处景点（设计稿第 2 页） */
export const MOCK_SCENICS: ScenicItem[] = [
  HERO_SCENIC,
  {
    id: 's_kongtong',
    name: '崆峒山',
    city: '平凉',
    summary: '道源圣地，林海奇峰层叠',
    tag: '',
    level: '5A 级景区',
    location: '甘肃省平凉市崆峒区',
    openTime: '07:00 — 18:00',
    ticketPrice: 120,
    ticketNote: '¥120 / 人',
    tips: ['山道较多，建议穿防滑鞋。'],
    intro: '道源圣地，林海奇峰层叠。',
    imageLabel: '崆峒山',
    tone: '#C9D6C2',
    imageUrl: scenicImage('平凉崆峒山 道源圣地 林海奇峰')
  },
  {
    id: 's_maijishan',
    name: '麦积山',
    city: '天水',
    summary: '凌空栈道连石窟，泥塑精绝',
    tag: '',
    level: '5A 级景区',
    location: '甘肃省天水市麦积区',
    openTime: '08:00 — 17:30',
    ticketPrice: 80,
    ticketNote: '¥80 / 人',
    tips: ['栈道较窄，雨天注意慢行。'],
    intro: '凌空栈道连石窟，泥塑精绝。',
    imageLabel: '麦积山',
    tone: '#CFC6B4',
    imageUrl: scenicImage('天水麦积山 石窟 凌空栈道')
  },
  {
    id: 's_zhagana',
    name: '扎尕那',
    city: '甘南',
    summary: '石城藏寨环山，云雾漫过梯田',
    tag: '',
    level: '4A 级景区',
    location: '甘肃省甘南州迭部县',
    openTime: '全天',
    ticketPrice: 0,
    ticketNote: '免费开放',
    tips: ['清晨云雾最易出片。'],
    intro: '石城藏寨环山，云雾漫过梯田。',
    imageLabel: '扎尕那',
    tone: '#BFCED4',
    imageUrl: scenicImage('甘南扎尕那 石城藏寨 梯田云雾')
  },
  {
    id: 's_danxia2',
    name: '七彩丹霞',
    city: '张掖',
    summary: '层叠彩丘如霞，日落色最浓',
    tag: '',
    level: '5A 级景区',
    location: '甘肃省张掖市临泽县',
    openTime: '06:00 — 19:00',
    ticketPrice: 75,
    ticketNote: '¥75 / 人',
    tips: ['日落前 1 小时入园色彩最浓。'],
    intro: '层叠彩丘如霞，日落色最浓。',
    imageLabel: '七彩丹霞',
    tone: '#E4C9B0',
    imageUrl: scenicImage('张掖七彩丹霞 彩丘层叠')
  },
  {
    id: 's_shilin',
    name: '黄河石林',
    city: '白银',
    summary: '黄河绕谷，万千石柱林立',
    tag: '',
    level: '4A 级景区',
    location: '甘肃省白银市景泰县',
    openTime: '08:00 — 18:00',
    ticketPrice: 105,
    ticketNote: '¥105 / 人',
    tips: ['沟谷日晒强，备好饮水。'],
    intro: '黄河绕谷，万千石柱林立。',
    imageLabel: '黄河石林',
    tone: '#D3C3AE',
    imageUrl: scenicImage('白银黄河石林 石柱林立')
  },
  // ---- 以下为分页演示追加数据：用于「上拉加载更多」验收，接后端后由分页接口返回 ----
  {
    id: 's_liujiaxia',
    name: '刘家峡',
    city: '临夏',
    summary: '高峡平湖，碧水丹霞相映',
    tag: '',
    level: '4A 级景区',
    location: '甘肃省永靖县',
    openTime: '08:30 — 18:00',
    ticketPrice: 50,
    ticketNote: '¥50 / 人',
    tips: ['乘船游览请提前购票。'],
    intro: '高峡平湖，碧水丹霞相映。',
    imageLabel: '刘家峡',
    tone: '#B8CDD1',
    imageUrl: scenicImage('永靖刘家峡 高峡平湖')
  },
  {
    id: 's_bingling',
    name: '炳灵寺石窟',
    city: '临夏',
    summary: '唐窟石雕，临黄河峭壁',
    tag: '',
    level: '5A 级景区',
    location: '甘肃省永靖县积石山',
    openTime: '09:00 — 17:00',
    ticketPrice: 80,
    ticketNote: '¥80 / 人',
    tips: ['需经刘家峡乘船前往。'],
    intro: '唐窟石雕，临黄河峭壁。',
    imageLabel: '炳灵寺石窟',
    tone: '#D8C4B0',
    imageUrl: scenicImage('炳灵寺石窟 唐窟石雕 黄河峭壁')
  },
  {
    id: 's_wushao',
    name: '乌鞘岭',
    city: '武威',
    summary: '河西走廊东门户，草原雪山',
    tag: '',
    level: '4A 级景区',
    location: '甘肃省武威市天祝县',
    openTime: '全天',
    ticketPrice: 0,
    ticketNote: '免费开放',
    tips: ['海拔较高，注意保暖。'],
    intro: '河西走廊东门户，草原雪山。',
    imageLabel: '乌鞘岭',
    tone: '#C4D2C8',
    imageUrl: scenicImage('天祝乌鞘岭 草原雪山')
  },
  {
    id: 's_kanbula',
    name: '坎布拉',
    city: '黄南',
    summary: '丹霞林海，黄河库区碧波',
    tag: '',
    level: '4A 级景区',
    location: '青海省黄南州尖扎县（邻甘肃）',
    openTime: '08:00 — 18:30',
    ticketPrice: 140,
    ticketNote: '¥140 / 人',
    tips: ['景区较大，建议自驾。'],
    intro: '丹霞林海，黄河库区碧波。',
    imageLabel: '坎布拉',
    tone: '#E0C6AC',
    imageUrl: scenicImage('坎布拉 丹霞林海 黄河库区')
  },
  {
    id: 's_yuanguan',
    name: '嘉峪关关城',
    city: '嘉峪关',
    summary: '天下第一雄关，长城西起点',
    tag: '',
    level: '5A 级景区',
    location: '甘肃省嘉峪关市',
    openTime: '08:30 — 18:00',
    ticketPrice: 110,
    ticketNote: '¥110 / 人',
    tips: ['日落时分城墙光影最佳。'],
    intro: '天下第一雄关，长城西起点。',
    imageLabel: '嘉峪关关城',
    tone: '#D9C2A6',
    imageUrl: scenicImage('嘉峪关关城 长城西起点')
  }
];

/** 特产商城 5 件好物（设计稿第 3 页） */
export const MOCK_GOODS: GoodsItem[] = [
  {
    id: 'g_baihe', name: '兰州百合', origin: '兰州 · 七里河', price: 36, unit: '500g',
    spec: '500g / 袋', shopName: '甘肃文旅风物官方旗舰店', category: '中药材',
    imageLabel: '兰州百合', tone: '#E8DFC9', imageUrl: goodsImage('兰州百合 鲜百合')
  },
  {
    id: 'g_pingguo', name: '平凉苹果', origin: '平凉 · 静宁', price: 48, unit: '箱',
    spec: '12 枚 / 箱', shopName: '陇原山货直营店', category: '水果',
    imageLabel: '平凉苹果', tone: '#E6CFC4', imageUrl: goodsImage('平凉静宁苹果')
  },
  {
    id: 'g_tudou', name: '定西土豆', origin: '定西 · 安定', price: 19, unit: '袋',
    spec: '2.5kg / 袋', shopName: '陇原山货直营店', category: '水果',
    imageLabel: '定西土豆', tone: '#DDD2B8', imageUrl: goodsImage('定西土豆 马铃薯')
  },
  {
    id: 'g_danggui', name: '岷县当归', origin: '定西 · 岷县', price: 88, unit: '250g',
    spec: '250g / 袋', shopName: '甘肃文旅风物官方旗舰店', category: '中药材',
    imageLabel: '岷县当归', tone: '#D6C9B4', imageUrl: goodsImage('岷县当归 中药材')
  },
  {
    id: 'g_huaniu', name: '天水花牛苹果', origin: '天水 · 秦州', price: 68, unit: '箱',
    spec: '12 枚 / 箱', shopName: '陇原山货直营店', category: '水果',
    imageLabel: '花牛苹果', tone: '#E2C8BC', imageUrl: goodsImage('天水花牛苹果')
  },
  // ---- 以下为分页演示追加数据：用于「上拉加载更多」验收，接后端后由分页接口返回 ----
  {
    id: 'g_gouqi', name: '靖远枸杞', origin: '白银 · 靖远', price: 59, unit: '250g',
    spec: '250g / 罐', shopName: '陇原山货直营店', category: '中药材',
    imageLabel: '靖远枸杞', tone: '#D9B8A8', imageUrl: goodsImage('靖远枸杞 干红枸杞')
  },
  {
    id: 'g_meigui', name: '苦水玫瑰', origin: '兰州 · 永登', price: 45, unit: '50g',
    spec: '50g / 罐', shopName: '甘肃文旅风物官方旗舰店', category: '零食',
    imageLabel: '苦水玫瑰', tone: '#E4C4CC', imageUrl: goodsImage('苦水玫瑰 玫瑰花茶')
  },
  {
    id: 'g_niangpi', name: '兰州酿皮速食装', origin: '兰州 · 城关', price: 25, unit: '份',
    spec: '3 份 / 盒', shopName: '陇原味道食品店', category: '零食',
    imageLabel: '兰州酿皮', tone: '#E6D4B8', imageUrl: goodsImage('兰州酿皮 速食')
  },
  {
    id: 'g_taoci', name: '武威彩陶复刻摆件', origin: '武威 · 凉州', price: 128, unit: '件',
    spec: '1 件 / 盒', shopName: '陇原手工艺坊', category: '手工艺品',
    imageLabel: '彩陶摆件', tone: '#D8B8A0', imageUrl: goodsImage('武威彩陶 复刻摆件')
  },
  {
    id: 'g_shougong', name: '庆阳香包刺绣', origin: '庆阳 · 西峰', price: 88, unit: '个',
    spec: '1 个 / 袋', shopName: '陇原手工艺坊', category: '手工艺品',
    imageLabel: '庆阳香包', tone: '#E8C8C0', imageUrl: goodsImage('庆阳香包 刺绣')
  }
];

/** 首页「甘肃特产好物」三条（设计稿第 1 页） */
export const HOME_GOODS_IDS: string[] = ['g_baihe', 'g_pingguo', 'g_danggui'];

/** 特产页分类标签 */
export const GOODS_CATEGORIES: string[] = ['水果', '中药材', '零食', '手工艺品'];

/** 景点页城市筛选标签 */
export const SCENIC_CITIES: string[] = ['全部', '兰州市', '嘉峪关市', '金昌市', '白银市'];

/** 购物车：两家店铺 + 失效商品（设计稿第 5 页） */
export const MOCK_CART_GROUPS: ShopGroup[] = [
  {
    shopId: 'shop_official',
    shopName: '甘肃文旅风物官方旗舰店',
    promotion: '满 128 减 20 已达成，本单立减 ¥20.00',
    items: [
      {
        id: 'c_1', goodsId: 'g_baihe_vip', name: '兰州百合 · 特级鲜切',
        spec: '500g/袋 · 真空鲜装', price: 98, count: 1, selected: true,
        valid: true, shopName: '甘肃文旅风物官方旗舰店', tone: '#E8DFC9'
      },
      {
        id: 'c_2', goodsId: 'g_gouqi', name: '靖远枸杞 · 头茬大果',
        spec: '250g/罐 · 无硫熏制', price: 30, count: 1, selected: true,
        valid: true, shopName: '甘肃文旅风物官方旗舰店', tone: '#E2C6BC'
      }
    ]
  },
  {
    shopId: 'shop_direct',
    shopName: '陇原山货直营店',
    promotion: '产地直发 · 48 小时内发货 · 满 99 元包邮',
    items: [
      {
        id: 'c_3', goodsId: 'g_hongzao', name: '敦煌红枣 · 免洗即食',
        spec: '500g/袋 · 鸣沙山产区', price: 29.9, count: 2, selected: false,
        valid: true, shopName: '陇原山货直营店', tone: '#DFC3B4'
      }
    ]
  }
];

export const MOCK_INVALID_CART: string[] = ['敦煌李广杏脯 · 200g/袋 · 已售罄'];

/** 购物车优惠规则 */
export const CART_PROMO: PromoRule = {
  threshold: 128,
  discount: 20,
  label: '满 128 减 20'
};

/** 猜你喜欢（购物车页 / 我的页共用两组） */
export const RECOMMEND_CART: GoodsItem[] = [
  {
    id: 'r_meigui', name: '苦水玫瑰', origin: '兰州 · 永登', price: 45, unit: '件',
    spec: '50g / 罐', shopName: '陇原山货直营店', category: '手工艺品',
    imageLabel: '苦水玫瑰', tone: '#E4CBD0', imageUrl: goodsImage('苦水玫瑰 玫瑰花茶')
  },
  {
    id: 'r_hetao', name: '陇南核桃', origin: '陇南 · 成县', price: 38, unit: '件',
    spec: '500g / 袋', shopName: '陇原山货直营店', category: '零食',
    imageLabel: '陇南核桃', tone: '#D8CCB8', imageUrl: goodsImage('陇南核桃 干果')
  },
  {
    id: 'r_huaniu', name: '花牛苹果', origin: '天水 · 秦州', price: 68, unit: '件',
    spec: '12 枚 / 箱', shopName: '陇原山货直营店', category: '水果',
    imageLabel: '花牛苹果', tone: '#E2C8BC', imageUrl: goodsImage('天水花牛苹果')
  }
];

export const RECOMMEND_MINE: GoodsItem[] = [
  {
    id: 'r_weijin', name: '敦煌驼毛围巾', origin: '敦煌 · 沙州夜市', price: 128, unit: '条',
    spec: '180cm × 30cm', shopName: '甘肃文旅风物官方旗舰店', category: '手工艺品',
    imageLabel: '驼毛围巾', tone: '#D9C7A7', imageUrl: goodsImage('敦煌驼毛围巾')
  },
  {
    id: 'r_niuroumian', name: '兰州牛肉面礼盒', origin: '兰州 · 城关', price: 59, unit: '4 袋',
    spec: '4 袋 / 盒', shopName: '陇原山货直营店', category: '零食',
    imageLabel: '牛肉面礼盒', tone: '#E4D2B8', imageUrl: goodsImage('兰州牛肉面 礼盒')
  }
];

/** 订单详情 / 支付成功（设计稿第 4 页） */
export const MOCK_ORDER: OrderInfo = {
  orderId: 'GSWL20251007001234',
  status: '待发货',
  paidAmount: 122,
  goodsAmount: 132,
  freight: 0,
  couponAmount: 10,
  receiverName: '陈立群',
  receiverPhone: '138****6027',
  receiverAddress: '兰州市城关区张掖路 88 号 甘肃文旅大厦 1203 室',
  logistics: '顺丰速运 · 待揽收',
  estimateShip: '预计 10 月 8 日前发货',
  lines: [
    { name: '兰州百合', spec: '500g / 袋 · 兰州七里河', price: 36, count: 1 },
    { name: '平凉苹果', spec: '12 枚 / 箱 · 平凉静宁', price: 48, count: 2 }
  ],
  createdAt: '2025-10-07 14:26',
  payMethod: '微信支付',
  note: '请尽量在工作日送达，谢谢',
  orderType: 'goods',
  visitDate: ''
};

/** 我的页用户信息（设计稿第 8 页） */
export const MOCK_USER: UserInfo = {
  nickname: '沙洲行者',
  level: 'Lv.3',
  levelLabel: '丝路会员',
  slogan: '丝路同行 · 陇原好物相伴',
  favorites: 12,
  footprints: 48,
  coupons: 3
};

export const MOCK_TABS: TabItem[] = [
  { index: 0, name: '首页', icon: TAB_ICON_HOME },
  { index: 1, name: '景点', icon: TAB_ICON_SCENIC },
  { index: 2, name: '特产', icon: TAB_ICON_GOODS },
  { index: 3, name: '我的', icon: TAB_ICON_MINE }
];

export const ORDER_STATUSES: OrderStatusItem[] = [
  { key: 'unpaid', title: '待付款' },
  { key: 'unshipped', title: '待发货' },
  { key: 'unreceived', title: '待收货' },
  { key: 'unevaluated', title: '待评价' }
];

export const MINE_FUNCTIONS: MineFunctionItem[] = [
  { key: 'favorites', title: '我的收藏' },
  { key: 'trips', title: '我的行程' },
  { key: 'tickets', title: '门票订单' },
  { key: 'address', title: '收货地址' },
  { key: 'service', title: '在线客服' },
  { key: 'settings', title: '帮助与设置' }
];

/** 首页文旅简介（设计稿第 1 页） */
export const INTRO_TEXT: string =
  '甘肃地处丝绸之路要道，敦煌莫高窟、张掖丹霞、甘南草原与陇南山水，一路皆是风物。';

/** 商品详情页独立展示数据（设计稿第 6 页，价格与商城页不同，按原稿保留） */
export const DETAIL_GOODS: GoodsItem = {
  id: 'g_baihe_detail', name: '兰州百合 特级鲜百合 500g',
  origin: '甘肃 · 兰州', price: 68, unit: '500g',
  spec: '500g 礼盒', shopName: '陇原百合农社', category: '中药材',
  imageLabel: '兰州百合 · 特级鲜切', tone: '#E8DFC9',
  imageUrl: goodsImage('兰州百合 特级鲜百合 礼盒')
};

export const DETAIL_ORIGINAL_PRICE: number = 88;
export const DETAIL_SOLD_COUNT: string = '3,268';
export const DETAIL_SPECS: string[] = ['250g 简装', '500g 礼盒', '1000g 家庭装'];
export const DETAIL_TAGS: string[] = ['坏果包赔', '7 天无理由', '冷链直发', '官方质检'];

/** 登录页演示验证码（暂无后端，点「获取验证码」后自动填入，便于走通流程） */
export const MOCK_VERIFY_CODE: string = '888888';

/** 「我的」页 5 个功能项的落地页数据（设计稿未给出这些页，按同一套视觉 token 补齐） */
export const MOCK_ADDRESS: AddressItem = {
  name: '陈立群',
  phone: '138****6027',
  detail: '兰州市城关区张掖路 88 号 甘肃文旅大厦 1203 室',
  tag: '默认地址'
};

export const SERVICE_HOURS: string = '09:00 — 21:00 · 每日';
export const SERVICE_PHONE: string = '400-800-0931';

export const SERVICE_FAQS: FaqItem[] = [
  { question: '订单多久发货？', answer: '特产商品付款后 48 小时内由产地直发，可在订单详情查看物流。' },
  { question: '门票如何使用？', answer: '电子票出票后凭本人身份证在游玩日当天入园，无需换取纸质票。' },
  { question: '可以退换货吗？', answer: '特产支持 7 天无理由退换，生鲜类请以商品页说明为准。' },
  { question: '收藏的景点在哪里看？', answer: '在「我的 - 我的收藏」中查看，景点详情页可随时取消收藏。' }
];

export const APP_VERSION: string = '陇原风物 1.0.0';
export const SETTINGS_NOTES: string[] = [
  '当前为演示版本，数据来自本地，不产生真实交易。',
  '登录为本地模拟，不涉及真实账号与短信发送。',
  '订单号与出票时间为示例值，接入服务端后由其返回。',
  '图片位暂用色块占位，后续替换为实景资源。'
];

/** 收银台支付方式（设计稿未给出此页，按电商惯例补齐） */
export const PAY_METHODS: PayMethodItem[] = [
  { key: 'wechat', name: '微信支付', desc: '推荐使用，安全快捷' },
  { key: 'alipay', name: '支付宝', desc: '跳转支付宝完成付款' },
  { key: 'card', name: '银行卡', desc: '支持储蓄卡与信用卡' }
];

export const CHECKOUT_DELIVERY: string = '顺丰速运 · 预计 48 小时内发货';

/** 门票下单页（设计稿未给出此页，按同一套视觉 token 补齐） */
export const TICKET_DATES: string[] = [
  '12 月 13 日 周日', '12 月 14 日 周一', '12 月 15 日 周二', '12 月 16 日 周三'
];

export const TICKET_NOTICES: string[] = [
  '电子票出票后不可改期，请确认游玩日期。',
  '入园请携带本人身份证，学生票需出示有效学生证。',
  '开放时间以景区当日公告为准，建议提前半小时抵达。'
];

export const TICKET_DEFAULT_NAME: string = '陈立群';
export const TICKET_DEFAULT_PHONE: string = '13800138000';
export const TICKET_ENTRY_NOTE: string = '电子票 · 凭身份证入园';
export const TICKET_VALID_NOTE: string = '游玩日当天有效 · 无需换取纸质票';

/** 订单列表页状态标签（设计稿未给出此页，按「我的」页 4 个状态入口补齐） */
export const ORDER_LIST_TABS: OrderStatusItem[] = [
  { key: 'all', title: '全部' },
  { key: 'unpaid', title: '待付款' },
  { key: 'unshipped', title: '待发货' },
  { key: 'unreceived', title: '待收货' },
  { key: 'unevaluated', title: '待评价' },
  { key: 'ticket', title: '门票' }
];

/**
 * 订单列表演示数据：设计稿只给了 1 张订单详情，其余按同一结构补齐，
 * 覆盖「我的」页 4 个订单状态与门票订单，便于列表页逐个标签验收。
 */
export const MOCK_ORDERS: OrderInfo[] = [
  {
    orderId: 'GSWL20251007001234',
    status: '待发货',
    paidAmount: 122,
    goodsAmount: 132,
    freight: 0,
    couponAmount: 10,
    receiverName: '陈立群',
    receiverPhone: '138****6027',
    receiverAddress: '兰州市城关区张掖路 88 号 甘肃文旅大厦 1203 室',
    logistics: '顺丰速运 · 待揽收',
    estimateShip: '预计 10 月 8 日前发货',
    lines: [
      { name: '兰州百合', spec: '500g / 袋 · 兰州七里河', price: 36, count: 1 },
      { name: '平凉苹果', spec: '12 枚 / 箱 · 平凉静宁', price: 48, count: 2 }
    ],
    createdAt: '2025-10-07 14:26',
    payMethod: '微信支付',
    note: '请尽量在工作日送达，谢谢',
    orderType: 'goods',
    visitDate: ''
  },
  {
    orderId: 'GSWL20251008000156',
    status: '待付款',
    paidAmount: 68,
    goodsAmount: 68,
    freight: 0,
    couponAmount: 0,
    receiverName: '陈立群',
    receiverPhone: '138****6027',
    receiverAddress: '兰州市城关区张掖路 88 号 甘肃文旅大厦 1203 室',
    logistics: '待付款 · 暂未安排发货',
    estimateShip: '付款后 48 小时内发货',
    lines: [
      { name: '天水花牛苹果', spec: '12 枚 / 箱 · 天水秦州', price: 68, count: 1 }
    ],
    createdAt: '2025-10-08 10:03',
    payMethod: '微信支付',
    note: '',
    orderType: 'goods',
    visitDate: ''
  },
  {
    orderId: 'GSWL20251006000987',
    status: '待收货',
    paidAmount: 108,
    goodsAmount: 128,
    freight: 0,
    couponAmount: 20,
    receiverName: '陈立群',
    receiverPhone: '138****6027',
    receiverAddress: '兰州市城关区张掖路 88 号 甘肃文旅大厦 1203 室',
    logistics: '顺丰速运 · 运输中',
    estimateShip: '预计 10 月 10 日前送达',
    lines: [
      { name: '兰州百合 · 特级鲜切', spec: '500g/袋 · 真空鲜装', price: 98, count: 1 },
      { name: '靖远枸杞 · 头茬大果', spec: '250g/罐 · 无硫熏制', price: 30, count: 1 }
    ],
    createdAt: '2025-10-06 16:41',
    payMethod: '支付宝',
    note: '',
    orderType: 'goods',
    visitDate: ''
  },
  {
    orderId: 'GSWL20251003000432',
    status: '待评价',
    paidAmount: 45,
    goodsAmount: 45,
    freight: 0,
    couponAmount: 0,
    receiverName: '陈立群',
    receiverPhone: '138****6027',
    receiverAddress: '兰州市城关区张掖路 88 号 甘肃文旅大厦 1203 室',
    logistics: '顺丰速运 · 已签收',
    estimateShip: '10 月 5 日已送达',
    lines: [
      { name: '苦水玫瑰', spec: '50g / 罐 · 兰州永登', price: 45, count: 1 }
    ],
    createdAt: '2025-10-03 09:18',
    payMethod: '微信支付',
    note: '',
    orderType: 'goods',
    visitDate: ''
  },
  {
    orderId: 'GSWL20251008005678',
    status: '待入园',
    paidAmount: 220,
    goodsAmount: 220,
    freight: 0,
    couponAmount: 0,
    receiverName: '陈立群',
    receiverPhone: '138****6027',
    receiverAddress: '甘肃省敦煌市城南 5 公里',
    logistics: '电子票 · 凭身份证入园',
    estimateShip: '游玩日当天有效 · 无需换取纸质票',
    lines: [
      { name: '鸣沙山月牙泉 · 成人票', spec: '12 月 13 日 周日 入园', price: 110, count: 2 }
    ],
    createdAt: '2025-10-08 09:12',
    payMethod: '微信支付',
    note: '',
    orderType: 'ticket',
    visitDate: '12 月 13 日 周日'
  }
];
