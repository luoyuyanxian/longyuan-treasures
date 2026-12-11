import {
  ScenicItem, GoodsItem, TabItem, CheckoutParam, TicketOrderParam, OrderListParam, MineInfoParam
} from '../model/Models';
import { MOCK_TABS } from '../model/MockData';
import { AppRepository } from '../viewmodel/AppRepository';
import { AppRouter, PageNames } from '../utils/AppRouter';
import { HomePage } from '../view/HomePage';
import { ScenicPage } from '../view/ScenicPage';
import { GoodsPage } from '../view/GoodsPage';
import { MinePage } from '../view/MinePage';
import { ScenicDetailPage } from '../view/detail/ScenicDetailPage';
import { GoodsDetailPage } from '../view/detail/GoodsDetailPage';
import { CartPage } from '../view/detail/CartPage';
import { OrderResultPage } from '../view/detail/OrderResultPage';
import { LoginPage } from '../view/detail/LoginPage';
import { CheckoutPage } from '../view/detail/CheckoutPage';
import { TicketOrderPage } from '../view/detail/TicketOrderPage';
import { OrderListPage } from '../view/detail/OrderListPage';
import { MineInfoPage } from '../view/detail/MineInfoPage';
import { TabBarItem } from '../view/TabBarItem';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State pathStack: NavPathStack = new NavPathStack();
  @State tabs: TabItem[] = MOCK_TABS;
  // 程序式切页用控制器，保证「页面」与「高亮」由 Tabs 的 onChange 统一推动
  private tabsController: TabsController = new TabsController();

  aboutToAppear(): void {
    // 登录态要先于所有子组件创建，保证 MinePage 的 @StorageLink 读到的是初始值
    AppRepository.initLoginState();
    // TabBarItem 的 @StorageLink 订阅此键，初值与初始页一致
    AppStorage.setOrCreate<number>('currentTabIndex', 0);
    // 把 @State 持有的栈实例注册给工具层，保证 NavPathStack 变更能驱动 Navigation 刷新
    AppRouter.bind(this.pathStack);
  }

  /** 自定义 tabBar 只负责创建组件；高亮由 TabBarItem 自己订阅 AppStorage */
  @Builder
  tabBarBuilder(item: TabItem) {
    TabBarItem({ item: item })
  }

  /** 子页映射：Navigation 的 NavDestination 入口，跳转参数用 as 做类型断言 */
  @Builder
  pagesMap(name: string, param: object) {
    if (name === PageNames.SCENIC_DETAIL) {
      NavDestination() {
        ScenicDetailPage({ item: param as ScenicItem })
      }
      .hideTitleBar(true)
    } else if (name === PageNames.GOODS_DETAIL) {
      NavDestination() {
        GoodsDetailPage({ item: param as GoodsItem })
      }
      .hideTitleBar(true)
    } else if (name === PageNames.CART) {
      NavDestination() {
        CartPage()
      }
      .hideTitleBar(true)
    } else if (name === PageNames.ORDER_RESULT) {
      NavDestination() {
        OrderResultPage()
      }
      .hideTitleBar(true)
    } else if (name === PageNames.LOGIN) {
      NavDestination() {
        LoginPage()
      }
      .hideTitleBar(true)
    } else if (name === PageNames.CHECKOUT) {
      NavDestination() {
        CheckoutPage({ param: param as CheckoutParam })
      }
      .hideTitleBar(true)
    } else if (name === PageNames.TICKET_ORDER) {
      NavDestination() {
        TicketOrderPage({ param: param as TicketOrderParam })
      }
      .hideTitleBar(true)
    } else if (name === PageNames.ORDER_LIST) {
      NavDestination() {
        OrderListPage({ param: param as OrderListParam })
      }
      .hideTitleBar(true)
    } else if (name === PageNames.MINE_INFO) {
      NavDestination() {
        MineInfoPage({ param: param as MineInfoParam })
      }
      .hideTitleBar(true)
    }
  }

  build() {
    Navigation(this.pathStack) {
      Tabs({ index: this.currentIndex, controller: this.tabsController }) {
        TabContent() {
          HomePage({
            onGoScenic: () => {
              // 不能直接改 currentIndex：Tabs.index 只是初始值，改它高亮会与页面错位
              this.tabsController.changeIndex(1);
            },
            onGoGoods: () => {
              this.tabsController.changeIndex(2);
            }
          })
        }
        .tabBar(this.tabBarBuilder(this.tabs[0]))

        TabContent() {
          ScenicPage()
        }
        .tabBar(this.tabBarBuilder(this.tabs[1]))

        TabContent() {
          GoodsPage()
        }
        .tabBar(this.tabBarBuilder(this.tabs[2]))

        TabContent() {
          MinePage()
        }
        .tabBar(this.tabBarBuilder(this.tabs[3]))
      }
      .barPosition(BarPosition.End)
      .scrollable(false)
      .animationDuration(200)
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.bg_card'))
      .onChange((index: number): void => {
        // Tabs 真正切到哪一页，就高亮哪一个 tab：页面与指示线只有这一处真值来源
        this.currentIndex = index;
        AppStorage.set<number>('currentTabIndex', index);
      })
    }
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .navDestination(this.pagesMap)
    .width('100%')
    .height('100%')
  }
}
