import { common } from '@kit.AbilityKit'
import {
  HotKeyword,
  SearchSuggestion,
  SearchResultPage,
  SearchHistoryItem,
  SearchType,
  SearchSortType,
  VideoResult,
  AuthorResult,
  TopicResult,
  createEmptyResultPage
} from '../../Model/SearchModel/SearchModels'
import { SearchApi } from '../../Model/SearchModel/SearchApi'
import { SearchHistoryManager } from '../../Model/SearchModel/SearchHistoryManager'

export class SearchViewModel {
  private api: SearchApi = new SearchApi()
  private historyManager: SearchHistoryManager = new SearchHistoryManager()
  // 热门搜索词
  hotKeywords: HotKeyword[] = []
  // 搜索建议
  suggestions: SearchSuggestion[] = []
  // 搜索历史
  historyList: SearchHistoryItem[] = []
  // 搜索结果
  searchResult: SearchResultPage = createEmptyResultPage()
  // 当前搜索关键词
  currentKeyword: string = ''
  // 当前搜索类型
  currentType: SearchType = SearchType.VIDEO
  // 当前排序方式
  currentSortType: SearchSortType = SearchSortType.COMPREHENSIVE
  // 是否正在加载
  isLoading: boolean = false
  // 是否处于搜索状态
  isSearching: boolean = false

  // 初始化
  async init(context: common.UIAbilityContext): Promise<void> {
    await this.historyManager.init(context)
    await this.loadHistory()
    await this.loadHotKeywords()
  }

  // 加载热门搜索词
  async loadHotKeywords(): Promise<void> {
    this.hotKeywords = await this.api.fetchHotKeywords()
  }

  // 加载搜索历史
  async loadHistory(): Promise<void> {
    this.historyList = await this.historyManager.getHistoryList()
  }

  // 输入变化时获取搜索建议
  async onInputChange(keyword: string): Promise<void> {
    if (keyword.trim().length === 0) {
      this.suggestions = []
      return
    }
    this.suggestions = await this.api.fetchSuggestions(keyword)
  }

  // 执行搜索
  async search(keyword: string, type: SearchType): Promise<void> {
    if (keyword.trim().length === 0) {
      return
    }
    this.currentKeyword = keyword
    this.currentType = type
    this.isSearching = true
    this.isLoading = true

    // 保存搜索历史
    await this.historyManager.addHistory(keyword, type)
    await this.loadHistory()

    // 发起搜索请求
    this.searchResult = await this.api.search(keyword)
    this.isLoading = false
  }

  // 切换排序方式（前端排序，无需重新请求）
  changeSortType(sortType: SearchSortType): void {
    if (sortType === this.currentSortType) {
      return
    }
    this.currentSortType = sortType
    this.applySort()
  }

  // 前端排序逻辑
  private applySort(): void {
    if (this.currentSortType === SearchSortType.LATEST) {
      // 按发布时间降序
      this.searchResult.videoResults.sort(
        (a: VideoResult, b: VideoResult): number => b.date - a.date
      )
    } else if (this.currentSortType === SearchSortType.MOST_PLAYED) {
      // 按播放量降序
      this.searchResult.videoResults.sort(
        (a: VideoResult, b: VideoResult): number => b.consumption.playCount - a.consumption.playCount
      )
    } else {
      // 综合排序：按原顺序（接口默认排序）
    }
  }

  // 切换搜索类型（前端筛选，无需重新请求）
  changeSearchType(type: SearchType): void {
    this.currentType = type
  }

  // 加载更多（使用 nextPageUrl 分页）
  async loadMore(): Promise<void> {
    if (!this.searchResult.hasMore || this.isLoading) {
      return
    }
    this.isLoading = true
    const nextPageUrl: string = this.searchResult.nextPageUrl
    const moreResult: SearchResultPage = await this.api.searchNextPage(nextPageUrl)

    // 合并结果
    const mergedVideos: VideoResult[] = [
      ...this.searchResult.videoResults,
      ...moreResult.videoResults
    ]
    const mergedAuthors: AuthorResult[] = [
      ...this.searchResult.authorResults,
      ...moreResult.authorResults
    ]
    const mergedTopics: TopicResult[] = [
      ...this.searchResult.topicResults,
      ...moreResult.topicResults
    ]

    this.searchResult = {
      videoResults: mergedVideos,
      authorResults: mergedAuthors,
      topicResults: mergedTopics,
      totalCount: moreResult.totalCount,
      hasMore: moreResult.hasMore,
      nextPageUrl: moreResult.nextPageUrl
    }

    // 合并后重新应用当前排序
    this.applySort()
    this.isLoading = false
  }

  // 删除单条历史
  async removeHistory(keyword: string): Promise<void> {
    await this.historyManager.removeHistory(keyword)
    await this.loadHistory()
  }

  // 清空所有历史
  async clearHistory(): Promise<void> {
    await this.historyManager.clearHistory()
    await this.loadHistory()
  }

  // 退出搜索状态
  exitSearch(): void {
    this.isSearching = false
    this.currentKeyword = ''
    this.suggestions = []
    this.searchResult = createEmptyResultPage()
  }

  // 释放资源
  destroy(): void {
    this.api.close()
  }
}
