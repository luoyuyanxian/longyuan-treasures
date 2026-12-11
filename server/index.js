/**
 * 陇原风物 · 轻量 mock 后端
 * --------------------------------------------------
 * 目的：HarmonyOS 应用切远程模式后有一个可联通的 HTTP 服务，
 *       返回结构与前端 entry/src/main/ets/model/MockData.ets 保持一致。
 *
 * 启动：
 *   cd server && npm install && npm start
 *   默认监听 PORT（环境变量）或 3000。
 *
 * 接口：
 *   GET  /health     健康检查
 *   GET  /scenics    景点列表（同 MOCK_SCENICS）
 *   GET  /goods      商品列表（同 MOCK_GOODS）
 *   GET  /orders     订单列表（同 MOCK_ORDERS）
 *   GET  /home       首页聚合（hero + homeScenics + homeGoods）
 *   POST /orders     提交订单（演示：回显请求体 + 分配订单号）
 */
const express = require('express');
const cors = require('cors');

const app = express();
app.use(cors()); // 放开所有来源，真机直连无 CORS 问题
app.use(express.json());

// ---------------- 与前端 MockData 同构的演示数据 ----------------

const heroScenic = {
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
  tips: ['傍晚入园光线最好，泉面倒影最清晰。'],
  intro: '月牙泉被鸣沙山环抱，因水面形如一弯新月而得名。',
  imageLabel: '鸣沙山月牙泉',
  tone: '#D9C7A7',
  imageUrl: ''
};

const mockScenics = [heroScenic];

const mockGoods = [
  { id: 'g_baihe', name: '兰州百合', origin: '兰州 · 七里河', price: 36, unit: '500g',
    spec: '500g / 袋', shopName: '甘肃文旅风物官方旗舰店', category: '中药材',
    imageLabel: '兰州百合', tone: '#E8DFC9', imageUrl: '' },
  { id: 'g_pingguo', name: '平凉苹果', origin: '平凉 · 静宁', price: 48, unit: '箱',
    spec: '12 枚 / 箱', shopName: '陇原山货直营店', category: '水果',
    imageLabel: '平凉苹果', tone: '#E6CFC4', imageUrl: '' }
];

const mockOrders = [
  { orderId: 'LY202612120001', orderType: 'goods', status: '待付款',
    total: 68, createdAt: '2026-12-12 10:24', logistics: '顺丰速运 · 待揽收',
    estimateShip: '付款后 48 小时内发货', lines: [] }
];

// ---------------- 路由 ----------------

app.get('/health', (req, res) => {
  res.json({ ok: true, service: 'longyuan-treasures-server', time: new Date().toISOString() });
});

app.get('/scenics', (req, res) => {
  res.json(mockScenics);
});

app.get('/goods', (req, res) => {
  res.json(mockGoods);
});

app.get('/orders', (req, res) => {
  res.json(mockOrders);
});

app.get('/home', (req, res) => {
  res.json({
    hero: heroScenic,
    homeScenics: mockScenics.slice(0, 2),
    homeGoods: mockGoods.slice(0, 3)
  });
});

app.post('/orders', (req, res) => {
  // 演示：回显请求体 + 分配一个简单订单号
  const orderId = `LY${Date.now()}`;
  const created = { orderId, ...req.body, status: '待发货', createdAt: new Date().toISOString() };
  mockOrders.unshift(created);
  res.status(201).json(created);
});

// ---------------- 启动 ----------------

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`[longyuan-treasures-server] listening on http://0.0.0.0:${PORT}`);
});
