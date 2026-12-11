import { GoodsItem, CheckoutParam } from '../../model/Models';
import {
  DETAIL_GOODS, DETAIL_ORIGINAL_PRICE, DETAIL_SOLD_COUNT, DETAIL_SPECS, DETAIL_TAGS
} from '../../model/MockData';
import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../../utils/AppRouter';
import { formatPrice } from '../../utils/FormatUtil';
import { ImagePlaceholder } from '../Components';
import { ICON_HEART, ICON_HEART_FILL, ICON_BACK } from '../../model/UiIcons';
import { ICON_SERVICE } from '../../model/MineIcons';

@Component
export struct GoodsDetailPage {
  @State item: GoodsItem = DETAIL_GOODS;
  @State selectedSpec: string = '500g 礼盒';
  @State count: number = 1;
  @State favorite: boolean = false;
  @State detailTab: string = '商品详情';

  aboutToAppear(): void {
    this.favorite = AppRepository.getInstance().isFavorite(this.item.id);
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Scroll() {
        Column() {
          Row() {
            Image(ICON_BACK)
              .width(22)
              .height(22)
              .objectFit(ImageFit.Contain)
              .fillColor($r('app.color.bg_card'))
              .padding(7)
              .backgroundColor($r('app.color.primary'))
              .borderRadius(18)
              .onClick(() => {
                AppRouter.back();
              })
            Blank()
            Text('商品详情')
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.bg_card'))
          }
          .width('100%')
          .padding({ left: 12, right: 12, top: 10, bottom: 10 })

          ImagePlaceholder({
            label: this.item.imageLabel,
            tone: this.item.tone,
            heightValue: 220,
            radius: 0,
            labelSize: 16,
            imageUrl: this.item.imageUrl
          })

          Column() {
            Row() {
              Text(formatPrice(this.item.price))
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.accent'))
              Text(formatPrice(DETAIL_ORIGINAL_PRICE))
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
                .decoration({ type: TextDecorationType.LineThrough })
                .margin({ left: 8 })
              Text(`省 ${DETAIL_ORIGINAL_PRICE - this.item.price} 元`)
                .fontSize(11)
                .fontColor($r('app.color.accent'))
                .backgroundColor($r('app.color.accent_light'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(4)
                .margin({ left: 8 })
              Blank()
              Text(`已售 ${DETAIL_SOLD_COUNT} 件`)
                .fontSize(11)
                .fontColor($r('app.color.text_muted'))
            }
            .width('100%')

            Text(this.item.name)
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_title'))
              .margin({ top: 12 })
            Text('七里河九年生 · 瓣大肉厚 · 生食脆甜回甘')
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_muted'))
              .margin({ top: 6 })

            Row({ space: 6 }) {
              ForEach(DETAIL_TAGS, (tag: string): void => {
                Text(tag)
                  .fontSize(11)
                  .fontColor($r('app.color.primary'))
                  .backgroundColor($r('app.color.primary_light'))
                  .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  .borderRadius(4)
              }, (tag: string): string => tag)
            }
            .width('100%')
            .margin({ top: 10 })

            Row() {
              Text('选择规格')
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_body'))
              Blank()
              Text(`数量 ${this.count}`)
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
            }
            .width('100%')
            .margin({ top: 16 })

            Row({ space: 8 }) {
              ForEach(DETAIL_SPECS, (spec: string): void => {
                Text(spec)
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor(this.selectedSpec === spec ? $r('app.color.bg_card') : $r('app.color.text_body'))
                  .backgroundColor(this.selectedSpec === spec ? $r('app.color.primary') : $r('app.color.bg_page'))
                  .padding({ left: 12, right: 12, top: 7, bottom: 7 })
                  .borderRadius(8)
                  .onClick(() => {
                    this.selectedSpec = spec;
                  })
              }, (spec: string): string => spec)
            }
            .width('100%')
            .margin({ top: 10 })

            Row() {
              Text('数量')
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_body'))
              Blank()
              Text('−')
                .fontSize(18)
                .fontColor($r('app.color.primary'))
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
            .margin({ top: 12 })

            Row() {
              Text(this.item.shopName)
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_title'))
              Blank()
              Text('进店 ›')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.primary'))
            }
            .width('100%')
            .padding({ top: 14, bottom: 14 })

            Row() {
              Text('商品详情')
                .fontSize($r('app.float.font_size_body'))
                .fontColor(this.detailTab === '商品详情' ? $r('app.color.primary') : $r('app.color.text_muted'))
                .onClick(() => {
                  this.detailTab = '商品详情';
                })
              Text('图文详情')
                .fontSize($r('app.float.font_size_body'))
                .fontColor(this.detailTab === '图文详情' ? $r('app.color.primary') : $r('app.color.text_muted'))
                .margin({ left: 20 })
                .onClick(() => {
                  this.detailTab = '图文详情';
                })
            }
            .width('100%')
            .margin({ top: 6, bottom: 12 })

            Text('产地故事')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
            Text('兰州七里河地处黄河阶地，海拔约 1700 米，昼夜温差大、日照足。旱地培土种满九年才起收，瓣厚汁足，生吃脆甜。')
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.text_body'))
              .lineHeight(22)
              .margin({ top: 8 })

            Text('营养成分 · 每 100g')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .margin({ top: 16 })
            Text('292 kJ 热量 · 3.1 g 蛋白质 · 18 mg 维生素C · 1.7 g 膳食纤维')
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.text_body'))
              .lineHeight(22)
              .margin({ top: 8 })

            Text('食用方式')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .margin({ top: 16 })
            Text('洗净掰瓣，沸水焯 30 秒后清炒，脆甜最鲜；与蜂蜜同蒸 20 分钟，绵糯回甘；与银耳、莲子同煮成甜汤，清润不腻。')
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.text_body'))
              .lineHeight(22)
              .margin({ top: 8 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))

          Text('')
            .height(80)
        }
        .width('100%')
        .backgroundColor($r('app.color.bg_card'))
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)

      Row({ space: 8 }) {
        Column() {
          Image(ICON_SERVICE)
            .width(22)
            .height(22)
            .objectFit(ImageFit.Contain)
            .fillColor($r('app.color.text_muted'))
          Text('客服')
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 3 })
        }
        .width(44)
        Column() {
          Image(this.favorite ? ICON_HEART_FILL : ICON_HEART)
            .width(22)
            .height(22)
            .objectFit(ImageFit.Contain)
            .fillColor(this.favorite ? $r('app.color.accent') : $r('app.color.text_muted'))
          Text(this.favorite ? '已收藏' : '收藏')
            .fontSize(11)
            .fontColor(this.favorite ? $r('app.color.accent') : $r('app.color.text_muted'))
            .margin({ top: 3 })
        }
        .width(44)
        .onClick(() => {
          this.favorite = AppRepository.getInstance().toggleFavorite(this.item.id);
        })
        Text('加入购物车')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.bg_card'))
          .backgroundColor($r('app.color.primary'))
          .padding({ left: 16, right: 16, top: 11, bottom: 11 })
          .borderRadius(20)
          .onClick(() => {
            AppRepository.getInstance().addToCart(this.item);
            AppRouter.pushSimple(PageNames.CART);
          })
        Text('立即购买')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.bg_card'))
          .backgroundColor($r('app.color.accent'))
          .padding({ left: 18, right: 18, top: 11, bottom: 11 })
          .borderRadius(20)
          .onClick(() => {
            const param: CheckoutParam = {
              source: 'buyNow',
              goodsId: this.item.id,
              spec: this.selectedSpec,
              count: this.count
            };
            AppRouter.push(PageNames.CHECKOUT, param);
          })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 10, bottom: 16 })
      .backgroundColor($r('app.color.bg_card'))
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
