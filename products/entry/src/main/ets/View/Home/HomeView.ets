import { HMRouter } from '@hadss/hmrouter';
import { HMRouterConfig } from '../../common/HMRouterConfig';
import { classifyPage } from './classifyPage';
import { HomePage } from './HomePage';
import { HotView } from './HotView';
import { PublishPage } from './PublishPage';
import { classifyBar, homeBar, hotBar, myBar, publishBar } from './TabBar';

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
        PublishPage()
      }.tabBar(publishBar({ currentIndex: this.currentIndex }))

      TabContent() {
        classifyPage()
      }.tabBar(classifyBar({ currentIndex: this.currentIndex })).padding({top:10})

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


