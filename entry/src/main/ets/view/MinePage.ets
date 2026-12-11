import {
  UserInfo, GoodsItem, OrderStatusItem, MineFunctionItem, OrderListParam, MineInfoParam
} from '../model/Models';
import { ORDER_STATUSES, MINE_FUNCTIONS } from '../model/MockData';
import { AppRepository } from '../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../utils/AppRouter';
import { formatPrice, maskPhone } from '../utils/FormatUtil';
import { ImagePlaceholder, SectionHeader } from './Components';
import { TabIndicator } from './TabIndicator';
import { iconByKey, orderIconByKey } from '../model/MineIcons';

@Component
export struct MinePage {
  /**
   * 键名与 AppRepository 的 KEY_LOGGED_IN / KEY_PHONE 保持一致。
   * 登录页 pop 后由 @StorageLink 自动刷新；普通 @Component 没有 onPageShow 等 Page 生命周期，
   * 靠 aboutToAppear 重取数据是刷不出来的。
   */
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('loginPhone') loginPhone: string = '';
  @State user: UserInfo = AppRepository.getInstance().getUser();
  @State statuses: OrderStatusItem[] = [];
  @State functions: MineFunctionItem[] = [];
  @State recommends: GoodsItem[] = [];

  aboutToAppear(): void {
    this.user = AppRepository.getInstance().getUser();
    this.statuses = ORDER_STATUSES;
    this.functions = MINE_FUNCTIONS;
    this.recommends = AppRepository.getInstance().getRecommendForMine();
  }

  /**
   * 需要登录才能进入的入口统一走这里。
   * 未登录时把「本来要做的事」暂存到 repository，登录成功后由 LoginPage 消费并自动继续，
   * 避免登录完只回到「我的」页、丢掉原来想进的页面。
   */
  private requireLogin(action: () => void): void {
    if (!this.isLoggedIn) {
      AppRepository.getInstance().setPendingAction(action);
      AppRouter.pushSimple(PageNames.LOGIN);
      return;
    }
    action();
  }

  build() {
    Scroll() {
      Column() {
        TabIndicator()
        Text('我的')
          .fontSize($r('app.float.font_size_title'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 4 })
        Text($r('app.string.app_slogan'))
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.text_muted'))
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 14 })

        Column() {
          Row() {
            if (this.isLoggedIn) {
              Stack({ alignContent: Alignment.Center }) {
                Text('沙')
                  .fontSize(22)
                  .fontColor($r('app.color.bg_card'))
              }
              .width(56)
              .height(56)
              .backgroundColor($r('app.color.gold'))
              .borderRadius(28)

              Column() {
                Text(this.user.nickname)
                  .fontSize($r('app.float.font_size_subtitle'))
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_title'))
                Text(`${this.user.levelLabel} ${this.user.level}`)
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.gold'))
                  .margin({ top: 4 })
                if (this.loginPhone !== '') {
                  Text(`已绑定 ${maskPhone(this.loginPhone)}`)
                    .fontSize(11)
                    .fontColor($r('app.color.text_muted'))
                    .margin({ top: 3 })
                }
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
              .layoutWeight(1)

              Text('设置')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.primary'))
            } else {
              Stack({ alignContent: Alignment.Center }) {
                Text('陇')
                  .fontSize(22)
                  .fontColor($r('app.color.bg_card'))
              }
              .width(56)
              .height(56)
              .backgroundColor($r('app.color.primary'))
              .borderRadius(28)

              Column() {
                Text('登录 / 注册')
                  .fontSize($r('app.float.font_size_subtitle'))
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_title'))
                Text('登录后解锁收藏、订单与会员权益')
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.text_muted'))
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
              .layoutWeight(1)

              Text('›')
                .fontSize(20)
                .fontColor($r('app.color.text_muted'))
            }
          }
          .width('100%')
          .onClick(() => {
            if (!this.isLoggedIn) {
              AppRouter.pushSimple(PageNames.LOGIN);
            }
          })

          if (this.isLoggedIn) {
            Row() {
              this.statBlock(`${this.user.favorites}`, '收藏')
              this.statBlock(`${this.user.footprints}`, '足迹')
              this.statBlock(`${this.user.coupons}`, '优惠券')
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceAround)
            .margin({ top: 16 })
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.primary_light'))
        .borderRadius(14)

        SectionHeader({
          title: '我的订单',
          actionText: '全部订单',
          onAction: () => {
            this.requireLogin(() => {
              const param: OrderListParam = { tabKey: 'all' };
              AppRouter.push(PageNames.ORDER_LIST, param);
            });
          }
        })
        .margin({ top: 20 })

        Row() {
          ForEach(this.statuses, (item: OrderStatusItem): void => {
            Column() {
              Stack({ alignContent: Alignment.Center }) {
                Image(orderIconByKey(item.key))
                  .width(26)
                  .height(26)
                  .objectFit(ImageFit.Contain)
                  .fillColor($r('app.color.tab_icon'))
              }
              .width(46)
              .height(46)
              .backgroundColor($r('app.color.icon_circle_bg'))
              .borderRadius(23)
              Text(item.title)
                .fontSize(11)
                .fontColor($r('app.color.text_body'))
                .margin({ top: 8 })
            }
            .layoutWeight(1)
            .onClick(() => {
              this.requireLogin(() => {
                const param: OrderListParam = { tabKey: item.key };
                AppRouter.push(PageNames.ORDER_LIST, param);
              });
            })
          }, (item: OrderStatusItem): string => item.key)
        }
        .width('100%')
        .padding({ top: 10, bottom: 14 })
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius(12)

        Column() {
          ForEach(this.functions, (item: MineFunctionItem): void => {
            Column() {
              Row() {
                Image(iconByKey(item.key))
                  .width(22)
                  .height(22)
                  .objectFit(ImageFit.Contain)
                  .fillColor($r('app.color.tab_icon'))
                  .margin({ right: 12 })
                Text(item.title)
                  .fontSize($r('app.float.font_size_body'))
                  .fontColor($r('app.color.text_title'))
                  .layoutWeight(1)
                Text('›')
                  .fontSize(18)
                  .fontColor($r('app.color.text_muted'))
              }
              .width('100%')
              .height(46)
              .onClick(() => {
                if (item.key === 'tickets') {
                  this.requireLogin(() => {
                    const param: OrderListParam = { tabKey: 'ticket' };
                    AppRouter.push(PageNames.ORDER_LIST, param);
                  });
                  return;
                }
                const param: MineInfoParam = { key: item.key };
                if (item.key === 'service' || item.key === 'settings') {
                  // 在线客服与帮助设置无需登录，可直接进入
                  AppRouter.push(PageNames.MINE_INFO, param);
                  return;
                }
                // 我的收藏 / 我的行程 / 收货地址与账号相关，登录后自动继续进入
                this.requireLogin(() => {
                  AppRouter.push(PageNames.MINE_INFO, param);
                });
              })
              Divider()
                .color($r('app.color.divider'))
                .strokeWidth(0.5)
            }
            .width('100%')
          }, (item: MineFunctionItem): string => item.key)

          if (this.isLoggedIn) {
            Row() {
              Text('退出登录')
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.accent'))
                .layoutWeight(1)
              Text('›')
                .fontSize(18)
                .fontColor($r('app.color.text_muted'))
            }
            .width('100%')
            .height(46)
            .onClick(() => {
              AppRepository.logout();
            })
          }
        }
        .width('100%')
        .padding({ left: 14, right: 14 })
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius(12)
        .margin({ top: 16 })

        SectionHeader({ title: '猜你喜欢', actionText: '换一批' })
          .margin({ top: 20 })

        Row({ space: 10 }) {
          ForEach(this.recommends, (item: GoodsItem): void => {
            Column() {
              ImagePlaceholder({
                label: item.imageLabel,
                tone: item.tone,
                heightValue: 90,
                labelSize: 11,
                imageUrl: item.imageUrl
              })
              Text(item.name)
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_title'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 6 })
              Text(item.origin)
                .fontSize(11)
                .fontColor($r('app.color.text_muted'))
                .margin({ top: 2 })
              Text(formatPrice(item.price))
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.accent'))
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .padding(10)
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(10)
            .onClick(() => {
              AppRouter.push(PageNames.GOODS_DETAIL, item);
            })
          }, (item: GoodsItem): string => item.id)
        }
        .width('100%')

        Text('丝路同行 · 陇原好物相伴')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.text_muted'))
          .margin({ top: 20, bottom: 24 })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.bg_page'))
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .backgroundColor($r('app.color.bg_page'))
  }

  @Builder
  statBlock(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize($r('app.float.font_size_subtitle'))
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
      Text(label)
        .fontSize($r('app.float.font_size_caption'))
        .fontColor($r('app.color.text_muted'))
        .margin({ top: 2 })
    }
  }
}
