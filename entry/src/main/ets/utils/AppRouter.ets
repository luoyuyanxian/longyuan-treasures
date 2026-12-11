/**
 * 页面路由工具层
 * Navigation + NavPathStack 的统一入口：所有二级页跳转都经过这里，
 * 后续替换为真实路由或加埋点时只改这一处。
 */

export class PageNames {
  static readonly SCENIC_DETAIL: string = 'ScenicDetail';
  static readonly GOODS_DETAIL: string = 'GoodsDetail';
  static readonly CART: string = 'Cart';
  static readonly CHECKOUT: string = 'Checkout';
  static readonly ORDER_RESULT: string = 'OrderResult';
  static readonly ORDER_LIST: string = 'OrderList';
  static readonly MINE_INFO: string = 'MineInfo';
  static readonly TICKET_ORDER: string = 'TicketOrder';
  static readonly LOGIN: string = 'Login';
}

/** 空路由参数的显式类型，满足 arkts-no-untyped-obj-literals */
export class EmptyRouteParam {
}

export class AppRouter {
  private static stack: NavPathStack | null = null;

  /** 由 Index 在 aboutToAppear 中绑定，保证栈实例与 @State 持有的是同一个对象 */
  static bind(stack: NavPathStack): void {
    AppRouter.stack = stack;
  }

  static push(name: string, param: object): void {
    if (AppRouter.stack !== null) {
      AppRouter.stack.pushPathByName(name, param);
    }
  }

  static pushSimple(name: string): void {
    AppRouter.push(name, new EmptyRouteParam());
  }

  static back(): void {
    if (AppRouter.stack !== null) {
      AppRouter.stack.pop();
    }
  }

  static backWithResult(result: object): void {
    if (AppRouter.stack !== null) {
      AppRouter.stack.pop(result);
    }
  }

  /** 清空所有子页，回到 Navigation 首页（对应设计稿「返回首页」） */
  static backToRoot(): void {
    if (AppRouter.stack !== null) {
      AppRouter.stack.clear();
    }
  }

  /**
   * 清空中间页后再推入结果页。
   * 用于「收银台提交订单」：若不清理，支付成功后按返回会退回收银台，造成重复下单。
   */
  static clearAndPush(name: string, param: object): void {
    if (AppRouter.stack !== null) {
      AppRouter.stack.clear();
      AppRouter.stack.pushPathByName(name, param);
    }
  }

  static clearAndPushSimple(name: string): void {
    AppRouter.clearAndPush(name, new EmptyRouteParam());
  }
}
