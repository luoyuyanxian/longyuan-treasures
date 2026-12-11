import { http } from '@kit.NetworkKit';
import { ApiConfig } from './ApiConfig';

/**
 * 统一 HTTP 请求封装。
 * - 基于 @kit.NetworkKit 的 http.createHttp()；
 * - Promise 化，调用方用 async/await；
 * - 自动拼 BASE_URL、统一 JSON Content-Type、统一超时；
 * - 失败时抛错，由 repository 捕获并回退本地 mock。
 *
 * 典型用法（repository 内）：
 *   try {
 *     const list: ScenicItem[] = await HttpClient.get<ScenicItem[]>(ApiConfig.PATH_SCENICS);
 *     return list;
 *   } catch (e) {
 *     return MOCK_SCENICS; // 远程失败回退
 *   }
 */
export class HttpClient {
  private static readonly TIMEOUT_MS: number = 8000;

  /** 拼接完整 URL：path 以 / 开头，BASE_URL 不带结尾 / */
  private static fullUrl(path: string): string {
    return `${ApiConfig.BASE_URL}${path}`;
  }

  /**
   * GET 请求。返回值类型 T 由调用方断言（服务端返回 JSON 数组/对象）。
   * 非 2xx 状态码或网络错误都会抛错，由调用方 try/catch。
   */
  static async get<T>(path: string): Promise<T> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        HttpClient.fullUrl(path),
        {
          method: http.RequestMethod.GET,
          connectTimeout: HttpClient.TIMEOUT_MS,
          readTimeout: HttpClient.TIMEOUT_MS,
          header: { 'Content-Type': 'application/json' }
        }
      );
      if (response.responseCode !== 200) {
        throw new Error(`HTTP ${response.responseCode}`);
      }
      // result 是 string（JSON 文本），调用方自行 JSON.parse + as T
      return JSON.parse(response.result as string) as T;
    } finally {
      request.destroy();
    }
  }

  /**
   * POST 请求（body 会 JSON.stringify）。用于下单 / 支付等写操作。
   */
  static async post<T>(path: string, body: object): Promise<T> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        HttpClient.fullUrl(path),
        {
          method: http.RequestMethod.POST,
          connectTimeout: HttpClient.TIMEOUT_MS,
          readTimeout: HttpClient.TIMEOUT_MS,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify(body)
        }
      );
      if (response.responseCode !== 200 && response.responseCode !== 201) {
        throw new Error(`HTTP ${response.responseCode}`);
      }
      return JSON.parse(response.result as string) as T;
    } finally {
      request.destroy();
    }
  }
}
