import { ScenicItem } from '../model/Models';
import { SCENIC_CITIES } from '../model/MockData';
import { AppRepository } from '../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../utils/AppRouter';
import { ScenicCard } from './Components';
import { TabIndicator } from './TabIndicator';

/**
 * 景点 Tab 页：下拉刷新 + 上拉加载更多。
 * - 下拉刷新：重置分页游标，重新加载第 1 页。
 * - 上拉加载：Scroll 滚动到底部时触发，从 repository 取下一页追加。
 * 接后端后把 repository 的 nextScenicPage 换成分页接口即可，页面结构不变。
 */
@Component
export struct ScenicPage {
  @State keyword: string = '';
  @State selectedCity: string = '全部';
  @State scenics: ScenicItem[] = [];
  @State cities: string[] = [];
  /** 下拉刷新动画开关：true 时显示转圈，onRefresh 回调里置回 false */
  @State refreshing: boolean = false;
  /** 上拉加载状态：'idle' | 'loading' | 'noMore'，控制底部文案 */
  @State loadMoreState: string = 'idle';

  aboutToAppear(): void {
    this.cities = SCENIC_CITIES;
    this.reloadFirstPage();
  }

  /** 下拉刷新 / 切换城市筛选：重置游标并重新加载第 1 页 */
  private reloadFirstPage(): void {
    const repo: AppRepository = AppRepository.getInstance();
    repo.resetScenicPage();
    this.scenics = repo.nextScenicPage();
    this.loadMoreState = repo.hasMoreScenics() ? 'idle' : 'noMore';
  }

  /** 下拉刷新回调：先尝试远程同步（开关默认 false 时立即返回），再重取本地第一页 */
  private onRefresh(): void {
    // 演示数据没有变化，延迟 400ms 让刷新动画可见，再恢复
    setTimeout((): void => {
      // 远程同步是 fire-and-forget：开关关闭时立即返回 false，不影响本地刷新流程
      AppRepository.getInstance().syncScenicsFromRemote();
      this.reloadFirstPage();
      this.refreshing = false;
    }, 400);
  }

  /** 上拉加载：滚动到底部时调用，取一页追加到列表尾部 */
  private onLoadMore(): void {
    if (this.loadMoreState !== 'idle') {
      return;
    }
    this.loadMoreState = 'loading';
    const repo: AppRepository = AppRepository.getInstance();
    // 演示环境直接同步取，接后端后这里换成异步分页请求
    const next: ScenicItem[] = repo.nextScenicPage();
    if (next.length === 0) {
      this.loadMoreState = 'noMore';
      return;
    }
    this.scenics = this.scenics.concat(next);
    this.loadMoreState = repo.hasMoreScenics() ? 'idle' : 'noMore';
  }

  build() {
    Column() {
      TabIndicator()
      Row() {
        Text('景点')
          .fontSize($r('app.float.font_size_title'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
        Text('甘肃')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.gold'))
          .backgroundColor($r('app.color.accent_light'))
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(8)
          .margin({ left: 8 })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 10 })

      TextInput({ text: $$this.keyword, placeholder: '搜索景点' })
        .height(40)
        .fontSize($r('app.float.font_size_body'))
        .backgroundColor($r('app.color.bg_card'))
        .borderRadius(20)
        .padding({ left: 14, right: 14 })
        .margin({ left: 16, right: 16, bottom: 10 })

      // 城市筛选：设计稿标签与示例数据的城市字典尚未统一，此处只做选中态，
      // 接后端后把 selectedCity 作为查询参数即可，不必改页面结构。
      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.cities, (city: string): void => {
            Text(city)
              .fontSize($r('app.float.font_size_caption'))
              .fontColor(this.selectedCity === city ? $r('app.color.bg_card') : $r('app.color.text_body'))
              .backgroundColor(this.selectedCity === city ? $r('app.color.primary') : $r('app.color.bg_card'))
              .padding({ left: 14, right: 14, top: 7, bottom: 7 })
              .borderRadius(16)
              .onClick(() => {
                this.selectedCity = city;
                this.reloadFirstPage();
              })
          }, (city: string): string => city)
        }
        .padding({ left: 16, right: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .height(40)
      .width('100%')
      .margin({ bottom: 8 })

      Row() {
        Text('精选景点')
          .fontSize($r('app.float.font_size_subtitle'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_title'))
        Text(`共 ${this.scenics.length} 处`)
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.text_muted'))
          .margin({ left: 8 })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 10 })

      Refresh({ refreshing: $$this.refreshing }) {
        Scroll() {
          Column({ space: 12 }) {
            ForEach(this.scenics, (item: ScenicItem): void => {
              ScenicCard({
                item: item,
                imageHeight: 150,
                onTap: () => {
                  AppRouter.push(PageNames.SCENIC_DETAIL, item);
                }
              })
            }, (item: ScenicItem): string => item.id)

            // 底部加载状态行：上拉加载中 / 没有更多了
            Row() {
              if (this.loadMoreState === 'loading') {
                Text('加载中…')
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.text_muted'))
              } else if (this.loadMoreState === 'noMore') {
                Text('已经到底啦')
                  .fontSize(11)
                  .fontColor($r('app.color.text_muted'))
              } else {
                Text('上拉加载更多')
                  .fontSize($r('app.float.font_size_caption'))
                  .fontColor($r('app.color.primary'))
              }
            }
            .width('100%')
            .padding({ top: 14, bottom: 24 })
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              // 点击也可手动触发加载，便于不便上拉的设备验收
              this.onLoadMore();
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .width('100%')
        .onScrollEdge((side: Edge): void => {
          // 滚动到底部（底部边缘）自动触发加载下一页
          if (side === Edge.Bottom) {
            this.onLoadMore();
          }
        })
      }
      .onRefreshing(() => {
        this.onRefresh();
      })
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
