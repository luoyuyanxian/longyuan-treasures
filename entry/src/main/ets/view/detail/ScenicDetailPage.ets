import { ScenicItem, TicketOrderParam } from '../../model/Models';
import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../../utils/AppRouter';
import { formatPrice } from '../../utils/FormatUtil';
import { ImagePlaceholder } from '../Components';
import { ICON_HEART, ICON_HEART_FILL, ICON_BACK, ICON_LOCATION, ICON_CLOCK } from '../../model/UiIcons';
import { ICON_TICKET } from '../../model/MineIcons';

@Component
export struct ScenicDetailPage {
  @State item: ScenicItem = AppRepository.getInstance().getHeroScenic();
  @State favorite: boolean = false;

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
            Text('景点详情')
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.bg_card'))
          }
          .width('100%')
          .padding({ left: 12, right: 12, top: 10, bottom: 10 })

          Stack({ alignContent: Alignment.TopEnd }) {
            ImagePlaceholder({
              label: this.item.imageLabel,
              tone: this.item.tone,
              heightValue: 210,
              radius: 0,
              labelSize: 16,
              imageUrl: this.item.imageUrl
            })
            Row({ space: 6 }) {
              Image(this.favorite ? ICON_HEART_FILL : ICON_HEART)
                .width(16)
                .height(16)
                .objectFit(ImageFit.Contain)
                .fillColor(this.favorite ? $r('app.color.accent') : $r('app.color.text_title'))
              Text(this.favorite ? '已收藏' : '收藏')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor(this.favorite ? $r('app.color.accent') : $r('app.color.text_title'))
            }
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(14)
            .margin({ top: 12, right: 12 })
            .onClick(() => {
              this.favorite = AppRepository.getInstance().toggleFavorite(this.item.id);
            })
          }
          .width('100%')

          Column() {
            Text(this.item.name)
              .fontSize($r('app.float.font_size_title'))
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_title'))
            Text(this.item.level)
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.gold'))
              .margin({ top: 4 })

            this.infoRow(ICON_LOCATION, '地理位置', this.item.location)
            this.infoRow(ICON_CLOCK, '开放时间', this.item.openTime)
            this.infoRow(ICON_TICKET, '门票参考', this.item.ticketNote)

            Text('游玩贴士')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .margin({ top: 14, bottom: 8 })
            ForEach(this.item.tips, (tip: string): void => {
              Text(`· ${tip}`)
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_body'))
                .lineHeight(22)
                .width('100%')
            }, (tip: string): string => tip)

            Text('景点介绍')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .margin({ top: 16, bottom: 8 })
            Text(this.item.intro)
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.text_body'))
              .lineHeight(22)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(16)

          Text('')
            .height(80)
        }
        .width('100%')
        .backgroundColor($r('app.color.bg_card'))
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)

      Row() {
        Column() {
          Text(`${formatPrice(this.item.ticketPrice)} 起`)
            .fontSize($r('app.float.font_size_subtitle'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.accent'))
          Text('门票预订')
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('预订门票')
          .fontSize($r('app.float.font_size_body'))
          .fontColor($r('app.color.bg_card'))
          .backgroundColor($r('app.color.accent'))
          .padding({ left: 26, right: 26, top: 11, bottom: 11 })
          .borderRadius(22)
          .onClick(() => {
            const param: TicketOrderParam = { scenicId: this.item.id };
            AppRouter.push(PageNames.TICKET_ORDER, param);
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 16 })
      .backgroundColor($r('app.color.bg_card'))
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }

  @Builder
  infoRow(icon: Resource, label: string, value: string) {
    Row() {
      Image(icon)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .fillColor($r('app.color.primary'))
        .margin({ right: 8 })
      Text(label)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.text_muted'))
        .width(64)
      Text(value)
        .fontSize($r('app.float.font_size_body'))
        .fontColor($r('app.color.text_title'))
        .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 8, bottom: 8 })
  }
}
