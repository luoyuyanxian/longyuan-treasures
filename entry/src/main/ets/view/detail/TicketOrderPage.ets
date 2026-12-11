import {
  ScenicItem, TicketOrderParam, TicketTypeItem, TicketSubmitParam, PayMethodItem
} from '../../model/Models';
import {
  TICKET_DATES, TICKET_NOTICES, TICKET_DEFAULT_NAME, TICKET_DEFAULT_PHONE, PAY_METHODS
} from '../../model/MockData';
import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../../utils/AppRouter';
import { formatPrice, formatMoney, maskPhone } from '../../utils/FormatUtil';
import { ImagePlaceholder } from '../Components';

/**
 * 门票下单页（设计稿未给出此页，按同一套视觉 token 补齐）
 * 入口：景点详情页「预订门票」；提交后清空中间页进入订单详情页（门票态）。
 * 演示环境不校验登录态、不真实扣款；接后端时把 onSubmit 换成门票下单 + 支付接口即可。
 */
@Component
export struct TicketOrderPage {
  /** 由 Index.pagesMap 用 as TicketOrderParam 断言后传入 */
  param: TicketOrderParam = { scenicId: 's_mingsha' };

  @State scenic: ScenicItem = AppRepository.getInstance().getHeroScenic();
  @State ticketTypes: TicketTypeItem[] = [];
  @State selectedTypeKey: string = 'adult';
  @State selectedDate: string = '';
  @State count: number = 1;
  @State contactName: string = TICKET_DEFAULT_NAME;
  @State contactPhone: string = TICKET_DEFAULT_PHONE;
  @State selectedPayKey: string = 'wechat';
  @State remark: string = '';
  @State tip: string = '';

  aboutToAppear(): void {
    this.scenic = AppRepository.getInstance().getScenicById(this.param.scenicId);
    this.ticketTypes = this.buildTicketTypes();
    this.selectedDate = TICKET_DATES[0];
  }

  /** 票种价格跟着景点门票价走：成人票=原票价，学生票=半价，儿童票免票 */
  private buildTicketTypes(): TicketTypeItem[] {
    const base: number = this.scenic.ticketPrice;
    const adult: TicketTypeItem = {
      key: 'adult', name: '成人票', desc: '含景区观光车 · 当日有效', price: base
    };
    const student: TicketTypeItem = {
      key: 'student', name: '学生票', desc: '凭有效学生证入园', price: Math.round(base / 2)
    };
    const child: TicketTypeItem = {
      key: 'child', name: '儿童票', desc: '1.2m 以下儿童免票', price: 0
    };
    const result: TicketTypeItem[] = [adult, student, child];
    return result;
  }

  private selectedType(): TicketTypeItem {
    const found: TicketTypeItem[] = this.ticketTypes.filter(
      (item: TicketTypeItem): boolean => item.key === this.selectedTypeKey
    );
    if (found.length > 0) {
      return found[0];
    }
    // 兜底：aboutToAppear 已生成票种，这里只在极端时序下避免取到空数组下标
    const fallback: TicketTypeItem = {
      key: 'adult', name: '成人票', desc: '含景区观光车 · 当日有效', price: this.scenic.ticketPrice
    };
    return fallback;
  }

  private unitPrice(): number {
    return this.selectedType().price;
  }

  private totalAmount(): number {
    return this.unitPrice() * this.count;
  }

  private payMethodName(): string {
    const found: PayMethodItem[] = PAY_METHODS.filter(
      (item: PayMethodItem): boolean => item.key === this.selectedPayKey
    );
    return found.length > 0 ? found[0].name : '微信支付';
  }

  private phoneValid(): boolean {
    return this.contactPhone.length === 11 && this.contactPhone.charAt(0) === '1';
  }

  private onSubmit(): void {
    if (this.selectedDate === '') {
      this.tip = '请先选择游玩日期';
      return;
    }
    if (this.contactName.trim() === '') {
      this.tip = '请填写联系人姓名';
      return;
    }
    if (!this.phoneValid()) {
      this.tip = '请填写正确的 11 位手机号';
      return;
    }
    const submit: TicketSubmitParam = {
      scenicName: this.scenic.name,
      location: this.scenic.location,
      ticketName: this.selectedType().name,
      ticketPrice: this.unitPrice(),
      count: this.count,
      visitDate: this.selectedDate,
      payMethod: this.payMethodName(),
      contactName: this.contactName,
      contactPhone: maskPhone(this.contactPhone),
      note: this.remark
    };
    AppRepository.getInstance().createTicketOrder(submit);
    // 清空中间页再进结果页，避免返回时退回下单页重复提交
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
        Text('门票预订')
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
          // ---- 景点信息 ----
          Row() {
            ImagePlaceholder({
              label: this.scenic.imageLabel,
              tone: this.scenic.tone,
              heightValue: 64,
              radius: 8,
              labelSize: 9,
              imageUrl: this.scenic.imageUrl
            })
              .width(64)
            Column() {
              Text(this.scenic.name)
                .fontSize($r('app.float.font_size_body'))
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_title'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(this.scenic.level)
                .fontSize(11)
                .fontColor($r('app.color.gold'))
                .margin({ top: 4 })
              Text(`开放时间 ${this.scenic.openTime}`)
                .fontSize(11)
                .fontColor($r('app.color.text_muted'))
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 12 })
          }
          .width('100%')
          .padding(14)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)

          // ---- 游玩日期：Flex 标签流 ----
          Column() {
            Text('游玩日期')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            Flex({ direction: FlexDirection.Row, wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
              ForEach(TICKET_DATES, (date: string): void => {
                Text(date)
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor(this.selectedDate === date ? $r('app.color.bg_card') : $r('app.color.text_body'))
                  .backgroundColor(this.selectedDate === date ? $r('app.color.primary') : $r('app.color.bg_page'))
                  .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                  .borderRadius(8)
                  .margin({ right: 8, top: 10 })
                  .onClick(() => {
                    this.selectedDate = date;
                    this.tip = '';
                  })
              }, (date: string): string => date)
            }
            .width('100%')
            .margin({ top: 2 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          // ---- 票种选择 ----
          Column() {
            Text('选择票种')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            ForEach(this.ticketTypes, (item: TicketTypeItem): void => {
              Row() {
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
                Text(item.price === 0 ? '免费' : formatPrice(item.price))
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.accent'))
                  .margin({ right: 10 })
                Text(this.selectedTypeKey === item.key ? '●' : '○')
                  .fontSize(16)
                  .fontColor(this.selectedTypeKey === item.key
                    ? $r('app.color.primary') : $r('app.color.text_muted'))
              }
              .width('100%')
              .padding({ top: 10, bottom: 10 })
              .onClick(() => {
                this.selectedTypeKey = item.key;
                this.tip = '';
              })
            }, (item: TicketTypeItem): string => item.key)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          // ---- 数量 ----
          Row() {
            Text('购票张数')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .layoutWeight(1)
            Text('−')
              .fontSize(18)
              .fontColor(this.count > 1 ? $r('app.color.primary') : $r('app.color.text_muted'))
              .padding({ left: 12, right: 12, top: 2, bottom: 2 })
              .onClick(() => {
                this.count = this.count > 1 ? this.count - 1 : 1;
              })
            Text(`${this.count}`)
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.text_title'))
              .margin({ left: 10, right: 10 })
            Text('+')
              .fontSize(18)
              .fontColor($r('app.color.primary'))
              .padding({ left: 12, right: 12, top: 2, bottom: 2 })
              .onClick(() => {
                this.count = this.count + 1;
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          // ---- 联系人 ----
          Column() {
            Text('入园联系人')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            // $$this 双向绑定时不要再写 onChange，否则会覆盖框架内部绑定回调
            TextInput({ text: $$this.contactName, placeholder: '请填写姓名' })
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_title'))
              .placeholderColor($r('app.color.text_muted'))
              .backgroundColor($r('app.color.bg_page'))
              .borderRadius(8)
              .padding({ left: 10, right: 10 })
              .height(42)
              .margin({ top: 10 })
            TextInput({ text: $$this.contactPhone, placeholder: '请填写手机号，用于接收电子票' })
              .type(InputType.Number)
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
            TextInput({ text: $$this.remark, placeholder: '选填：特殊需求或同行说明' })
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
            this.feeRow('票种单价', formatMoney(this.unitPrice()), false)
            this.feeRow('购票张数', `${this.count} 张`, false)
            this.feeRow('优惠', '门票不参与商城满减', false)
            this.feeRow('实付金额', formatMoney(this.totalAmount()), true)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(14)
          .margin({ top: 12 })

          // ---- 预订须知 ----
          Column() {
            Text('预订须知')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            ForEach(TICKET_NOTICES, (notice: string): void => {
              Text(`· ${notice}`)
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_body'))
                .lineHeight(20)
                .width('100%')
                .margin({ top: 6 })
            }, (notice: string): string => notice)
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
          Text(`实付 ${formatMoney(this.totalAmount())}`)
            .fontSize($r('app.float.font_size_subtitle'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.accent'))
          Text(`${this.selectedType().name} · ${this.count} 张`)
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text(`提交订单(${this.count})`)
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
