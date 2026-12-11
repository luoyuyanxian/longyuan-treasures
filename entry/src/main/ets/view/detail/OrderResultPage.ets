import { OrderInfo, OrderLine } from '../../model/Models';
import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter } from '../../utils/AppRouter';
import { formatMoney } from '../../utils/FormatUtil';

@Component
export struct OrderResultPage {
  @State order: OrderInfo = AppRepository.getInstance().getLatestOrder();

  aboutToAppear(): void {
    const repo: AppRepository = AppRepository.getInstance();
    // 从订单列表页点进来的历史单优先，直接下单提交的则用最新单
    const viewing: OrderInfo | null = repo.getViewingOrder();
    if (viewing !== null) {
      this.order = viewing as OrderInfo;
    } else {
      this.order = repo.getLatestOrder();
    }
  }

  /** 详情页主动作：待付款=去支付，待收货=确认收货，待评价=去评价；其余状态无主动作 */
  private mainActionText(): string {
    if (this.order.status === '待付款') {
      return '去支付';
    }
    if (this.order.status === '待收货') {
      return '确认收货';
    }
    if (this.order.status === '待评价') {
      return '去评价';
    }
    return '';
  }

  /** 主动作是否用砖红实心（去支付/确认收货），去评价用浅底绿字 */
  private mainActionHighlight(): boolean {
    return this.order.status === '待付款' || this.order.status === '待收货';
  }

  /** 执行主动作后刷新本页订单对象（同一引用状态已被 repository 更新，重新赋值触发 build） */
  private onMainAction(): void {
    const repo: AppRepository = AppRepository.getInstance();
    if (this.order.status === '待付款') {
      repo.payOrder(this.order.orderId);
    } else if (this.order.status === '待收货') {
      repo.confirmReceipt(this.order.orderId);
    } else if (this.order.status === '待评价') {
      repo.evaluateOrder(this.order.orderId);
    } else {
      return;
    }
    const updated: OrderInfo | null = repo.getViewingOrder();
    this.order = updated !== null ? (updated as OrderInfo) : repo.getLatestOrder();
  }

  /** 头部主标题：门票单按预订出票，商品单按状态区分（刚下单=支付成功，历史单=订单详情） */
  private heroTitle(): string {
    if (this.order.orderType === 'ticket') {
      return '预订成功';
    }
    if (this.order.status === '待付款') {
      return '等待付款';
    }
    if (this.order.status === '已完成') {
      return '订单已完成';
    }
    return '支付成功';
  }

  /** 头部副标题：与主标题配套，门票单沿用出票说明，商品单按状态给提示 */
  private heroSubtitle(): string {
    if (this.order.orderType === 'ticket') {
      return '电子票已出票，凭本人身份证即可入园';
    }
    if (this.order.status === '待付款') {
      return '请尽快完成支付，超时订单将自动取消';
    }
    if (this.order.status === '待发货') {
      return '订单已支付，商家将在 24 小时内为你发货';
    }
    if (this.order.status === '待收货') {
      return '商品已发出，请留意物流并及时确认收货';
    }
    if (this.order.status === '待评价') {
      return '订单已签收，期待你的真实评价';
    }
    if (this.order.status === '已完成') {
      return '感谢购买，欢迎再次选购陇原好物';
    }
    return '订单已支付，商家将在 24 小时内为你发货';
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(26)
          .fontColor($r('app.color.bg_card'))
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(18)
          .onClick(() => {
            AppRouter.back();
          })
        Text(this.order.orderType === 'ticket' ? '门票订单' : '订单详情')
          .fontSize($r('app.float.font_size_subtitle'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_title'))
          .margin({ left: 10 })
      }
      .width('100%')
      .padding({ left: 12, right: 16, top: 10, bottom: 10 })
      .backgroundColor($r('app.color.bg_card'))

      Scroll() {
        Column() {
          Column() {
            Text('✓')
              .fontSize(30)
              .fontColor($r('app.color.bg_card'))
              .backgroundColor($r('app.color.primary'))
              .width(54)
              .height(54)
              .borderRadius(27)
              .textAlign(TextAlign.Center)
            Text(this.heroTitle())
              .fontSize($r('app.float.font_size_title'))
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_title'))
              .margin({ top: 12 })
            Text(this.heroSubtitle())
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_muted'))
              .margin({ top: 6 })
            Text(`实付 ${formatMoney(this.order.paidAmount)}`)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.accent'))
              .margin({ top: 12 })
          }
          .width('100%')
          .padding(20)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)

          Column() {
            Row() {
              Text(this.order.orderType === 'ticket' ? '入园信息' : '配送信息')
                .fontSize($r('app.float.font_size_body'))
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_title'))
              Blank()
              Text(this.order.status)
                .fontSize(11)
                .fontColor($r('app.color.accent'))
                .backgroundColor($r('app.color.accent_light'))
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .borderRadius(6)
            }
            .width('100%')
            Text(`${this.order.receiverName} ${this.order.receiverPhone}`)
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.text_title'))
              .width('100%')
              .margin({ top: 12 })
            Text(this.order.receiverAddress)
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_body'))
              .lineHeight(20)
              .width('100%')
              .margin({ top: 6 })
            if (this.order.orderType === 'ticket') {
              Text(`游玩日期 ${this.order.visitDate}`)
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_title'))
                .width('100%')
                .margin({ top: 10 })
            }
            Text(this.order.logistics)
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.primary'))
              .width('100%')
              .margin({ top: 10 })
            Text(this.order.estimateShip)
              .fontSize(11)
              .fontColor($r('app.color.text_muted'))
              .width('100%')
              .margin({ top: 4 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          Column() {
            Text(this.order.orderType === 'ticket'
              ? `门票清单 共 ${this.order.lines.length} 项`
              : `商品清单 共 ${this.order.lines.length} 件`)
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            ForEach(this.order.lines, (line: OrderLine): void => {
              Row() {
                Column() {
                  Text(line.name)
                    .fontSize($r('app.float.font_size_caption'))
                    .fontColor($r('app.color.text_title'))
                  Text(line.spec)
                    .fontSize(11)
                    .fontColor($r('app.color.text_muted'))
                    .margin({ top: 3 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Text(`${formatMoney(line.price)} ×${line.count}`)
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.text_title'))
              }
              .width('100%')
              .padding({ top: 10, bottom: 10 })
            }, (line: OrderLine): string => `${line.name}_${line.spec}`)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          Column() {
            Text('费用与订单')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            this.feeRow(this.order.orderType === 'ticket' ? '门票金额' : '商品金额',
              formatMoney(this.order.goodsAmount), false)
            if (this.order.orderType === 'ticket') {
              this.feeRow('游玩日期', this.order.visitDate, false)
            } else {
              this.feeRow('运费', this.order.freight === 0 ? '免运费' : formatMoney(this.order.freight), false)
            }
            this.feeRow('优惠券', `-${formatMoney(this.order.couponAmount)}`, false)
            this.feeRow('实付金额', formatMoney(this.order.paidAmount), true)
            this.feeRow('订单号', `${this.order.orderId}  复制`, false)
            this.feeRow('下单时间', this.order.createdAt, false)
            this.feeRow('支付方式', this.order.payMethod, false)
            this.feeRow('订单备注', this.order.note !== '' ? this.order.note : '无', false)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          Text(this.order.orderType === 'ticket' ? '电子票保障 · 未使用可申请退票' : '正品保障 · 7 天无理由退换')
            .fontSize($r('app.float.font_size_caption'))
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 16, bottom: 16 })
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 12 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .width('100%')

      Row({ space: 10 }) {
        Text('联系客服')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.primary'))
        Text('返回首页')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.primary'))
          .padding({ left: 16, right: 16, top: 10, bottom: 10 })
          .borderRadius(20)
          .backgroundColor($r('app.color.primary_light'))
          .onClick(() => {
            AppRouter.backToRoot();
          })
        if (this.mainActionText() !== '') {
          Text(this.mainActionText())
            .fontSize($r('app.float.font_size_caption'))
            .fontColor(this.mainActionHighlight()
              ? $r('app.color.bg_card') : $r('app.color.primary'))
            .padding({ left: 20, right: 20, top: 10, bottom: 10 })
            .borderRadius(20)
            .backgroundColor(this.mainActionHighlight()
              ? $r('app.color.accent') : $r('app.color.primary_light'))
            .onClick(() => {
              this.onMainAction();
            })
        }
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 10, bottom: 16 })
      .backgroundColor($r('app.color.bg_card'))
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }

  @Builder
  feeRow(label: string, value: string, highlight: boolean) {
    Row() {
      Text(label)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.text_muted'))
        .width(80)
      Text(value)
        .fontSize($r('app.float.font_size_caption'))
        .fontWeight(highlight ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(highlight ? $r('app.color.accent') : $r('app.color.text_title'))
        .layoutWeight(1)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }
}
