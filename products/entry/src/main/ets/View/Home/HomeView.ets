import { HMRouter } from '@hadss/hmrouter';
import { HomePage } from './HomePage';
import { homeBar, myBar } from './TabBar';

@HMRouter({ pageUrl: "HomeView" })
@Component
export struct HomeView {
  @State currentIndex: number = 0

  build() {
    Tabs({ barPosition: BarPosition.End }) {
      TabContent() {
        HomePage()
      }.tabBar(homeBar({ currentIndex: this.currentIndex }))

      TabContent() {
      }.tabBar('内容')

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


