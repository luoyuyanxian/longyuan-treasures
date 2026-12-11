import { OrderInfo, OrderLine, OrderStatusItem, OrderListParam } from '../../model/Models';
import { ORDER_LIST_TABS } from '../../model/MockData';
import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../../utils/AppRouter';
import { formatMoney } from '../../utils/FormatUtil';

/**
 * 我的订单 / 订单列表（设计稿未给出此页，按同一套视觉 token 补齐）
 * 「我的」页的「全部订单」、4 个订单状态入口、功能项「门票订单」都进这里，
 * 通过 OrderListParam.tabKey 指定初始标签。演示环境不接后端，订单取自本地 repository。
 */
@Component
export struct OrderListPage {
  /** 由 Index.pagesMap 用 as OrderListParam 断言后传入 */
  param: OrderListParam = { tabKey: 'all' };

  @State tabs: OrderStatusItem[] = ORDER_LIST_TABS;
  @State selectedTab: string = 'all';
  @State orders: OrderInfo[] = [];

  aboutToAppear(): void {
    this.selectedTab = this.param.tabKey !== '' ? this.param.tabKey : 'all';
    this.orders = AppRepository.getInstance().getOrders();
  }

  private tabTitle(key: string): string {
    const found: OrderStatusItem[] = this.tabs.filter(
      (item: OrderStatusItem): boolean => item.key === key
    );
    return found.length > 0 ? found[0].title : '全部';
  }

  /** 状态标签 → 订单集合：'ticket' 按订单类型，其余按中文状态匹配 */
  private visibleOrders(): OrderInfo[] {
    if (this.selectedTab === 'all') {
      return this.orders;
    }
    if (this.selectedTab === 'ticket') {
      return this.orders.filter((order: OrderInfo): boolean => order.orderType === 'ticket');
    }
    const title: string = this.tabTitle(this.selectedTab);
    return this.orders.filter((order: OrderInfo): boolean => order.status === title);
  }

  private lineCount(order: OrderInfo): number {
    let total: number = 0;
    order.lines.forEach((line: OrderLine): void => {
      total = total + line.count;
    });
    return total;
  }

  /**
   * 卡片底部主动作文案：只对「需要用户操作」的状态返回按钮文案；
   * 其余状态（待发货/已完成/门票）不显示主动作按钮，整卡点击进详情即可。
   */
  private actionText(order: OrderInfo): string {
    if (order.status === '待付款') {
      return '去支付';
    }
    if (order.status === '待收货') {
      return '确认收货';
    }
    if (order.status === '待评价') {
      return '去评价';
    }
    return '';
  }

  /** 动作是否为强调按钮（去支付/确认收货用砖红实心，去评价用浅底绿字） */
  private actionHighlight(order: OrderInfo): boolean {
    return order.status === '待付款' || order.status === '待收货';
  }

  /** 动作按钮点击：触发真实状态流转，刷新列表数据；不再整卡跳转 */
  private onActionTap(order: OrderInfo): void {
    const repo: AppRepository = AppRepository.getInstance();
    if (order.status === '待付款') {
      repo.payOrder(order.orderId);
    } else if (order.status === '待收货') {
      repo.confirmReceipt(order.orderId);
    } else if (order.status === '待评价') {
      repo.evaluateOrder(order.orderId);
    } else {
      return;
    }
    // 重新取数组（新引用）触发 @State 刷新，卡片状态与标签归属同步更新
    this.orders = repo.getOrders();
  }

  /** 记录当前查看订单后进入详情页，结果页 aboutToAppear 会优先读它 */
  private onOrderTap(order: OrderInfo): void {
    AppRepository.getInstance().setViewingOrder(order);
    AppRouter.pushSimple(PageNames.ORDER_RESULT);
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
        Text('我的订单')
          .fontSize($r('app.float.font_size_subtitle'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_title'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('')
          .width(36)
      }
      .width('100%')
      .padding({ left: 12, right: 16, top: 10, bottom: 10 })
      .backgroundColor($r('app.color.bg_card'))

      Row() {
        ForEach(this.tabs, (tab: OrderStatusItem): void => {
          Column() {
            Text(tab.title)
              .fontSize($r('app.float.font_size_caption'))
              .fontWeight(this.selectedTab === tab.key ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.selectedTab === tab.key
                ? $r('app.color.primary') : $r('app.color.text_muted'))
            if (this.selectedTab === tab.key) {
              Text('')
                .width(18)
                .height(3)
                .backgroundColor($r('app.color.primary'))
                .borderRadius(2)
                .margin({ top: 5 })
            }
          }
          .layoutWeight(1)
          .height(44)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.selectedTab = tab.key;
          })
        }, (tab: OrderStatusItem): string => tab.key)
      }
      .width('100%')
      .backgroundColor($r('app.color.bg_card'))

      Scroll() {
        Column() {
          if (this.visibleOrders().length === 0) {
            Column() {
              Text('暂无相关订单')
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_muted'))
              Text('去首页看看陇原好物与景点吧')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
                .margin({ top: 8 })
            }
            .width('100%')
            .padding({ top: 60, bottom: 60 })
            .alignItems(HorizontalAlign.Center)
          }

          ForEach(this.visibleOrders(), (order: OrderInfo): void => {
            Column() {
              Row() {
                Text(order.orderType === 'ticket' ? '景点门票' : '特产商城')
                  .fontSize($r('app.float.font_size_body'))
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_title'))
                  .layoutWeight(1)
                Text(order.status)
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.accent'))
              }
              .width('100%')

              Text(`订单号 ${order.orderId}`)
                .fontSize(11)
                .fontColor($r('app.color.text_muted'))
                .width('100%')
                .margin({ top: 6 })

              ForEach(order.lines, (line: OrderLine): void => {
                Row() {
                  Column() {
                    Text(line.name)
                      .fontSize($r('app.float.font_size_caption'))
                      .fontColor($r('app.color.text_title'))
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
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
              }, (line: OrderLine): string => `${order.orderId}_${line.name}_${line.spec}`)

              Divider()
                .color($r('app.color.divider'))
                .strokeWidth(0.5)

              Row() {
                Text(order.orderType === 'ticket'
                  ? `共 ${this.lineCount(order)} 张`
                  : `共 ${this.lineCount(order)} 件`)
                  .fontSize(11)
                  .fontColor($r('app.color.text_muted'))
                Blank()
                Text(`实付 ${formatMoney(order.paidAmount)}`)
                  .fontSize($r('app.float.font_size_body'))
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.accent'))
              }
              .width('100%')
              .padding({ top: 10, bottom: 10 })

              Row() {
                Text(order.createdAt)
                  .fontSize(11)
                  .fontColor($r('app.color.text_muted'))
                Blank()
                if (this.actionText(order) !== '') {
                  Text(this.actionText(order))
                    .fontSize($r('app.float.font_size_caption'))
                    .fontColor(this.actionHighlight(order)
                      ? $r('app.color.bg_card') : $r('app.color.primary'))
                    .backgroundColor(this.actionHighlight(order)
                      ? $r('app.color.accent') : $r('app.color.primary_light'))
                    .padding({ left: 16, right: 16, top: 6, bottom: 6 })
                    .borderRadius(16)
                    .onClick(() => {
                      // 动作按钮独立于整卡点击，避免触发进详情页
                      this.onActionTap(order);
                    })
                }
              }
              .width('100%')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(14)
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(14)
            .margin({ top: 12 })
            .onClick(() => {
              this.onOrderTap(order);
            })
          }, (order: OrderInfo): string => order.orderId)

          Text('订单数据来自本地演示数据 · 不产生真实交易')
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 18, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 14, right: 14 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
