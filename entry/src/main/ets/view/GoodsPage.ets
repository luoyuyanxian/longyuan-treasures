import { GoodsItem } from '../model/Models';
import { GOODS_CATEGORIES } from '../model/MockData';
import { AppRepository } from '../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../utils/AppRouter';
import { GoodsCard } from './Components';
import { TabIndicator } from './TabIndicator';
import { ICON_BAG } from '../model/UiIcons';

/**
 * 特产商城 Tab 页：下拉刷新 + 上拉加载更多。
 * - 下拉刷新：重置分页游标，重新加载第 1 页。
 * - 上拉加载：Scroll 滚动到底部时触发，从 repository 取下一页追加。
 * - 切换分类：重置游标并按分类过滤（演示环境分页基于全量，接后端后由分类接口直接分页返回）。
 */
@Component
export struct GoodsPage {
  @State goods: GoodsItem[] = [];
  @State categories: string[] = [];
  @State selectedCategory: string = '全部';
  @State cartCount: number = 0;
  /** 下拉刷新动画开关 */
  @State refreshing: boolean = false;
  /** 上拉加载状态：'idle' | 'loading' | 'noMore' */
  @State loadMoreState: string = 'idle';

  aboutToAppear(): void {
    this.categories = ['全部'].concat(GOODS_CATEGORIES);
    this.reloadFirstPage();
    this.cartCount = AppRepository.getInstance().getSelectedCount();
  }

  /** 按当前分类过滤商品列表 */
  private filterByCategory(list: GoodsItem[]): GoodsItem[] {
    if (this.selectedCategory === '全部') {
      return list;
    }
    return list.filter((item: GoodsItem): boolean => item.category === this.selectedCategory);
  }

  /**
   * 下拉刷新 / 切换分类：
   * - 「全部」：走 repository 分页游标（3 条一页），可演示上拉加载。
   * - 指定分类：演示环境数据量小，直接过滤全量一次性展示，不再分页
   *   （接后端后由分类接口直接返回分页结果，页面结构不变）。
   */
  private reloadFirstPage(): void {
    const repo: AppRepository = AppRepository.getInstance();
    repo.resetGoodsPage();
    if (this.selectedCategory === '全部') {
      this.goods = repo.nextGoodsPage();
      this.loadMoreState = repo.hasMoreGoods() ? 'idle' : 'noMore';
    } else {
      this.goods = this.filterByCategory(repo.getGoods());
      this.loadMoreState = 'noMore';
    }
  }

  /** 下拉刷新回调：先尝试远程同步（开关默认 false 时立即返回），再重取本地数据 */
  private onRefresh(): void {
    setTimeout((): void => {
      AppRepository.getInstance().syncGoodsFromRemote();
      this.reloadFirstPage();
      this.cartCount = AppRepository.getInstance().getSelectedCount();
      this.refreshing = false;
    }, 400);
  }

  /** 上拉加载：仅「全部」分类走 repository 分页；指定分类已一次性加载完，直接返回 */
  private onLoadMore(): void {
    if (this.loadMoreState !== 'idle') {
      return;
    }
    this.loadMoreState = 'loading';
    const repo: AppRepository = AppRepository.getInstance();
    const next: GoodsItem[] = repo.nextGoodsPage();
    if (next.length === 0) {
      this.loadMoreState = 'noMore';
      return;
    }
    this.goods = this.goods.concat(next);
    this.loadMoreState = repo.hasMoreGoods() ? 'idle' : 'noMore';
  }

  build() {
    Refresh({ refreshing: $$this.refreshing }) {
      Scroll() {
        Column() {
          TabIndicator()
          Row() {
            Column() {
              Text('特产商城')
                .fontSize($r('app.float.font_size_title'))
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary'))
              Text('精选陇原山货 · 产地直发')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Stack({ alignContent: Alignment.TopEnd }) {
              Row({ space: 6 }) {
                Image(ICON_BAG)
                  .width(18)
                  .height(18)
                  .objectFit(ImageFit.Contain)
                  .fillColor($r('app.color.bg_card'))
                Text('购物车')
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.bg_card'))
              }
              .backgroundColor($r('app.color.primary'))
              .padding({ left: 12, right: 12, top: 7, bottom: 7 })
              .borderRadius(16)
              Text(`${this.cartCount}`)
                .fontSize(10)
                .fontColor($r('app.color.bg_card'))
                .backgroundColor($r('app.color.accent'))
                .padding({ left: 5, right: 5, top: 1, bottom: 1 })
                .borderRadius(8)
                .margin({ top: -6, right: -4 })
            }
            .onClick(() => {
              AppRouter.pushSimple(PageNames.CART);
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })

          Column() {
            Text('秋日鲜果季')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.bg_card'))
            Text('静宁苹果现摘直发，产地冷链到家')
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.bg_card'))
              .opacity(0.9)
              .margin({ top: 6 })
            Text('产地直发 · 满 99 元包邮 · 48 小时内发货')
              .fontSize(11)
              .fontColor($r('app.color.bg_card'))
              .opacity(0.85)
              .margin({ top: 10 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(14)

          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.categories, (category: string): void => {
                Text(category)
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor(this.selectedCategory === category ? $r('app.color.bg_card') : $r('app.color.text_body'))
                  .backgroundColor(this.selectedCategory === category ? $r('app.color.primary') : $r('app.color.bg_card'))
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .borderRadius(16)
                  .onClick(() => {
                    this.selectedCategory = category;
                    this.reloadFirstPage();
                  })
              }, (category: string): string => category)
            }
            .padding({ left: 16, right: 16 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .height(40)
          .width('100%')
          .margin({ top: 14, bottom: 8 })

          Row() {
            Text('陇原好物')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_title'))
            Text(`共 ${this.goods.length} 件`)
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_muted'))
              .margin({ left: 8 })
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 10 })

          Flex({ direction: FlexDirection.Row, wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.goods, (item: GoodsItem): void => {
              Column() {
                GoodsCard({
                  item: item,
                  imageHeight: 110,
                  onTap: () => {
                    AppRouter.push(PageNames.GOODS_DETAIL, item);
                  },
                  onAdd: () => {
                    AppRepository.getInstance().addToCart(item);
                    this.cartCount = AppRepository.getInstance().getSelectedCount();
                  }
                })
              }
              .width('48%')
              .margin({ bottom: 10 })
            }, (item: GoodsItem): string => item.id)
          }
          .width('100%')
          .padding({ left: 16, right: 16 })

          // 底部加载状态行
          Row() {
            if (this.loadMoreState === 'loading') {
              Text('加载中…')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.text_muted'))
            } else if (this.loadMoreState === 'noMore') {
              Text(`已展示全部 ${this.goods.length} 件好物`)
                .fontSize(11)
                .fontColor($r('app.color.text_muted'))
            } else {
              Text('上拉加载更多')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor($r('app.color.primary'))
            }
          }
          .width('100%')
          .padding({ top: 8, bottom: 24 })
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.onLoadMore();
          })
        }
        .width('100%')
        .backgroundColor($r('app.color.bg_page'))
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .onScrollEdge((side: Edge): void => {
        if (side === Edge.Bottom) {
          this.onLoadMore();
        }
      })
    }
    .onRefreshing(() => {
      this.onRefresh();
    })
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
