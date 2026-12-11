import {
  ScenicItem, OrderInfo, OrderLine, AddressItem, FaqItem, MineInfoParam
} from '../../model/Models';
import {
  MOCK_ADDRESS, SERVICE_HOURS, SERVICE_PHONE, SERVICE_FAQS, APP_VERSION, SETTINGS_NOTES
} from '../../model/MockData';
import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../../utils/AppRouter';
import { formatMoney } from '../../utils/FormatUtil';
import { ImagePlaceholder } from '../Components';

/**
 * 「我的」页功能项落地页（设计稿未给出这些页，按同一套视觉 token 补齐）
 * 5 个入口共用本页，通过 MineInfoParam.key 切换内容：
 * 「我的收藏」「我的行程」读 repository 真实数据并可继续进详情，
 * 「收货地址」「在线客服」「帮助与设置」展示轻量内容与演示说明。
 */
@Component
export struct MineInfoPage {
  /** 由 Index.pagesMap 用 as MineInfoParam 断言后传入 */
  param: MineInfoParam = { key: '' };
  /** 键名与 AppRepository 的 KEY_LOGGED_IN 一致，用于设置页的退出登录入口 */
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @State favorites: ScenicItem[] = [];
  @State trips: OrderInfo[] = [];
  @State faqs: FaqItem[] = SERVICE_FAQS;
  @State notes: string[] = SETTINGS_NOTES;
  @State address: AddressItem = MOCK_ADDRESS;

  aboutToAppear(): void {
    const repo: AppRepository = AppRepository.getInstance();
    this.favorites = repo.getFavoriteScenics();
    this.trips = repo.getTicketTrips();
  }

  private title(): string {
    if (this.param.key === 'favorites') {
      return '我的收藏';
    }
    if (this.param.key === 'trips') {
      return '我的行程';
    }
    if (this.param.key === 'address') {
      return '收货地址';
    }
    if (this.param.key === 'service') {
      return '在线客服';
    }
    if (this.param.key === 'settings') {
      return '帮助与设置';
    }
    return '我的';
  }

  private subtitle(): string {
    if (this.param.key === 'favorites') {
      return `已收藏 ${this.favorites.length} 处景点 · 点卡片可查看景点详情`;
    }
    if (this.param.key === 'trips') {
      return `共 ${this.trips.length} 条行程 · 由门票订单自动生成`;
    }
    if (this.param.key === 'address') {
      return '用于特产订单配送';
    }
    if (this.param.key === 'service') {
      return '常见问题与联系方式';
    }
    return '应用信息与演示说明';
  }

  private onCancelFavorite(id: string): void {
    const repo: AppRepository = AppRepository.getInstance();
    repo.toggleFavorite(id);
    // getFavoriteScenics 返回的是 filter 出的新数组，重新赋值即可触发 @State 刷新
    this.favorites = repo.getFavoriteScenics();
  }

  /** 点行程卡片进订单详情，复用订单列表页已有的「查看态」机制 */
  private onTripTap(order: OrderInfo): void {
    AppRepository.getInstance().setViewingOrder(order);
    AppRouter.pushSimple(PageNames.ORDER_RESULT);
  }

  private lineCount(order: OrderInfo): number {
    let total: number = 0;
    order.lines.forEach((line: OrderLine): void => {
      total = total + line.count;
    });
    return total;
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
        Text(this.title())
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
          Text(this.subtitle())
            .fontSize($r('app.float.font_size_caption'))
            .fontColor($r('app.color.text_muted'))
            .width('100%')
            .margin({ top: 2, bottom: 12 })

          if (this.param.key === 'favorites') {
            this.favoritesBlock()
          } else if (this.param.key === 'trips') {
            this.tripsBlock()
          } else if (this.param.key === 'address') {
            this.addressBlock()
          } else if (this.param.key === 'service') {
            this.serviceBlock()
          } else if (this.param.key === 'settings') {
            this.settingsBlock()
          }

          Text('演示环境 · 内容来自本地演示数据')
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 20, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 12 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }

  /** 通用「标签 + 值」信息行 */
  @Builder
  infoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.text_muted'))
        .width(76)
      Text(value)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.text_title'))
        .layoutWeight(1)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .padding({ top: 9, bottom: 9 })
  }

  @Builder
  emptyBlock(title: string, hint: string) {
    Column() {
      Text(title)
        .fontSize($r('app.float.font_size_body'))
        .fontColor($r('app.color.text_muted'))
      Text(hint)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.text_muted'))
        .margin({ top: 8 })
    }
    .width('100%')
    .padding({ top: 60, bottom: 60 })
    .alignItems(HorizontalAlign.Center)
  }

  /** 我的收藏：真实景点数据，可取消收藏、进景点详情 */
  @Builder
  favoritesBlock() {
    Column() {
      if (this.favorites.length === 0) {
        this.emptyBlock('还没有收藏的景点', '在景点详情页点心形即可加入收藏')
      }
      ForEach(this.favorites, (item: ScenicItem): void => {
        Row() {
          Column() {
            ImagePlaceholder({
              label: item.imageLabel,
              tone: item.tone,
              heightValue: 72,
              radius: 8,
              labelSize: 10,
              imageUrl: item.imageUrl
            })
          }
          .width(84)

          Column() {
            Text(item.name)
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(`${item.city} · ${item.level}`)
              .fontSize(11)
              .fontColor($r('app.color.text_muted'))
              .margin({ top: 4 })
            Text(item.ticketNote)
              .fontSize(11)
              .fontColor($r('app.color.accent'))
              .margin({ top: 4 })
            Text('取消收藏')
              .fontSize(11)
              .fontColor($r('app.color.primary'))
              .backgroundColor($r('app.color.primary_light'))
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .borderRadius(12)
              .margin({ top: 8 })
              .onClick(() => {
                this.onCancelFavorite(item.id);
              })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 12 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .padding(12)
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius(14)
        .margin({ top: 10 })
        .onClick(() => {
          AppRouter.push(PageNames.SCENIC_DETAIL, item);
        })
      }, (item: ScenicItem): string => item.id)
    }
    .width('100%')
  }

  /** 我的行程：由门票订单派生，点卡片进订单详情 */
  @Builder
  tripsBlock() {
    Column() {
      if (this.trips.length === 0) {
        this.emptyBlock('暂无行程', '预订景点门票后会自动出现在这里')
      }
      ForEach(this.trips, (order: OrderInfo): void => {
        Column() {
          Row() {
            Text(order.lines.length > 0 ? order.lines[0].name : '景点门票')
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(order.status)
              .fontSize(11)
              .fontColor($r('app.color.accent'))
              .backgroundColor($r('app.color.accent_light'))
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .borderRadius(6)
          }
          .width('100%')

          Text(`游玩日期 ${order.visitDate}`)
            .fontSize($r('app.float.font_size_caption'))
            .fontColor($r('app.color.primary'))
            .width('100%')
            .margin({ top: 10 })
          Text(`共 ${this.lineCount(order)} 张 · 实付 ${formatMoney(order.paidAmount)}`)
            .fontSize(11)
            .fontColor($r('app.color.text_body'))
            .width('100%')
            .margin({ top: 6 })

          Divider()
            .color($r('app.color.divider'))
            .strokeWidth(0.5)

          Row() {
            Text(`订单号 ${order.orderId}`)
              .fontSize(11)
              .fontColor($r('app.color.text_muted'))
            Blank()
            Text('查看详情 ›')
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.primary'))
          }
          .width('100%')
          .margin({ top: 10 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius(14)
        .margin({ top: 10 })
        .onClick(() => {
          this.onTripTap(order);
        })
      }, (order: OrderInfo): string => order.orderId)
    }
    .width('100%')
  }

  /** 收货地址：演示环境只有一条默认地址 */
  @Builder
  addressBlock() {
    Column() {
      Column() {
        Row() {
          Text('常用收货地址')
            .fontSize($r('app.float.font_size_body'))
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_title'))
            .layoutWeight(1)
          Text(this.address.tag)
            .fontSize(11)
            .fontColor($r('app.color.primary'))
            .backgroundColor($r('app.color.primary_light'))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(6)
        }
        .width('100%')

        Text(`${this.address.name}  ${this.address.phone}`)
          .fontSize($r('app.float.font_size_body'))
          .fontColor($r('app.color.text_title'))
          .width('100%')
          .margin({ top: 12 })
        Text(this.address.detail)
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

      Text('演示环境仅展示默认地址，暂不支持新增与编辑')
        .fontSize(11)
        .fontColor($r('app.color.text_muted'))
        .width('100%')
        .margin({ top: 12 })
        .textAlign(TextAlign.Center)
    }
    .width('100%')
  }

  /** 在线客服：工作时间、电话与常见问题 */
  @Builder
  serviceBlock() {
    Column() {
      Column() {
        this.infoRow('服务时间', SERVICE_HOURS)
        this.infoRow('客服热线', SERVICE_PHONE)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.bg_card'))
      .borderRadius(14)

      Text('常见问题')
        .fontSize($r('app.float.font_size_subtitle'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_title'))
        .width('100%')
        .margin({ top: 20, bottom: 10 })

      ForEach(this.faqs, (faq: FaqItem): void => {
        Column() {
          Text(`Q  ${faq.question}`)
            .fontSize($r('app.float.font_size_caption'))
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_title'))
            .width('100%')
          Text(faq.answer)
            .fontSize($r('app.float.font_size_caption'))
            .fontColor($r('app.color.text_body'))
            .lineHeight(20)
            .width('100%')
            .margin({ top: 6 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius(12)
        .margin({ top: 8 })
      }, (faq: FaqItem): string => faq.question)
    }
    .width('100%')
  }

  /** 帮助与设置：版本、演示说明、退出登录 */
  @Builder
  settingsBlock() {
    Column() {
      Column() {
        this.infoRow('当前版本', APP_VERSION)
        this.infoRow('应用名称', '陇原风物')
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.bg_card'))
      .borderRadius(14)

      Text('演示说明')
        .fontSize($r('app.float.font_size_subtitle'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_title'))
        .width('100%')
        .margin({ top: 20, bottom: 10 })

      Column() {
        ForEach(this.notes, (note: string): void => {
          Row() {
            Text('·')
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.primary'))
              .margin({ right: 8 })
            Text(note)
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_body'))
              .lineHeight(20)
              .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .padding({ top: 8, bottom: 8 })
        }, (note: string): string => note)
      }
      .width('100%')
      .padding(14)
      .backgroundColor($r('app.color.bg_card'))
      .borderRadius(14)

      if (this.isLoggedIn) {
        Text('退出登录')
          .fontSize($r('app.float.font_size_body'))
          .fontColor($r('app.color.accent'))
          .width('100%')
          .height(46)
          .textAlign(TextAlign.Center)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(12)
          .margin({ top: 20 })
          .onClick(() => {
            AppRepository.logout();
            AppRouter.back();
          })
      }
    }
    .width('100%')
  }
}
