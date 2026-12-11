/**
 * 接口配置中心
 * 后续接后端时只改这一处：把 BASE_URL 换成真实网关，把 USE_REMOTE 置 true。
 * repository 各方法会按 USE_REMOTE 分流：true 走网络，false 走 mock。
 * 远程请求失败时自动回退 mock，保证演示环境不破版。
 */
export class ApiConfig {
  /** 后端网关地址（演示占位，接后端时换成真实地址，例如 https://api.longyuan.example.com） */
  static readonly BASE_URL: string = 'https://api.longyuan.example.com';

  /** 远程开关：false=纯本地 mock（默认），true=走 HttpClient */
  static readonly USE_REMOTE: boolean = false;

  /** 接口路径枚举：后续新增接口在这里加一行常量，repository 直接引用 */
  static readonly PATH_SCENICS: string = '/scenics';
  static readonly PATH_GOODS: string = '/goods';
  static readonly PATH_ORDERS: string = '/orders';
  static readonly PATH_HOME: string = '/home';
}
