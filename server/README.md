# 陇原风物 · Mock 后端部署说明

这是一个与前端 `MockData.ets` 同构的轻量 Express 服务，用来让 HarmonyOS 应用切到远程模式后有一个可联通的 HTTP 接口。

## 本地试跑

```bash
cd server
npm install
npm start
# 监听 http://0.0.0.0:3000
curl http://localhost:3000/health
```

## 部署到云端（推荐 Railway / Render，免运维 + 自带 HTTPS）

### 方案 A：Railway（最省事）

1. 把 `server/` 目录连同代码 push 到你的 GitHub 仓库
2. 登录 https://railway.app → New Project → Deploy from GitHub repo
3. Railway 自动识别 `server/package.json`，执行 `npm install && npm start`
4. Settings → Networking → Generate Domain，得到形如 `https://xxx.up.railway.app` 的 HTTPS 域名
5. 把这个域名填到应用 `entry/src/main/ets/utils/ApiConfig.ets` 的 `BASE_URL`

### 方案 B：Render

1. 同样 push 代码到 GitHub
2. https://render.com → New → Web Service
3. Build Command: `cd server && npm install`
4. Start Command: `cd server && npm start`
5. 自动分配 `https://xxx.onrender.com` 域名

## 应用侧切换步骤

部署完成后，改两处即可：

```ts
// entry/src/main/ets/utils/ApiConfig.ets
static readonly BASE_URL: string = 'https://你的域名';  // 例如 https://xxx.up.railway.app
static readonly USE_REMOTE: boolean = true;
```

真机 Build 一次，下拉刷新景点/特产页即可看到远程数据。

## 接口一览

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | /health | 健康检查 |
| GET | /scenics | 景点列表 |
| GET | /goods | 商品列表 |
| GET | /orders | 订单列表 |
| GET | /home | 首页聚合（hero + 热门景点 + 好物） |
| POST | /orders | 提交订单 |

## 为什么必须 HTTPS

HarmonyOS 默认禁止明文 HTTP（cleartext）。如果你部署的不是 HTTPS 域名（例如裸 `http://1.2.3.4:3000`），还需要在 `entry/src/main/resources/base/` 加 `network_config.xml` 并在 `module.json5` 引用——但用 Railway/Render 这类 PaaS 会自动给 HTTPS 域名，**不要走这条弯路**。
