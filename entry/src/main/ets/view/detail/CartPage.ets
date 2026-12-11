import { ShopGroup, CartItem, GoodsItem, CheckoutParam } from '../../model/Models';
import { MOCK_INVALID_CART } from '../../model/MockData';
import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../../utils/AppRouter';
import { formatPrice, formatMoney } from '../../utils/FormatUtil';
import { ImagePlaceholder } from '../Components';

@Component
export struct CartPage {
  @State groups: ShopGroup[] = [];
  @State invalidItems: string[] = [];
  @State recommends: GoodsItem[] = [];
  @State total: number = 0;
  @State discount: number = 0;
  @State selectedCount: number = 0;

  aboutToAppear(): void {
    this.invalidItems = MOCK_INVALID_CART;
    this.recommends = AppRepository.getInstance().getRecommendForCart();
    this.refresh();
  }

  /** 数组元素属性变化不会自动触发 @State 刷新，这里换一个新数组引用强制刷新 */
  private refresh(): void {
    const repo: AppRepository = AppRepository.getInstance();
    this.groups = repo.getCartGroups().slice();
    this.total = repo.getPayable();
    this.discount = repo.getDiscount();
    this.selectedCount = repo.getSelectedCount();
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
        Text('购物车')
          .fontSize($r('app.float.font_size_subtitle'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_title'))
          .margin({ left: 10 })
          .layoutWeight(1)
        Text('编辑')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.primary'))
      }
      .width('100%')
      .padding({ left: 12, right: 16, top: 10, bottom: 10 })
      .backgroundColor($r('app.color.bg_card'))

      Scroll() {
        Column() {
          ForEach(this.groups, (group: ShopGroup): void => {
            Column() {
              Row() {
                Text(this.shopAllSelected(group) ? '✓' : '○')
                  .fontSize(16)
                  .fontColor(this.shopAllSelected(group) ? $r('app.color.bg_card') : $r('app.color.text_muted'))
                  .backgroundColor(this.shopAllSelected(group) ? $r('app.color.primary') : $r('app.color.bg_page'))
                  .width(22)
                  .height(22)
                  .borderRadius(11)
                  .textAlign(TextAlign.Center)
                  .onClick(() => {
                    AppRepository.getInstance().toggleShopItems(group.shopId, !this.shopAllSelected(group));
                    this.refresh();
                  })
                Text(group.shopName)
                  .fontSize($r('app.float.font_size_body'))
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_title'))
                  .margin({ left: 10 })
                Blank()
                Text('选择')
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.text_muted'))
              }
              .width('100%')

              ForEach(group.items, (item: CartItem): void => {
                Row() {
                  Text(item.selected ? '✓' : '○')
                    .fontSize(14)
                    .fontColor(item.selected ? $r('app.color.bg_card') : $r('app.color.text_muted'))
                    .backgroundColor(item.selected ? $r('app.color.primary') : $r('app.color.bg_page'))
                    .width(20)
                    .height(20)
                    .borderRadius(10)
                    .textAlign(TextAlign.Center)
                    .onClick(() => {
                      AppRepository.getInstance().toggleCartItem(item.id);
                      this.refresh();
                    })

                  ImagePlaceholder({
                    label: item.name,
                    tone: item.tone,
                    heightValue: 64,
                    radius: 8,
                    labelSize: 10
                  })
                  .width(64)
                  .margin({ left: 10 })

                  Column() {
                    Text(item.name)
                      .fontSize($r('app.float.font_size_caption'))
                      .fontColor($r('app.color.text_title'))
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(item.spec)
                      .fontSize(11)
                      .fontColor($r('app.color.text_muted'))
                      .margin({ top: 3 })
                    Row() {
                      Text(formatPrice(item.price))
                        .fontSize($r('app.float.font_size_body'))
                        .fontWeight(FontWeight.Medium)
                        .fontColor($r('app.color.accent'))
                      Blank()
                      Text('−')
                        .fontSize(15)
                        .fontColor($r('app.color.primary'))
                        .padding({ left: 6, right: 6 })
                        .onClick(() => {
                          AppRepository.getInstance().changeItemCount(item.id, -1);
                          this.refresh();
                        })
                      Text(`${item.count}`)
                        .fontSize($r('app.float.font_size_caption'))
                        .fontColor($r('app.color.text_title'))
                      Text('+')
                        .fontSize(15)
                        .fontColor($r('app.color.primary'))
                        .padding({ left: 6, right: 6 })
                        .onClick(() => {
                          AppRepository.getInstance().changeItemCount(item.id, 1);
                          this.refresh();
                        })
                    }
                    .width('100%')
                    .margin({ top: 6 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  .margin({ left: 10 })
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
                .padding({ top: 10, bottom: 10 })
              }, (item: CartItem): string => item.id)

              Text(group.promotion)
                .fontSize(11)
                .fontColor($r('app.color.accent'))
                .backgroundColor($r('app.color.accent_light'))
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                .borderRadius(6)
                .width('100%')
                .margin({ top: 6 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(14)
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(12)
            .margin({ bottom: 12 })
          }, (group: ShopGroup): string => group.shopId)

          Column() {
            Row() {
              Text('失效商品')
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_muted'))
              Text(`${this.invalidItems.length} 件`)
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
                .margin({ left: 6 })
              Blank()
              Text('清空')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.primary'))
            }
            .width('100%')
            ForEach(this.invalidItems, (item: string): void => {
              Text(item)
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
                .width('100%')
                .padding({ top: 8, bottom: 4 })
            }, (item: string): string => item)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(12)
          .margin({ bottom: 12 })

          Row() {
            Text('猜你喜欢')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
            Blank()
            Text('换一批')
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.primary'))
          }
          .width('100%')
          .padding({ left: 4, right: 4, bottom: 10 })

          Row({ space: 8 }) {
            ForEach(this.recommends, (item: GoodsItem): void => {
              Column() {
                ImagePlaceholder({
                  label: item.imageLabel,
                  tone: item.tone,
                  heightValue: 80,
                  labelSize: 10,
                  imageUrl: item.imageUrl
                })
                Text(item.name)
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.text_title'))
                  .margin({ top: 5 })
                Text(formatPrice(item.price))
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.accent'))
                  .margin({ top: 3 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .padding(8)
              .backgroundColor($r('app.color.bg_card'))
              .borderRadius(10)
              .onClick(() => {
                AppRouter.push(PageNames.GOODS_DETAIL, item);
              })
            }, (item: GoodsItem): string => item.id)
          }
          .width('100%')

          Text(`已展示全部 ${this.recommends.length} 件好物`)
            .fontSize($r('app.float.font_size_caption'))
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 10, bottom: 12 })
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 12 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .width('100%')

      Row() {
        Text('全选')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.text_body'))
          .margin({ right: 10 })
        Column() {
          Text(`合计 ${formatMoney(this.total)}`)
            .fontSize($r('app.float.font_size_body'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.accent'))
          Text(`已优惠 ${formatMoney(this.discount)}`)
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text(`结算(${this.selectedCount})`)
          .fontSize($r('app.float.font_size_body'))
          .fontColor($r('app.color.bg_card'))
          .backgroundColor($r('app.color.accent'))
          .padding({ left: 24, right: 24, top: 11, bottom: 11 })
          .borderRadius(22)
          .onClick(() => {
            if (this.selectedCount === 0) {
              return;
            }
            const param: CheckoutParam = {
              source: 'cart',
              goodsId: '',
              spec: '',
              count: this.selectedCount
            };
            AppRouter.push(PageNames.CHECKOUT, param);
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

  private shopAllSelected(group: ShopGroup): boolean {
    let all: boolean = true;
    group.items.forEach((item: CartItem): void => {
      if (item.valid && !item.selected) {
        all = false;
      }
    });
    return all;
  }
}
