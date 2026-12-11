import {
  CheckoutParam, CheckoutLine, PayMethodItem, OrderLine, CartItem, GoodsItem, PromoRule
} from '../../model/Models';
import { MOCK_ORDER, PAY_METHODS, CHECKOUT_DELIVERY } from '../../model/MockData';
import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../../utils/AppRouter';
import { formatPrice, formatMoney } from '../../utils/FormatUtil';
import { ImagePlaceholder } from '../Components';

/**
 * 确认订单 / 收银台（设计稿未给出此页，按同一套视觉 token 补齐）
 * 两个入口共用：购物车结算（source='cart'）与商品详情立即购买（source='buyNow'）。
 * 演示环境不校验登录态，也不真实扣款；接后端时把 onSubmit 换成下单 + 支付接口即可。
 */
@Component
export struct CheckoutPage {
  /** 由 Index.pagesMap 用 as CheckoutParam 断言后传入 */
  param: CheckoutParam = { source: 'cart', goodsId: '', spec: '', count: 1 };

  @State lines: CheckoutLine[] = [];
  @State totalCount: number = 0;
  @State goodsAmount: number = 0;
  @State discount: number = 0;
  @State payable: number = 0;
  @State promoLabel: string = '';
  @State selectedPayKey: string = 'wechat';
  @State remark: string = '';
  @State tip: string = '';

  aboutToAppear(): void {
    this.refresh();
  }

  /** 按来源组装结算行，金额与优惠统一在这里算，保证收银台与订单页口径一致 */
  private refresh(): void {
    const repo: AppRepository = AppRepository.getInstance();
    const result: CheckoutLine[] = [];
    if (this.param.source === 'buyNow') {
      const goods: GoodsItem = repo.getGoodsById(this.param.goodsId);
      result.push({
        name: goods.name,
        spec: this.param.spec !== '' ? this.param.spec : goods.spec,
        price: goods.price,
        count: this.param.count >= 1 ? this.param.count : 1,
        shopName: goods.shopName,
        tone: goods.tone
      });
    } else {
      repo.getSelectedCartItems().forEach((item: CartItem): void => {
        result.push({
          name: item.name,
          spec: item.spec,
          price: item.price,
          count: item.count,
          shopName: item.shopName,
          tone: item.tone
        });
      });
    }

    let amount: number = 0;
    let count: number = 0;
    result.forEach((line: CheckoutLine): void => {
      amount = amount + line.price * line.count;
      count = count + line.count;
    });
    const rule: PromoRule = repo.getPromoRule();
    this.lines = result;
    this.totalCount = count;
    this.goodsAmount = amount;
    this.discount = amount >= rule.threshold ? rule.discount : 0;
    this.payable = amount - this.discount;
    this.promoLabel = rule.label;
  }

  private payMethodName(): string {
    const found: PayMethodItem[] = PAY_METHODS.filter(
      (item: PayMethodItem): boolean => item.key === this.selectedPayKey
    );
    return found.length > 0 ? found[0].name : '微信支付';
  }

  private submitLabel(): string {
    if (this.totalCount > 0) {
      return `提交订单(${this.totalCount})`;
    }
    return '提交订单';
  }

  private onSubmit(): void {
    if (this.lines.length === 0) {
      this.tip = '没有可结算的商品，请先去购物车勾选';
      return;
    }
    const orderLines: OrderLine[] = this.lines.map((line: CheckoutLine): OrderLine => {
      return { name: line.name, spec: line.spec, price: line.price, count: line.count };
    });
    AppRepository.getInstance().createOrder(
      orderLines, this.goodsAmount, this.discount, this.payMethodName(), this.remark
    );
    // 清空中间页再进结果页，避免支付成功后按返回又退回收银台重复提交
    AppRouter.clearAndPushSimple(PageNames.ORDER_RESULT);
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
        Text('确认订单')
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

      Scroll() {
        Column() {
          // ---- 收货地址 ----
          Column() {
            Row() {
              Text('收货地址')
                .fontSize($r('app.float.font_size_body'))
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_title'))
              Text('默认')
                .fontSize(11)
                .fontColor($r('app.color.primary'))
                .backgroundColor($r('app.color.primary_light'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(4)
                .margin({ left: 8 })
              Blank()
              Text('›')
                .fontSize(18)
                .fontColor($r('app.color.text_muted'))
            }
            .width('100%')
            Text(`${MOCK_ORDER.receiverName}  ${MOCK_ORDER.receiverPhone}`)
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
              .margin({ top: 12 })
            Text(MOCK_ORDER.receiverAddress)
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_body'))
              .lineHeight(20)
              .width('100%')
              .margin({ top: 6 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)

          // ---- 商品清单 ----
          Column() {
            Text(`商品清单 · 共 ${this.totalCount} 件`)
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            ForEach(this.lines, (line: CheckoutLine): void => {
              Row() {
                ImagePlaceholder({
                  label: line.name,
                  tone: line.tone,
                  heightValue: 56,
                  radius: 8,
                  labelSize: 9
                })
                  .width(56)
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
                  Text(line.shopName)
                    .fontSize(11)
                    .fontColor($r('app.color.text_muted'))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 3 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 10 })
                Column() {
                  Text(formatPrice(line.price))
                    .fontSize($r('app.float.font_size_caption'))
                    .fontColor($r('app.color.text_title'))
                  Text(`×${line.count}`)
                    .fontSize(11)
                    .fontColor($r('app.color.text_muted'))
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.End)
              }
              .width('100%')
              .padding({ top: 10, bottom: 10 })
            }, (line: CheckoutLine): string => `${line.name}_${line.spec}`)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          // ---- 优惠与配送 ----
          Column() {
            Row() {
              Text('优惠券')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
              Blank()
              Text(this.discount > 0
                ? `${this.promoLabel} · 已减 ${formatMoney(this.discount)}`
                : `未达「${this.promoLabel}」门槛`)
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.accent'))
            }
            .width('100%')
            .padding({ top: 6, bottom: 6 })
            Row() {
              Text('配送方式')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
              Blank()
              Text(CHECKOUT_DELIVERY)
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_title'))
            }
            .width('100%')
            .padding({ top: 6, bottom: 6 })
            Row() {
              Text('运费')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
              Blank()
              Text('免运费')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.primary'))
            }
            .width('100%')
            .padding({ top: 6, bottom: 6 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          // ---- 支付方式 ----
          Column() {
            Text('支付方式')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
              .margin({ bottom: 6 })
            ForEach(PAY_METHODS, (item: PayMethodItem): void => {
              Row() {
                Text(item.name.charAt(0))
                  .fontSize(13)
                  .fontColor($r('app.color.bg_card'))
                  .width(28)
                  .height(28)
                  .borderRadius(14)
                  .textAlign(TextAlign.Center)
                  .backgroundColor($r('app.color.primary'))
                Column() {
                  Text(item.name)
                    .fontSize($r('app.float.font_size_caption'))
                    .fontColor($r('app.color.text_title'))
                  Text(item.desc)
                    .fontSize(11)
                    .fontColor($r('app.color.text_muted'))
                    .margin({ top: 3 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 10 })
                Text(this.selectedPayKey === item.key ? '●' : '○')
                  .fontSize(16)
                  .fontColor(this.selectedPayKey === item.key
                    ? $r('app.color.primary') : $r('app.color.text_muted'))
              }
              .width('100%')
              .padding({ top: 9, bottom: 9 })
              .onClick(() => {
                this.selectedPayKey = item.key;
                this.tip = '';
              })
            }, (item: PayMethodItem): string => item.key)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          // ---- 订单备注 ----
          Column() {
            Text('订单备注')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            // $$this 双向绑定时不要再写 onChange，否则会覆盖框架内部绑定回调
            TextInput({ text: $$this.remark, placeholder: '选填：给商家留言（发货时间、包装要求等）' })
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_title'))
              .placeholderColor($r('app.color.text_muted'))
              .backgroundColor($r('app.color.bg_page'))
              .borderRadius(8)
              .padding({ left: 10, right: 10 })
              .height(42)
              .margin({ top: 10 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          // ---- 费用明细 ----
          Column() {
            Text('费用明细')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            this.feeRow('商品金额', formatMoney(this.goodsAmount), false)
            this.feeRow('运费', '免运费', false)
            this.feeRow('优惠', `-${formatMoney(this.discount)}`, false)
            this.feeRow('实付金额', formatMoney(this.payable), true)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          if (this.tip !== '') {
            Text(this.tip)
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.accent'))
              .width('100%')
              .margin({ top: 12 })
          }
          Text('提交订单即表示同意《用户协议》与《隐私政策》 · 演示环境不产生真实扣款')
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 14, bottom: 20 })
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 12 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .width('100%')

      // ---- 底部提交栏 ----
      Row() {
        Column() {
          Text(`实付 ${formatMoney(this.payable)}`)
            .fontSize($r('app.float.font_size_subtitle'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.accent'))
          Text(this.discount > 0 ? `已优惠 ${formatMoney(this.discount)}` : '暂无可用优惠')
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text(this.submitLabel())
          .fontSize($r('app.float.font_size_body'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.bg_card'))
          .backgroundColor($r('app.color.accent'))
          .padding({ left: 26, right: 26, top: 12, bottom: 12 })
          .borderRadius(24)
          .onClick(() => {
            this.onSubmit();
          })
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
