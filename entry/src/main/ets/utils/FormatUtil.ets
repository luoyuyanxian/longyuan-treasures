/** 展示层格式化工具，统一价格文案口径 */

export function formatPrice(value: number): string {
  if (value % 1 === 0) {
    return `¥${value.toFixed(0)}`;
  }
  return `¥${value.toFixed(2)}`;
}

export function formatMoney(value: number): string {
  return `¥${value.toFixed(2)}`;
}

export function formatPriceWithUnit(price: number, unit: string): string {
  return `${formatPrice(price)} / ${unit}`;
}

export function formatCountDot(count: number): string {
  return `共 ${count} 件`;
}

/** 手机号脱敏：13800138000 → 138****8000 */
export function maskPhone(phone: string): string {
  if (phone.length !== 11) {
    return phone;
  }
  return `${phone.substring(0, 3)}****${phone.substring(7)}`;
}
