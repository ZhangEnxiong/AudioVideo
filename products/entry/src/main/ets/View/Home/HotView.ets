import { hotBuilder } from "./hotBuilder"
import { monthlyBar, overallBar, weeklyBar } from "./TabBar"

@Component
export struct HotView {
  @State currentIndex: number = 0

  build() {
    Tabs() {
      TabContent() {
        List({space:10}){
          ListItem(){
            hotBuilder()
          }
          ListItem(){
            hotBuilder()
          }
          ListItem(){
            hotBuilder()
          }
          ListItem(){
            hotBuilder()
          }
          ListItem(){
            hotBuilder()
          }
        }
      }.tabBar(weeklyBar({ currentIndex: this.currentIndex })).padding({left:10,right:10})

      TabContent() {

      }.tabBar(monthlyBar({ currentIndex: this.currentIndex }))

      TabContent() {

      }.tabBar(overallBar({ currentIndex: this.currentIndex }))
    }.onChange((index) => {
      this.currentIndex = index
    }).animationDuration(50)
  }
}