import { ScenicItem, GoodsItem } from '../model/Models';
import { INTRO_TEXT } from '../model/MockData';
import { AppRepository } from '../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../utils/AppRouter';
import { formatPriceWithUnit } from '../utils/FormatUtil';
import { ImagePlaceholder, SectionHeader, ScenicCard } from './Components';
import { TabIndicator } from './TabIndicator';
import { ICON_SEARCH, ICON_BELL } from '../model/UiIcons';

/**
 * 首页 Tab：下拉刷新（重取 hero / 热门景点 / 好物 / 购物车数）。
 * 首页数据是聚合型，不做分页；上拉加载的分页逻辑在景点页 / 特产页。
 */
@Component
export struct HomePage {
  @State hero: ScenicItem = AppRepository.getInstance().getHeroScenic();
  @State homeScenics: ScenicItem[] = [];
  @State homeGoods: GoodsItem[] = [];
  @State cartCount: number = 0;
  /** 下拉刷新动画开关 */
  @State refreshing: boolean = false;

  onGoScenic: () => void = () => {};
  onGoGoods: () => void = () => {};

  aboutToAppear(): void {
    this.reloadData();
  }

  /** 重取首页数据（下拉刷新与首次进入共用） */
  private reloadData(): void {
    const repo: AppRepository = AppRepository.getInstance();
    this.hero = repo.getHeroScenic();
    this.homeScenics = repo.getHomeScenics();
    this.homeGoods = repo.getHomeGoods();
    this.cartCount = repo.getSelectedCount();
  }

  /** 下拉刷新回调：演示环境只是重取一次，接后端后换成「首页聚合接口」 */
  private onRefresh(): void {
    setTimeout((): void => {
      this.reloadData();
      this.refreshing = false;
    }, 400);
  }

  build() {
    Refresh({ refreshing: $$this.refreshing }) {
      Scroll() {
        Column() {
          TabIndicator()
          Row() {
            Column() {
              Text($r('app.string.app_name'))
                .fontSize($r('app.float.font_size_title'))
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary'))
              Text($r('app.string.app_slogan'))
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Image(ICON_BELL)
              .width(22)
              .height(22)
              .objectFit(ImageFit.Contain)
              .fillColor($r('app.color.text_title'))
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })

          Row() {
            Image(ICON_SEARCH)
              .width(18)
              .height(18)
              .objectFit(ImageFit.Contain)
              .fillColor($r('app.color.text_muted'))
              .margin({ right: 8 })
            Text('搜索景点、特产')
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.text_muted'))
          }
          .width('100%')
          .height(40)
          .padding({ left: 14, right: 14 })
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(20)
          .margin({ bottom: 14 })

          Stack({ alignContent: Alignment.BottomStart }) {
            ImagePlaceholder({
              label: this.hero.imageLabel,
              tone: this.hero.tone,
              heightValue: 190,
              labelSize: 16,
              imageUrl: this.hero.imageUrl
            })
            Column() {
              Text(this.hero.name)
                .fontSize($r('app.float.font_size_title'))
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.bg_card'))
              Text(`${this.hero.city} · ${this.hero.summary}`)
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.bg_card'))
                .opacity(0.9)
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .padding(14)
          }
          .width('100%')
          .onClick(() => {
            AppRouter.push(PageNames.SCENIC_DETAIL, this.hero);
          })

          SectionHeader({
            title: '热门景点推荐',
            actionText: '查看全部',
            onAction: () => {
              this.onGoScenic();
            }
          })
          .margin({ top: 18 })

          Row({ space: 10 }) {
            ForEach(this.homeScenics, (item: ScenicItem): void => {
              Column() {
                ScenicCard({
                  item: item,
                  imageHeight: 100,
                  onTap: () => {
                    AppRouter.push(PageNames.SCENIC_DETAIL, item);
                  }
                })
              }.layoutWeight(1)
            }, (item: ScenicItem): string => item.id)
          }
          .width('100%')

          SectionHeader({
            title: '甘肃特产好物',
            actionText: '全部好物',
            onAction: () => {
              this.onGoGoods();
            }
          })
          .margin({ top: 20 })

          Row({ space: 8 }) {
            ForEach(this.homeGoods, (item: GoodsItem): void => {
              Column() {
                ImagePlaceholder({
                  label: item.imageLabel,
                  tone: item.tone,
                  heightValue: 78,
                  labelSize: 11,
                  imageUrl: item.imageUrl
                })
                Text(item.name)
                  .fontSize($r('app.float.font_size_caption'))
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_title'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ top: 6 })
                Text(item.origin)
                  .fontSize(11)
                  .fontColor($r('app.color.text_muted'))
                  .margin({ top: 2 })
                Text(formatPriceWithUnit(item.price, item.unit))
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.accent'))
                  .margin({ top: 4 })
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

          SectionHeader({ title: '甘肃文旅简介', actionText: '' })
            .margin({ top: 20 })

          Text(INTRO_TEXT)
            .fontSize($r('app.float.font_size_body'))
            .fontColor($r('app.color.text_body'))
            .lineHeight(22)
            .padding(12)
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(10)
            .width('100%')

          Text(`购物车已选 ${this.cartCount} 件 · 下拉可刷新`)
            .fontSize($r('app.float.font_size_caption'))
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 16, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .backgroundColor($r('app.color.bg_page'))
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .backgroundColor($r('app.color.bg_page'))
    }
    .onRefreshing(() => {
      this.onRefresh();
    })
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
