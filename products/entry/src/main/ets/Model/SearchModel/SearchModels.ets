// 搜索类型枚举
export enum SearchType {
  VIDEO = 'video',
  AUTHOR = 'author',
  TOPIC = 'topic'
}

// 搜索结果排序方式
export enum SearchSortType {
  COMPREHENSIVE = 'comprehensive',
  LATEST = 'latest',
  MOST_PLAYED = 'most_PLAYED'
}

// 热门搜索词模型
export interface HotKeyword {
  keyword: string
  hotIndex: number
}

// 搜索建议词模型
export interface SearchSuggestion {
  keyword: string
}

// 视频封面信息
export interface VideoCover {
  feed: string
  detail: string
}

// 视频作者信息（嵌套在视频数据中）
export interface VideoAuthor {
  id: number
  name: string
  icon: string
  description: string
}

// 视频消费统计信息
export interface VideoConsumption {
  collectionCount: number
  shareCount: number
  replyCount: number
  playCount: number
}

// 视频搜索结果模型
export interface VideoResult {
  id: number
  title: string
  description: string
  cover: VideoCover
  author: VideoAuthor
  duration: number
  consumption: VideoConsumption
  date: number
  type: string
}

// 作者搜索结果模型（briefCard 类型）
export interface AuthorResult {
  id: number
  name: string
  icon: string
  description: string
  followCount: number
  videoCount: number
  type: string
}

// 话题搜索结果模型（textCard 类型）
export interface TopicResult {
  id: number
  text: string
  type: string
}

// 统一搜索结果页
export interface SearchResultPage {
  videoResults: VideoResult[]
  authorResults: AuthorResult[]
  topicResults: TopicResult[]
  totalCount: number
  hasMore: boolean
  nextPageUrl: string
}

// 搜索历史记录模型
export interface SearchHistoryItem {
  keyword: string
  timestamp: number
  type: SearchType
}

// 创建空搜索结果页的工厂函数
export function createEmptyResultPage(): SearchResultPage {
  return {
    videoResults: [],
    authorResults: [],
    topicResults: [],
    totalCount: 0,
    hasMore: false,
    nextPageUrl: ''
  }
}
