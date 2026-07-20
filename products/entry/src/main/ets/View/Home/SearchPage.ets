// pages/SearchPage.ets

import { common } from '@kit.AbilityKit'
import { router } from '@kit.ArkUI'
import { SearchViewModel } from '../../ViewModel/SearchVM/SearchViewModel'
import { SearchResultList } from '../../View/SearchView/SearchResultList'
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

  // 搜索历史展开/收起状态
  @State isHistoryExpanded: boolean = false
  @State historyMaxLine: number = 2
  private readonly HISTORY_MAX_LINE: number = 2

  // 搜索发现显示/隐藏状态
  @State isDiscoverVisible: boolean = true
  @State discoverMaxLine: number = 0
  private readonly DISCOVER_MAX_LINE: number = 0

  // 搜索类型选项
  private typeTabs: TypeTab[] = [
    { label: '视频', value: SearchType.VIDEO },
    { label: '作者', value: SearchType.AUTHOR },
    { label: '话题', value: SearchType.TOPIC }
  ]

  // 排序选项
  private sortOptions: SortOption[] = [
    { label: '综合排序', value: SearchSortType.COMPREHENSIVE },
    { label: '最新发布', value: SearchSortType.LATEST },
    { label: '最多播放', value: SearchSortType.MOST_PLAYED }
  ]

  private tabsController: TabsController = new TabsController()
  private searchController: SearchController = new SearchController()

  aboutToAppear(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext
    this.viewModel.init(context)
  }

  aboutToDisappear(): void {
    this.viewModel.destroy()
  }

  //  事件处理 

  // 搜索框输入变化
  async onInputChange(keyword: string): Promise<void> {
    this.inputText = keyword
    await this.viewModel.onInputChange(keyword)
  }

  // 提交搜索
  async onSubmitSearch(keyword: string): Promise<void> {
    if (keyword.trim().length === 0) {
      return
    }
    this.inputText = keyword
    const type: SearchType = this.typeTabs[this.currentTabIndex].value
    await this.viewModel.search(keyword, type)
  }

  // 点击搜索按钮
  async onSearchButtonClick(): Promise<void> {
    await this.onSubmitSearch(this.inputText)
  }

  // 清除输入（点击取消按钮或输入框清空时触发）
  onClearInput(): void {
    this.inputText = ''
    this.viewModel.exitSearch()
  }

  // 返回上一页
  onBackClick(): void {
    router.back()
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

  // 切换搜索类型 Tab
  onTabChange(index: number): void {
    this.currentTabIndex = index
    this.viewModel.changeSearchType(this.typeTabs[index].value)
  }

  // 切换排序方式
  onSortChange(index: number): void {
    this.currentSortIndex = index
    this.viewModel.changeSortType(this.sortOptions[index].value)
  }

  // 展开/收起搜索历史
  toggleHistoryExpand(): void {
    this.isHistoryExpanded = !this.isHistoryExpanded
    this.historyMaxLine = this.isHistoryExpanded ? -1 : this.HISTORY_MAX_LINE
  }

  // 显示/隐藏搜索发现
  toggleDiscoverVisible(): void {
    this.isDiscoverVisible = !this.isDiscoverVisible
    this.discoverMaxLine = this.isDiscoverVisible ? -1 : this.DISCOVER_MAX_LINE
  }

  // 刷新搜索发现
  async refreshDiscover(): Promise<void> {
    await this.viewModel.loadHotKeywords()
  }

  //  页面构建 

  build() {
    Column() {
      // 顶部搜索栏：返回按钮 + 搜索框 + 搜索按钮
      this.TopSearchBar()

      // 主内容区域
      if (!this.viewModel.isSearching) {
        // 搜索前状态：展示搜索建议 + 热搜 + 搜索历史 + 搜索发现
        Scroll() {
          Column() {
            // 搜索建议（有输入内容时显示）
            if (this.inputText.trim().length > 0 && this.viewModel.suggestions.length > 0) {
              this.SuggestionSection()
            }

            // 无输入内容时展示热搜、历史、发现
            if (this.inputText.trim().length === 0) {
              this.HotSearchSection()
              this.HistorySection()
              this.DiscoverSection()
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

  //  顶部搜索栏 

  @Builder
  TopSearchBar() {
    Row() {
      // 返回按钮
      Image($r('app.media.icon_fanhui'))
        .onClick(() => {
          this.onBackClick()
        })
        .width(18)
      // 搜索框
      Search({
        value: this.inputText,
        placeholder: '请输入搜索内容',
        controller: this.searchController
      })
        .placeholderFont({ size: 20, weight: 400 })
        .textFont({ size: 20, weight: 400 })
        .layoutWeight(1)
        .margin({ left: 10, right: 10 })
        .onChange((value: string) => {
          if (value.length === 0) {
            this.onClearInput()
          } else {
            this.onInputChange(value)
          }
        })
        .onSubmit((value: string) => {
          this.onSubmitSearch(value)
        })

      // 搜索按钮
      Button('搜索')
        .onClick(() => {
          this.onSearchButtonClick()
        })
        .fontColor(Color.Red)
        .backgroundColor(Color.White)
    }
    .width('100%')
    .height(56)
    .padding({ left: 12, right: 12 })
    .backgroundColor('#FFFFFF')
  }

  //  热门搜索区域 

  @Builder
  HotSearchSection() {
    Column({ space: 8 }) {
      // 标题行：bilibili热搜 + 完整榜单
      Row() {
        Text('bilibili热搜')
          .fontSize(16)
          .fontColor('#1E1F22')
          .fontWeight(FontWeight.Medium)

        Blank()

        Button('完整榜单 ->')
          .fontColor('#43454A')
          .backgroundColor(Color.White)
          .fontSize(13)
          .height(28)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('95%')

      // 热搜词列表
      Column({ space: 0 }) {
        ForEach(this.viewModel.hotKeywords, (item: HotKeyword, index: number) => {
          Row({ space: 10 }) {
            // 排名
            Text(`${index + 1}`)
              .fontSize(15)
              .fontColor(index < 3 ? '#FF4500' : '#999999')
              .fontWeight(FontWeight.Bold)
              .width(24)
              .textAlign(TextAlign.Center)

            // 关键词
            Text(item.keyword)
              .fontSize(14)
              .fontColor(index < 3 ? '#1E1F22' : '#43454A')
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            // 热度标识
            if (item.hotIndex <= 3) {
              Text('热')
                .fontSize(10)
                .fontColor('#FFFFFF')
                .backgroundColor('#FF4500')
                .borderRadius(2)
                .padding({ left: 4, right: 4, top: 1, bottom: 1 })
            }
          }
          .width('100%')
          .height(42)
          .padding({ left: 12, right: 12 })
          .onClick(() => {
            this.onHotKeywordClick(item.keyword)
          })
        }, (item: HotKeyword) => `${item.keyword}_${item.hotIndex}`)
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ left: 10, right: 10 })
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  //  搜索历史区域 

  @Builder
  HistorySection() {
    Column({ space: 8 }) {
      // 标题行：搜索历史 + 删除 + 展开/收起
      Row() {
        Text('搜索历史')
          .fontSize(16)
          .fontColor('#1E1F22')
          .fontWeight(FontWeight.Medium)

        Blank()

        Row({ space: 5 }) {
          // 删除图标
          Image($r('app.media.delete'))
            .width(20)
            .height(20)
            .onClick(() => {
              this.viewModel.clearHistory()
            })

          Text('|')
            .fontSize(14)
            .fontColor('#CCCCCC')

          // 展开/收起按钮
          Row() {
            Text(this.isHistoryExpanded ? '▲ ' : '▼ ')
              .fontSize(14)
              .fontColor('#1E1F22')
          }
          .onClick(() => {
            this.toggleHistoryExpand()
          })
        }
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('95%')

      // 历史标签流式布局
      Column() {
        if (this.viewModel.historyList.length === 0) {
          Text('暂无搜索历史')
            .fontSize(14)
            .fontColor('#999999')
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding(16)
        } else {
          Flex({ wrap: FlexWrap.Wrap }) {
            // 收起时只显示前 6 条，展开时显示全部
            ForEach(this.getDisplayHistoryList(), (item: SearchHistoryItem) => {
              Text(item.keyword)
                .fontSize(13)
                .fontColor('#555555')
                .backgroundColor('#FFFFFF')
                .borderRadius(16)
                .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                .margin({ right: 8, bottom: 8 })
                .onClick(() => {
                  this.onHistoryItemClick(item)
                })
            }, (item: SearchHistoryItem) => `${item.keyword}_${item.timestamp}`)
          }
          .width('100%')
        }
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  // 获取需要展示的历史记录列表（收起时截断，展开时全部）
  getDisplayHistoryList(): SearchHistoryItem[] {
    if (this.isHistoryExpanded) {
      return this.viewModel.historyList
    }
    const COLLAPSED_COUNT: number = 6
    if (this.viewModel.historyList.length <= COLLAPSED_COUNT) {
      return this.viewModel.historyList
    }
    return this.viewModel.historyList.slice(0, COLLAPSED_COUNT)
  }

  //  搜索发现区域 

  @Builder
  DiscoverSection() {
    Column({ space: 8 }) {
      // 标题行：搜索发现 + 刷新 + 显示/隐藏
      Row() {
        Text('搜索发现')
          .fontSize(16)
          .fontColor('#1E1F22')
          .fontWeight(FontWeight.Medium)

        Blank()

        Row({ space: 5 }) {
          // 刷新图标
          Image($r('app.media.icon_shauxin'))
            .width(15)
            .height(15)
            .onClick(() => {
              this.refreshDiscover()
            })

          Text('|')
            .fontSize(14)
            .fontColor('#CCCCCC')

          // 显示/隐藏按钮
          Row() {
            Image(this.isDiscoverVisible
              ? $r('app.media.icon_yanjing_xianshi')
              : $r('app.media.icon_yanjing_yinchang'))
              .width(20)
              .height(20)
          }
          .onClick(() => {
            this.toggleDiscoverVisible()
          })
        }
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('95%')

      // 发现内容列表
      if (this.isDiscoverVisible) {
        Column({ space: 0 }) {
          ForEach(this.viewModel.hotKeywords, (item: HotKeyword, index: number) => {
            Row({ space: 10 }) {
              Text(item.keyword)
                .fontSize(14)
                .fontColor('#43454A')
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .height(40)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              this.onHotKeywordClick(item.keyword)
            })
          }, (item: HotKeyword) => `discover_${item.keyword}_${item.hotIndex}`)
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .margin({ left: 10, right: 10 })
        .padding({ top: 8, bottom: 8 })
      }
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  //  搜索建议区域 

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
    .margin({ left: 10, right: 10, top: 8 })
  }

  //  搜索类型 Tab 栏 

  @Builder
  SearchTypeTabs() {
    Tabs({ barPosition: BarPosition.Start, controller: this.tabsController }) {
      ForEach(this.typeTabs, (tab: TypeTab, index: number) => {
        TabContent() {
          Column() {}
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

  // 单个 Tab 标签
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

  //  排序筛选栏 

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
