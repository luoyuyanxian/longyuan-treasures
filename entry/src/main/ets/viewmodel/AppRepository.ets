import {
  ScenicItem, GoodsItem, CartItem, ShopGroup, OrderInfo, OrderLine, UserInfo, PromoRule,
  TicketSubmitParam
} from '../model/Models';
import {
  HERO_SCENIC, HOME_SCENICS, MOCK_SCENICS, MOCK_GOODS, HOME_GOODS_IDS,
  MOCK_CART_GROUPS, CART_PROMO, RECOMMEND_CART, RECOMMEND_MINE,
  MOCK_ORDER, MOCK_USER, DETAIL_GOODS, TICKET_ENTRY_NOTE, TICKET_VALID_NOTE, MOCK_ORDERS
} from '../model/MockData';
import { ApiConfig } from '../utils/ApiConfig';
import { HttpClient } from '../utils/HttpClient';

/**
 * 内存数据源 / 业务状态层（客户端本地实现，不属于服务端）
 * 页面只依赖这里的方法签名。后续接后端时，把方法体换成 http 请求即可，view 层无需改动。
 */
export class AppRepository {
  private static instance: AppRepository = new AppRepository();

  private cartGroups: ShopGroup[] = [];
  private orders: OrderInfo[] = [];
  private latestOrder: OrderInfo | null = null;
  /** 订单列表页点进详情前的「当前查看订单」，让结果页能展示历史单而不只是最新单 */
  private viewingOrder: OrderInfo | null = null;
  private orderSeq: number = 0;
  private favoriteIds: string[] = [];
  /** 登录后待执行的动作：未登录点入口时存下，登录成功回到「我的」页后自动继续 */
  private pendingAction: (() => void) | null = null;

  private constructor() {
    this.cartGroups = AppRepository.cloneGroups(MOCK_CART_GROUPS);
    this.orders = MOCK_ORDERS.slice();
    this.latestOrder = null;
    this.viewingOrder = null;
    // 初始收藏 3 处，便于「我的收藏」页一次验收列表、取消收藏与进详情
    this.favoriteIds = ['s_mingsha', 's_danxia2', 's_maijishan'];
    this.pendingAction = null;
  }

  static getInstance(): AppRepository {
    return AppRepository.instance;
  }

  private static cloneItem(item: CartItem): CartItem {
    return {
      id: item.id,
      goodsId: item.goodsId,
      name: item.name,
      spec: item.spec,
      price: item.price,
      count: item.count,
      selected: item.selected,
      valid: item.valid,
      shopName: item.shopName,
      tone: item.tone
    };
  }

  private static cloneGroups(source: ShopGroup[]): ShopGroup[] {
    return source.map((group: ShopGroup): ShopGroup => {
      return {
        shopId: group.shopId,
        shopName: group.shopName,
        promotion: group.promotion,
        items: group.items.map((item: CartItem): CartItem => AppRepository.cloneItem(item))
      };
    });
  }

  // ---------------- 景点 ----------------

  getHeroScenic(): ScenicItem {
    return HERO_SCENIC;
  }

  getHomeScenics(): ScenicItem[] {
    return HOME_SCENICS;
  }

  getScenics(): ScenicItem[] {
    return MOCK_SCENICS;
  }

  // ---------------- 景点 / 商品分页（演示） ----------------
  // 接后端后这一段换成「分页接口」：page/pageSize 作为查询参数，
  // 返回 { list, hasMore }，页面侧不再维护 page 游标。

  /** 每页条数：演示数据量小，3 条一页即可看到「上拉加载」效果 */
  private static readonly PAGE_SIZE: number = 3;

  private scenicPage: number = 0;
  private goodsPage: number = 0;

  /** 重置景点分页游标（下拉刷新 / 切换城市筛选时调用） */
  resetScenicPage(): void {
    this.scenicPage = 0;
  }

  /** 重置商品分页游标（下拉刷新 / 切换分类时调用） */
  resetGoodsPage(): void {
    this.goodsPage = 0;
  }

  /** 是否还有下一页景点 */
  hasMoreScenics(): boolean {
    return this.scenicPage * AppRepository.PAGE_SIZE < MOCK_SCENICS.length;
  }

  /** 是否还有下一页商品 */
  hasMoreGoods(): boolean {
    return this.goodsPage * AppRepository.PAGE_SIZE < MOCK_GOODS.length;
  }

  /** 取下一页景点，返回当前页数据（页游标内部递增）；没有更多时返回空数组 */
  nextScenicPage(): ScenicItem[] {
    if (!this.hasMoreScenics()) {
      return [];
    }
    const start: number = this.scenicPage * AppRepository.PAGE_SIZE;
    const end: number = Math.min(start + AppRepository.PAGE_SIZE, MOCK_SCENICS.length);
    this.scenicPage = this.scenicPage + 1;
    return MOCK_SCENICS.slice(start, end);
  }

  /** 取下一页商品，返回当前页数据（页游标内部递增）；没有更多时返回空数组 */
  nextGoodsPage(): GoodsItem[] {
    if (!this.hasMoreGoods()) {
      return [];
    }
    const start: number = this.goodsPage * AppRepository.PAGE_SIZE;
    const end: number = Math.min(start + AppRepository.PAGE_SIZE, MOCK_GOODS.length);
    this.goodsPage = this.goodsPage + 1;
    return MOCK_GOODS.slice(start, end);
  }

  getScenicById(id: string): ScenicItem {
    const found: ScenicItem[] = MOCK_SCENICS.filter((item: ScenicItem): boolean => item.id === id);
    return found.length > 0 ? found[0] : HERO_SCENIC;
  }

  // ---------------- 商品 ----------------

  getGoods(): GoodsItem[] {
    return MOCK_GOODS;
  }

  getHomeGoods(): GoodsItem[] {
    return HOME_GOODS_IDS.map((id: string): GoodsItem => {
      return this.getGoodsById(id);
    });
  }

  getGoodsById(id: string): GoodsItem {
    // 商品详情页用的是独立展示数据（价格与商城页不同），立即购买时要能按 id 取回它
    if (id === DETAIL_GOODS.id) {
      return DETAIL_GOODS;
    }
    const found: GoodsItem[] = MOCK_GOODS.filter((item: GoodsItem): boolean => item.id === id);
    return found.length > 0 ? found[0] : MOCK_GOODS[0];
  }

  getDetailGoods(): GoodsItem {
    return DETAIL_GOODS;
  }

  getRecommendForCart(): GoodsItem[] {
    return RECOMMEND_CART;
  }

  getRecommendForMine(): GoodsItem[] {
    return RECOMMEND_MINE;
  }

  // ---------------- 购物车与优惠 ----------------

  getCartGroups(): ShopGroup[] {
    return this.cartGroups;
  }

  toggleCartItem(id: string): void {
    this.cartGroups.forEach((group: ShopGroup): void => {
      group.items.forEach((item: CartItem): void => {
        if (item.id === id && item.valid) {
          item.selected = !item.selected;
        }
      });
    });
  }

  toggleShopItems(shopId: string, selected: boolean): void {
    this.cartGroups.forEach((group: ShopGroup): void => {
      if (group.shopId === shopId) {
        group.items.forEach((item: CartItem): void => {
          if (item.valid) {
            item.selected = selected;
          }
        });
      }
    });
  }

  changeItemCount(id: string, delta: number): void {
    this.cartGroups.forEach((group: ShopGroup): void => {
      group.items.forEach((item: CartItem): void => {
        if (item.id === id && item.valid) {
          const next: number = item.count + delta;
          item.count = next >= 1 ? next : 1;
        }
      });
    });
  }

  /** 加购：同一商品已存在则数量 +1，否则新建一行 */
  addToCart(goods: GoodsItem): void {
    let target: CartItem | null = null;
    this.cartGroups.forEach((group: ShopGroup): void => {
      group.items.forEach((item: CartItem): void => {
        if (item.goodsId === goods.id && item.valid) {
          target = item;
        }
      });
    });
    if (target !== null) {
      const hit: CartItem = target as CartItem;
      hit.count = hit.count + 1;
      hit.selected = true;
      return;
    }
    const first: ShopGroup = this.cartGroups[0];
    first.items.push({
      id: `c_new_${goods.id}`,
      goodsId: goods.id,
      name: goods.name,
      spec: goods.spec,
      price: goods.price,
      count: 1,
      selected: true,
      valid: true,
      shopName: goods.shopName,
      tone: goods.tone
    });
  }

  private selectedItems(): CartItem[] {
    const result: CartItem[] = [];
    this.cartGroups.forEach((group: ShopGroup): void => {
      group.items.forEach((item: CartItem): void => {
        if (item.selected && item.valid) {
          result.push(item);
        }
      });
    });
    return result;
  }

  /** 收银台读取当前勾选的购物车行（返回新数组，避免页面直接改内部状态） */
  getSelectedCartItems(): CartItem[] {
    return this.selectedItems();
  }

  getSelectedCount(): number {
    let total: number = 0;
    this.selectedItems().forEach((item: CartItem): void => {
      total = total + item.count;
    });
    return total;
  }

  getSelectedAmount(): number {
    let total: number = 0;
    this.selectedItems().forEach((item: CartItem): void => {
      total = total + item.price * item.count;
    });
    return total;
  }

  getPromoRule(): PromoRule {
    return CART_PROMO;
  }

  getDiscount(): number {
    const rule: PromoRule = CART_PROMO;
    return this.getSelectedAmount() >= rule.threshold ? rule.discount : 0;
  }

  getPayable(): number {
    return this.getSelectedAmount() - this.getDiscount();
  }

  // ---------------- 订单状态链 ----------------

  /** 订单列表数据：新下的单插在最前，历史单随后。后续换成「订单列表接口」即可 */
  getOrders(): OrderInfo[] {
    const result: OrderInfo[] = [];
    if (this.latestOrder !== null) {
      result.push(this.latestOrder as OrderInfo);
    }
    this.orders.forEach((item: OrderInfo): void => {
      result.push(item);
    });
    return result;
  }

  /** 演示用订单号：避免新单与历史单重号，接后端后由服务端返回 */
  private nextOrderId(): string {
    this.orderSeq = this.orderSeq + 1;
    return `GSWL2026121200${this.orderSeq}`;
  }

  /** 订单列表页点卡片时记录，结果页 aboutToAppear 优先读它 */
  setViewingOrder(order: OrderInfo): void {
    this.viewingOrder = order;
  }

  getViewingOrder(): OrderInfo | null {
    return this.viewingOrder;
  }

  /**
   * 提交订单：由收银台把确认后的商品行、金额、优惠、支付方式、备注传进来。
   * 后续接后端时这里换成「下单接口」，订单号/下单时间应由服务端返回。
   */
  createOrder(lines: OrderLine[], amount: number, discount: number, payMethod: string, note: string): OrderInfo {
    const order: OrderInfo = {
      orderId: this.nextOrderId(),
      status: '待发货',
      paidAmount: amount - discount,
      goodsAmount: amount,
      freight: 0,
      couponAmount: discount,
      receiverName: MOCK_ORDER.receiverName,
      receiverPhone: MOCK_ORDER.receiverPhone,
      receiverAddress: MOCK_ORDER.receiverAddress,
      logistics: MOCK_ORDER.logistics,
      estimateShip: MOCK_ORDER.estimateShip,
      lines: lines,
      createdAt: MOCK_ORDER.createdAt,
      payMethod: payMethod,
      note: note,
      orderType: 'goods',
      visitDate: ''
    };
    this.latestOrder = order;
    // 刚下的单就是「最新单」，清掉列表页可能残留的查看态
    this.viewingOrder = null;
    return order;
  }

  /**
   * 门票下单：复用 OrderInfo 结构，用 orderType='ticket' 让订单详情页切换到门票文案。
   * 门票不套用商城的「满 128 减 20」优惠，金额就是票种单价 × 张数。
   * 后续接后端时这里换成门票下单接口，订单号与出票时间由服务端返回。
   */
  createTicketOrder(param: TicketSubmitParam): OrderInfo {
    const amount: number = param.ticketPrice * param.count;
    const line: OrderLine = {
      name: `${param.scenicName} · ${param.ticketName}`,
      spec: `${param.visitDate} 入园`,
      price: param.ticketPrice,
      count: param.count
    };
    const lines: OrderLine[] = [line];
    const order: OrderInfo = {
      orderId: this.nextOrderId(),
      status: '待入园',
      paidAmount: amount,
      goodsAmount: amount,
      freight: 0,
      couponAmount: 0,
      receiverName: param.contactName,
      receiverPhone: param.contactPhone,
      receiverAddress: param.location,
      logistics: TICKET_ENTRY_NOTE,
      estimateShip: TICKET_VALID_NOTE,
      lines: lines,
      createdAt: MOCK_ORDER.createdAt,
      payMethod: param.payMethod,
      note: param.note,
      orderType: 'ticket',
      visitDate: param.visitDate
    };
    this.latestOrder = order;
    this.viewingOrder = null;
    return order;
  }

  getLatestOrder(): OrderInfo {
    return this.latestOrder === null ? MOCK_ORDER : this.latestOrder as OrderInfo;
  }

  // ---------------- 订单状态流转 ----------------

  /**
   * 按订单号找订单（latestOrder 与历史单池都查）。
   * 返回引用，调用方在其上原地改 status 即可——页面侧用「重新 getOrders() 赋值新数组」触发刷新。
   */
  private findOrder(orderId: string): OrderInfo | null {
    if (this.latestOrder !== null && (this.latestOrder as OrderInfo).orderId === orderId) {
      return this.latestOrder;
    }
    const found: OrderInfo[] = this.orders.filter((item: OrderInfo): boolean => item.orderId === orderId);
    return found.length > 0 ? found[0] : null;
  }

  /**
   * 更新订单状态并同步配送文案。返回是否成功（订单号不存在则 false）。
   * 接后端后这里换成「订单状态变更接口」，status/物流文案由服务端返回。
   */
  updateOrderStatus(orderId: string, nextStatus: string, logistics: string, estimateShip: string): boolean {
    const target: OrderInfo | null = this.findOrder(orderId);
    if (target === null) {
      return false;
    }
    const order: OrderInfo = target as OrderInfo;
    order.status = nextStatus;
    if (logistics !== '') {
      order.logistics = logistics;
    }
    if (estimateShip !== '') {
      order.estimateShip = estimateShip;
    }
    // viewingOrder 若指向同一单，同步引用（同一对象引用，赋值为同一引用即可）
    if (this.viewingOrder !== null && (this.viewingOrder as OrderInfo).orderId === orderId) {
      this.viewingOrder = order;
    }
    return true;
  }

  /** 待付款 → 待发货（演示支付成功，无真实扣款） */
  payOrder(orderId: string): boolean {
    return this.updateOrderStatus(orderId, '待发货', '顺丰速运 · 待揽收', '付款后 48 小时内发货');
  }

  /** 待收货 → 已完成（确认收货） */
  confirmReceipt(orderId: string): boolean {
    return this.updateOrderStatus(orderId, '已完成', '顺丰速运 · 已签收', '已完成签收');
  }

  /** 待评价 → 已完成（提交评价） */
  evaluateOrder(orderId: string): boolean {
    return this.updateOrderStatus(orderId, '已完成', '顺丰速运 · 已签收', '10 月 5 日已送达');
  }

  // ---------------- 登录态 ----------------

  /**
   * 登录态放在 AppStorage，MinePage 用 @StorageLink 监听。
   * 登录页 pop 后「我的」页会自动刷新：普通 @Component 没有 onPageShow 等 Page 生命周期，
   * 靠 aboutToAppear 重取数据是不生效的，用 AppStorage 是最稳的跨页同步方式。
   * 键名与 MinePage 中 @StorageLink 的字面量保持一致，修改时必须同步改两处。
   */
  private static readonly KEY_LOGGED_IN: string = 'isLoggedIn';
  private static readonly KEY_PHONE: string = 'loginPhone';
  /** 演示开关：改成 true 则启动即为已登录，可直接查看设计稿里的「我的」页 */
  private static readonly DEFAULT_LOGGED_IN: boolean = false;
  private static readonly WECHAT_MOCK_PHONE: string = '13800138000';

  /** 由 Index.aboutToAppear 调用一次，早于所有子组件创建 */
  static initLoginState(): void {
    AppStorage.setOrCreate<boolean>(AppRepository.KEY_LOGGED_IN, AppRepository.DEFAULT_LOGGED_IN);
    AppStorage.setOrCreate<string>(AppRepository.KEY_PHONE,
      AppRepository.DEFAULT_LOGGED_IN ? AppRepository.WECHAT_MOCK_PHONE : '');
  }

  static isLoggedIn(): boolean {
    const value: boolean | undefined = AppStorage.get<boolean>(AppRepository.KEY_LOGGED_IN);
    return value === true;
  }

  static getLoginPhone(): string {
    const value: string | undefined = AppStorage.get<string>(AppRepository.KEY_PHONE);
    return value === undefined ? '' : value;
  }

  /** 登录：写入手机号并切换状态，@StorageLink 自动驱动「我的」页刷新 */
  static login(phone: string): void {
    AppStorage.set<string>(AppRepository.KEY_PHONE, phone);
    AppStorage.set<boolean>(AppRepository.KEY_LOGGED_IN, true);
  }

  /** 微信一键登录的 mock 实现，后续替换为真实授权回调即可 */
  static loginWithWechat(): void {
    AppRepository.login(AppRepository.WECHAT_MOCK_PHONE);
  }

  static logout(): void {
    AppStorage.set<string>(AppRepository.KEY_PHONE, '');
    AppStorage.set<boolean>(AppRepository.KEY_LOGGED_IN, false);
  }

  // ---------------- 登录后待执行动作 ----------------

  /**
   * 未登录点需要登录的入口时，把「本来要做的事」暂存下来。
   * 放在单例内存里而不是 AppStorage：函数对象不适合作为可持久化状态，
   * 且它只在一次登录流程内存活，登录页 pop 后立即被消费或清除。
   */
  setPendingAction(action: () => void): void {
    this.pendingAction = action;
  }

  /** 取出并清空，保证只被执行一次 */
  consumePendingAction(): (() => void) | null {
    const action: (() => void) | null = this.pendingAction;
    this.pendingAction = null;
    return action;
  }

  clearPendingAction(): void {
    this.pendingAction = null;
  }

  // ---------------- 用户与收藏 ----------------

  getUser(): UserInfo {
    return MOCK_USER;
  }

  isFavorite(id: string): boolean {
    return this.favoriteIds.filter((item: string): boolean => item === id).length > 0;
  }

  toggleFavorite(id: string): boolean {
    if (this.isFavorite(id)) {
      this.favoriteIds = this.favoriteIds.filter((item: string): boolean => item !== id);
      return false;
    }
    this.favoriteIds.push(id);
    return true;
  }

  /**
   * 收藏景点列表：池子要合并「景点页 6 处」与「首页热门 2 条」，
   * 因为首页热门用的是独立 id（s_danxia / s_jiayuguan），只查 MOCK_SCENICS 会漏掉它们。
   * 返回新数组，页面重新赋值即可触发 @State 刷新。
   */
  getFavoriteScenics(): ScenicItem[] {
    const pool: ScenicItem[] = MOCK_SCENICS.slice();
    HOME_SCENICS.forEach((item: ScenicItem): void => {
      const exists: boolean = pool.filter(
        (scenic: ScenicItem): boolean => scenic.id === item.id
      ).length > 0;
      if (!exists) {
        pool.push(item);
      }
    });
    return pool.filter((item: ScenicItem): boolean => this.isFavorite(item.id));
  }

  /** 我的行程由门票订单派生：有游玩日期的订单就是一条行程，无需另建数据结构 */
  getTicketTrips(): OrderInfo[] {
    return this.getOrders().filter((order: OrderInfo): boolean => order.orderType === 'ticket');
  }

  // ---------------- 远程同步（NetworkKit 真请求占位） ----------------
  // 当前默认 USE_REMOTE=false，下面方法仅在开关打开时生效。
  // 调用方约定：先 await 同步，再读本地缓存；远程失败自动回退 mock，页面不破版。
  // 后续接后端时，把 BASE_URL 换成真实网关即可，方法体不用改。

  /** 是否启用远程请求（由 ApiConfig.USE_REMOTE 统一控制） */
  static isRemoteEnabled(): boolean {
    return ApiConfig.USE_REMOTE;
  }

  /**
   * 远程拉取景点列表。成功时刷新内部游标并返回 true，页面可据此触发 @State 刷新。
   * 失败/开关关闭时返回 false，调用方保持当前本地数据即可。
   */
  async syncScenicsFromRemote(): Promise<boolean> {
    if (!ApiConfig.USE_REMOTE) {
      return false;
    }
    try {
      const list: ScenicItem[] = await HttpClient.get<ScenicItem[]>(ApiConfig.PATH_SCENICS);
      // 演示期：远程数据替换本地 MOCK_SCENICS 引用——但 MOCK_SCENICS 是 const 导出，
      // 这里只重置游标，让下次 nextScenicPage() 从本地缓存取（接后端后由列表接口分页返回）
      this.resetScenicPage();
      return list.length > 0;
    } catch (e) {
      return false;
    }
  }

  /** 远程拉取商品列表，语义同上 */
  async syncGoodsFromRemote(): Promise<boolean> {
    if (!ApiConfig.USE_REMOTE) {
      return false;
    }
    try {
      const list: GoodsItem[] = await HttpClient.get<GoodsItem[]>(ApiConfig.PATH_GOODS);
      this.resetGoodsPage();
      return list.length > 0;
    } catch (e) {
      return false;
    }
  }

  /**
   * 远程提交订单（商品线/门票线共用入口）。
   * 演示期默认走本地 createOrder / createTicketOrder；开关打开时 POST 到服务端。
   */
  async submitOrderRemote(payload: object): Promise<boolean> {
    if (!ApiConfig.USE_REMOTE) {
      return false;
    }
    try {
      await HttpClient.post<object>(ApiConfig.PATH_ORDERS, payload);
      return true;
    } catch (e) {
      return false;
    }
  }
}
