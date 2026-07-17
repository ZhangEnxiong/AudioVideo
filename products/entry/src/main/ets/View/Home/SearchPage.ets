import { common } from '@kit.AbilityKit'
import { SearchBar } from '../../View/SearchView/SearchBar'
import { SearchResultList } from '../../View/SearchView/SearchResultList'
import { SearchViewModel } from '../../ViewModel/SearchVM/SearchViewModel'
import {
  HotKeyword,
  SearchSuggestion,
  SearchHistoryItem,
  SearchType,
  SearchSortType
} from '../../Model/SearchModel/SearchModels'

// 排序选项标签数据
interface SortOption {
  label: string
  value: SearchSortType
}

// 搜索类型标签数据
interface TypeTab {
  label: string
  value: SearchType
}

@Entry
@Component
struct SearchPage {
  @State viewModel: SearchViewModel = new SearchViewModel()
  @State inputText: string = ''
  @State currentTabIndex: number = 0
  @State currentSortIndex: number = 0
  private typeTabs: TypeTab[] = [
    { label: '视频', value: SearchType.VIDEO },
    { label: '作者', value: SearchType.AUTHOR },
    { label: '话题', value: SearchType.TOPIC }
  ]
  private sortOptions: SortOption[] = [
    { label: '综合排序', value: SearchSortType.COMPREHENSIVE },
    { label: '最新发布', value: SearchSortType.LATEST },
    { label: '最多播放', value: SearchSortType.MOST_PLAYED }
  ]
  private tabsController: TabsController = new TabsController()

  aboutToAppear(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext
    this.viewModel.init(context)
  }

  aboutToDisappear(): void {
    this.viewModel.destroy()
  }

  // 搜索框输入变化
  async onInputChange(keyword: string): Promise<void> {
    this.inputText = keyword
    await this.viewModel.onInputChange(keyword)
  }

  // 提交搜索
  async onSubmitSearch(keyword: string): Promise<void> {
    this.inputText = keyword
    const type: SearchType = this.typeTabs[this.currentTabIndex].value
    await this.viewModel.search(keyword, type)
  }

  // 清除输入
  onClearInput(): void {
    this.inputText = ''
    this.viewModel.exitSearch()
  }

  // 点击历史记录项
  async onHistoryItemClick(item: SearchHistoryItem): Promise<void> {
    this.inputText = item.keyword
    for (let i = 0; i < this.typeTabs.length; i++) {
      if (this.typeTabs[i].value === item.type) {
        this.currentTabIndex = i
        break
      }
    }
    await this.viewModel.search(item.keyword, item.type)
  }

  // 点击热门词
  async onHotKeywordClick(keyword: string): Promise<void> {
    this.inputText = keyword
    const type: SearchType = this.typeTabs[this.currentTabIndex].value
    await this.viewModel.search(keyword, type)
  }

  // 点击搜索建议
  async onSuggestionClick(suggestion: SearchSuggestion): Promise<void> {
    this.inputText = suggestion.keyword
    await this.viewModel.search(suggestion.keyword, this.typeTabs[this.currentTabIndex].value)
  }

  // 切换搜索类型
  onTabChange(index: number): void {
    this.currentTabIndex = index
    this.viewModel.changeSearchType(this.typeTabs[index].value)
  }

  // 切换排序方式
  onSortChange(index: number): void {
    this.currentSortIndex = index
    this.viewModel.changeSortType(this.sortOptions[index].value)
  }

  build() {
    Column() {
      // 顶部搜索栏
      SearchBar({
        placeholder: '搜索视频、作者、话题',
        inputText: this.inputText,
        autoFocus: true,
        onInputChange: (keyword: string): void => {
          this.onInputChange(keyword)
        },
        onSubmit: (keyword: string): void => {
          this.onSubmitSearch(keyword)
        },
        onClear: (): void => {
          this.onClearInput()
        }
      })

      // 主内容区域
      if (!this.viewModel.isSearching) {
        // 搜索前状态：展示历史 + 热门 + 建议
        Scroll() {
          Column() {
            if (this.inputText.trim().length > 0 && this.viewModel.suggestions.length > 0) {
              this.SuggestionSection()
            }

            if (this.inputText.trim().length === 0 && this.viewModel.historyList.length > 0) {
              this.HistorySection()
            }

            if (this.inputText.trim().length === 0 && this.viewModel.hotKeywords.length > 0) {
              this.HotKeywordSection()
            }
          }
          .width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      } else {
        // 搜索结果状态
        Column() {
          this.SearchTypeTabs()
          this.SortBar()

          SearchResultList({
            searchType: this.typeTabs[this.currentTabIndex].value,
            videoResults: this.viewModel.searchResult.videoResults,
            authorResults: this.viewModel.searchResult.authorResults,
            topicResults: this.viewModel.searchResult.topicResults,
            isLoading: this.viewModel.isLoading,
            hasMore: this.viewModel.searchResult.hasMore,
            onLoadMore: (): void => {
              this.viewModel.loadMore()
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 搜索历史区域
  @Builder
  HistorySection() {
    Column({ space: 12 }) {
      Row() {
        Text('搜索历史')
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)

        Blank()

        Image($r('app.media.startIcon'))
          .width(18)
          .height(18)
          .fillColor('#999999')
          .onClick(() => {
            this.viewModel.clearHistory()
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.viewModel.historyList, (item: SearchHistoryItem) => {
          Text(item.keyword)
            .fontSize(13)
            .fontColor('#555555')
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .padding({
              left: 14,
              right: 14,
              top: 7,
              bottom: 7
            })
            .margin({ right: 8, bottom: 8 })
            .onClick(() => {
              this.onHistoryItemClick(item)
            })
        }, (item: SearchHistoryItem) => `${item.keyword}_${item.timestamp}`)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
  }

  // 热门搜索区域
  @Builder
  HotKeywordSection() {
    Column({ space: 12 }) {
      Text('热门搜索')
        .fontSize(16)
        .fontColor('#333333')
        .fontWeight(FontWeight.Medium)
        .width('100%')
        .padding({ left: 16, right: 16 })

      Column({ space: 0 }) {
        ForEach(this.viewModel.hotKeywords, (item: HotKeyword, index: number) => {
          Row({ space: 12 }) {
            Text(`${index + 1}`)
              .fontSize(15)
              .fontColor(index < 3 ? '#FF4500' : '#999999')
              .fontWeight(FontWeight.Bold)
              .width(24)
              .textAlign(TextAlign.Center)

            Text(item.keyword)
              .fontSize(14)
              .fontColor(index < 3 ? '#333333' : '#666666')
              .layoutWeight(1)

            if (item.hotIndex <= 3) {
              Text('热')
                .fontSize(10)
                .fontColor('#FFFFFF')
                .backgroundColor('#FF4500')
                .borderRadius(2)
                .padding({
                  left: 4,
                  right: 4,
                  top: 1,
                  bottom: 1
                })
            }
          }
          .width('100%')
          .height(44)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            this.onHotKeywordClick(item.keyword)
          })
        }, (item: HotKeyword) => `${item.keyword}_${item.hotIndex}`)
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ left: 16, right: 16 })
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
  }

  // 搜索建议区域
  @Builder
  SuggestionSection() {
    Column({ space: 0 }) {
      ForEach(this.viewModel.suggestions, (item: SearchSuggestion) => {
        Row({ space: 10 }) {
          Image($r('sys.media.ohos_ic_public_search_filled'))
            .width(16)
            .height(16)
            .fillColor('#999999')

          Text(item.keyword)
            .fontSize(14)
            .fontColor('#333333')
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .height(48)
        .padding({ left: 16, right: 16 })
        .backgroundColor('#FFFFFF')
        .onClick(() => {
          this.onSuggestionClick(item)
        })
      }, (item: SearchSuggestion) => item.keyword)
    }
    .width('100%')
    .borderRadius({ topLeft: 12, topRight: 12 })
    .margin({ left: 16, right: 16, top: 8 })
  }

  // 搜索类型 Tab 栏
  @Builder
  SearchTypeTabs() {
    Tabs({ barPosition: BarPosition.Start, controller: this.tabsController }) {
      ForEach(this.typeTabs, (tab: TypeTab, index: number) => {
        TabContent() {
          Column() {
          }
          .width('100%')
          .height('100%')
        }
        .tabBar(this.TabBuilder(index, tab.label))
      }, (tab: TypeTab) => tab.label)
    }
    .barWidth('100%')
    .barHeight(44)
    .onChange((index: number) => {
      this.onTabChange(index)
    })
    .height(44)
  }

  // 单个 Tab 标签构建器
  @Builder
  TabBuilder(index: number, label: string) {
    Column() {
      Text(label)
        .fontSize(15)
        .fontColor(this.currentTabIndex === index ? '#FF4500' : '#666666')
        .fontWeight(this.currentTabIndex === index ? FontWeight.Bold : FontWeight.Normal)

      Divider()
        .width(this.currentTabIndex === index ? 24 : 0)
        .strokeWidth(2)
        .color('#FF4500')
        .margin({ top: 4 })
    }
    .width('100%')
    .height(44)
    .justifyContent(FlexAlign.Center)
  }

  // 排序筛选栏
  @Builder
  SortBar() {
    Row({ space: 0 }) {
      ForEach(this.sortOptions, (option: SortOption, index: number) => {
        Row({ space: 4 }) {
          Text(option.label)
            .fontSize(13)
            .fontColor(this.currentSortIndex === index ? '#FF4500' : '#999999')

          if (this.currentSortIndex === index) {
            Image($r('sys.media.ohos_ic_public_arrow_down'))
              .width(10)
              .height(10)
              .fillColor('#FF4500')
          }
        }
        .layoutWeight(1)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.onSortChange(index)
        })
      }, (option: SortOption) => option.label)
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 0.5 }, color: { bottom: '#EEEEEE' } })
  }
}
