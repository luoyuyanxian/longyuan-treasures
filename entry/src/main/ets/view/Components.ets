import { ScenicItem, GoodsItem } from '../model/Models';
import { HERO_SCENIC, MOCK_GOODS } from '../model/MockData';
import { formatPrice } from '../utils/FormatUtil';

/**
 * 可复用 UI 片段集中放在这里。
 * 图片位：优先显示 imageUrl 真图（网络图片），为空或加载失败时回落「色块 + 名称」占位，
 * 保证没有网络/没配置图片资源时页面也不会破版。
 */
@Component
export struct ImagePlaceholder {
  label: string = '';
  tone: string = '#E8DFC9';
  heightValue: number = 120;
  radius: number = 12;
  labelSize: number = 13;
  /** 真图 URL；为空时显示色块占位 */
  imageUrl: string = '';

  build() {
    Stack({ alignContent: Alignment.Center }) {
      if (this.imageUrl !== '') {
        Image(this.imageUrl)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .borderRadius(this.radius)
      } else {
        // 无图 URL 时才显示名称占位，避免真图被文字盖住
        Text(this.label)
          .fontSize(this.labelSize)
          .fontColor($r('app.color.text_body'))
          .opacity(0.75)
          .textAlign(TextAlign.Center)
          .padding(8)
      }
    }
    .width('100%')
    .height(this.heightValue)
    .backgroundColor(this.tone)
    .borderRadius(this.radius)
  }
}

@Component
export struct SectionHeader {
  title: string = '';
  actionText: string = '';
  onAction: () => void = () => {};

  build() {
    Row() {
      Text(this.title)
        .fontSize($r('app.float.font_size_subtitle'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_title'))
      Blank()
      Text(this.actionText)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.primary'))
        .onClick(() => {
          this.onAction();
        })
    }
    .width('100%')
    .padding({ left: 4, right: 4, top: 4, bottom: 10 })
  }
}

@Component
export struct TagChip {
  text: string = '';

  build() {
    Text(this.text)
      .fontSize(11)
      .fontColor($r('app.color.primary'))
      .backgroundColor($r('app.color.primary_light'))
      .padding({ left: 8, right: 8, top: 3, bottom: 3 })
      .borderRadius(6)
  }
}

@Component
export struct ScenicCard {
  item: ScenicItem = HERO_SCENIC;
  imageHeight: number = 120;
  onTap: () => void = () => {};

  build() {
    Column() {
      ImagePlaceholder({
        label: this.item.imageLabel,
        tone: this.item.tone,
        heightValue: this.imageHeight,
        imageUrl: this.item.imageUrl
      })
      Text(this.item.name)
        .fontSize($r('app.float.font_size_body'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_title'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 8 })
      Text(this.item.summary)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.text_muted'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 4 })
      Row() {
        Text(this.item.city)
          .fontSize(11)
          .fontColor($r('app.color.primary'))
        if (this.item.tag !== '') {
          TagChip({ text: this.item.tag })
        }
      }
      .margin({ top: 6 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(10)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(12)
    .onClick(() => {
      this.onTap();
    })
  }
}

@Component
export struct GoodsCard {
  item: GoodsItem = MOCK_GOODS[0];
  imageHeight: number = 110;
  showAdd: boolean = true;
  onTap: () => void = () => {};
  onAdd: () => void = () => {};

  build() {
    Column() {
      ImagePlaceholder({
        label: this.item.imageLabel,
        tone: this.item.tone,
        heightValue: this.imageHeight,
        imageUrl: this.item.imageUrl
      })
      Text(this.item.name)
        .fontSize($r('app.float.font_size_body'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_title'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 8 })
      Text(this.item.origin)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.text_muted'))
        .margin({ top: 3 })
      Row() {
        Text(formatPrice(this.item.price))
          .fontSize($r('app.float.font_size_price'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.accent'))
        Blank()
        if (this.showAdd) {
          Text('加购')
            .fontSize(11)
            .fontColor($r('app.color.bg_card'))
            .backgroundColor($r('app.color.primary'))
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .borderRadius(12)
            .onClick(() => {
              this.onAdd();
            })
        }
      }
      .width('100%')
      .margin({ top: 6 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(10)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(12)
    .onClick(() => {
      this.onTap();
    })
  }
}
