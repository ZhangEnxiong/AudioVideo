import { HMRouter } from '@hadss/hmrouter';
import { HMRouterConfig } from '../../common/HMRouterConfig';
import { HomePage } from './HomePage';
import { HotView } from './HotView';
import { homeBar, hotBar, myBar } from './TabBar';

@HMRouter({ pageUrl: HMRouterConfig.HOME_VIEW })
@Component
export struct HomeView {
  @State currentIndex: number = 0

  build() {
    Tabs({ barPosition: BarPosition.End }) {
      TabContent() {
        HomePage()
      }.tabBar(homeBar({ currentIndex: this.currentIndex }))

      TabContent() {
        HotView()
      }.tabBar(hotBar({ currentIndex: this.currentIndex }))

      TabContent() {
      }.tabBar(myBar({ currentIndex: this.currentIndex }))
    }
    .height("100%")
    .width("100%")
    .animationDuration(0)
    .onChange((index) => {
      this.currentIndex = index
    })
    .scrollable(false)
  }
}


