import { rcp } from '@kit.RemoteCommunicationKit'
import { BusinessError } from '@kit.BasicServicesKit'
import {
  HotKeyword,
  SearchSuggestion,
  SearchResultPage,
  VideoResult,
  AuthorResult,
  TopicResult,
  VideoCover,
  VideoAuthor,
  VideoConsumption,
  createEmptyResultPage
} from './SearchModels'

// 接口基础地址
const BASE_URL: string = 'https://baobab.kaiyanapp.com/api'

// 热门搜索词接口：/api/v3/queries/hot
const HOT_KEYWORD_URL: string = `${BASE_URL}/v3/queries/hot`

// 搜索视频接口：/api/v1/search?query=关键词
const SEARCH_URL: string = `${BASE_URL}/v1/search`

// 搜索联想词接口：/api/v1/search/suggest?query=关键词
const SUGGEST_URL: string = `${BASE_URL}/v1/search/suggest`

// ========== JSON 解析辅助函数 ==========

// 安全获取字符串字段
function getStringField(obj: Record<string, Object>, key: string, defaultValue: string = ''): string {
  const val: Object | undefined = obj[key]
  if (val === undefined || val === null) {
    return defaultValue
  }
  return val as string
}

// 安全获取数字字段
function getNumberField(obj: Record<string, Object>, key: string, defaultValue: number = 0): number {
  const val: Object | undefined = obj[key]
  if (val === undefined || val === null) {
    return defaultValue
  }
  return val as number
}

// 安全获取嵌套对象字段
function getObjectField(obj: Record<string, Object>, key: string): Record<string, Object> | null {
  const val: Object | undefined = obj[key]
  if (val === undefined || val === null) {
    return null
  }
  return val as Record<string, Object>
}

// 解析视频封面信息
function parseVideoCover(raw: Record<string, Object> | null): VideoCover {
  if (raw === null) {
    const emptyCover: VideoCover = { feed: '', detail: '' }
    return emptyCover
  }
  const cover: VideoCover = {
    feed: getStringField(raw, 'feed'),
    detail: getStringField(raw, 'detail')
  }
  return cover
}

// 解析视频作者信息
function parseVideoAuthor(raw: Record<string, Object> | null): VideoAuthor {
  if (raw === null) {
    const emptyAuthor: VideoAuthor = {
      id: 0,
      name: '',
      icon: '',
      description: ''
    }
    return emptyAuthor
  }
  const author: VideoAuthor = {
    id: getNumberField(raw, 'id'),
    name: getStringField(raw, 'name'),
    icon: getStringField(raw, 'icon'),
    description: getStringField(raw, 'description')
  }
  return author
}

// 解析视频消费统计
function parseVideoConsumption(raw: Record<string, Object> | null): VideoConsumption {
  if (raw === null) {
    const emptyConsumption: VideoConsumption = {
      collectionCount: 0,
      shareCount: 0,
      replyCount: 0,
      playCount: 0
    }
    return emptyConsumption
  }
  const consumption: VideoConsumption = {
    collectionCount: getNumberField(raw, 'collectionCount'),
    shareCount: getNumberField(raw, 'shareCount'),
    replyCount: getNumberField(raw, 'replyCount'),
    playCount: getNumberField(raw, 'playCount')
  }
  return consumption
}

// 解析单个视频结果（itemList 中 type === 'video' 的项）
function parseVideoItem(data: Record<string, Object>): VideoResult {
  const video: VideoResult = {
    id: getNumberField(data, 'id'),
    title: getStringField(data, 'title'),
    description: getStringField(data, 'description'),
    cover: parseVideoCover(getObjectField(data, 'cover')),
    author: parseVideoAuthor(getObjectField(data, 'author')),
    duration: getNumberField(data, 'duration'),
    consumption: parseVideoConsumption(getObjectField(data, 'consumption')),
    date: getNumberField(data, 'date'),
    type: 'video'
  }
  return video
}

// 解析 followCard 类型（提取内嵌的 video 内容）
function parseFollowCardItem(data: Record<string, Object>): VideoResult | null {
  const content: Record<string, Object> | null = getObjectField(data, 'content')
  if (content === null) {
    return null
  }
  const innerData: Record<string, Object> | null = getObjectField(content, 'data')
  if (innerData === null) {
    return null
  }
  const innerType: string = getStringField(content, 'type')
  if (innerType !== 'video') {
    return null
  }
  return parseVideoItem(innerData)
}

// 解析 briefCard 类型（作者信息）
function parseAuthorItem(data: Record<string, Object>): AuthorResult {
  const author: AuthorResult = {
    id: getNumberField(data, 'id'),
    name: getStringField(data, 'title'),
    icon: getStringField(data, 'icon'),
    description: getStringField(data, 'description'),
    followCount: getNumberField(data, 'followCount'),
    videoCount: getNumberField(data, 'videoNum'),
    type: 'briefCard'
  }
  return author
}

// 解析 textCard 类型（话题标签）
function parseTopicItem(data: Record<string, Object>): TopicResult {
  const topic: TopicResult = {
    id: getNumberField(data, 'id'),
    text: getStringField(data, 'text'),
    type: 'textCard'
  }
  return topic
}

// 解析热门搜索词列表
function parseHotKeywords(raw: Object | null): HotKeyword[] {
  if (raw === null || raw === undefined) {
    return []
  }
  const data = raw as Record<string, Object>
  const itemListRaw: Object | null = getObjectField(data, 'itemList')
  if (itemListRaw === null) {
    return []
  }
  const itemList = itemListRaw as Object[]
  const result: HotKeyword[] = []
  for (let i = 0; i < itemList.length; i++) {
    const item = itemList[i]
    // itemList 元素可能是字符串，也可能是 { keyword: string } 对象
    if (typeof item === 'string') {
      const hot: HotKeyword = { keyword: item as string, hotIndex: i + 1 }
      result.push(hot)
    } else {
      const itemObj = item as Record<string, Object>
      const keyword: string = getStringField(itemObj, 'keyword')
      if (keyword.length === 0) {
        // 尝试 text 字段
        const text: string = getStringField(itemObj, 'text')
        if (text.length > 0) {
          const hot: HotKeyword = { keyword: text, hotIndex: i + 1 }
          result.push(hot)
        }
      } else {
        const hot: HotKeyword = { keyword: keyword, hotIndex: i + 1 }
        result.push(hot)
      }
    }
  }
  return result
}

// 解析搜索建议列表
function parseSuggestions(raw: Object | null): SearchSuggestion[] {
  if (raw === null || raw === undefined) {
    return []
  }
  const data = raw as Record<string, Object>
  const itemListRaw: Object | null = getObjectField(data, 'itemList')
  if (itemListRaw === null) {
    return []
  }
  const itemList = itemListRaw as Object[]
  const result: SearchSuggestion[] = []
  for (let i = 0; i < itemList.length; i++) {
    const item = itemList[i]
    if (typeof item === 'string') {
      const suggestion: SearchSuggestion = { keyword: item as string }
      result.push(suggestion)
    } else {
      const itemObj = item as Record<string, Object>
      const keyword: string = getStringField(itemObj, 'keyword')
      if (keyword.length === 0) {
        const text: string = getStringField(itemObj, 'text')
        if (text.length > 0) {
          const suggestion: SearchSuggestion = { keyword: text }
          result.push(suggestion)
        }
      } else {
        const suggestion: SearchSuggestion = { keyword: keyword }
        result.push(suggestion)
      }
    }
  }
  return result
}

// 解析搜索结果页
function parseSearchResultPage(raw: Object | null): SearchResultPage {
  if (raw === null || raw === undefined) {
    return createEmptyResultPage()
  }
  const data = raw as Record<string, Object>

  const videoResults: VideoResult[] = []
  const authorResults: AuthorResult[] = []
  const topicResults: TopicResult[] = []

  const itemListRaw: Object | null = getObjectField(data, 'itemList')
  if (itemListRaw !== null) {
    const itemList = itemListRaw as Object[]
    for (let i = 0; i < itemList.length; i++) {
      const item = itemList[i] as Record<string, Object>
      const type: string = getStringField(item, 'type')
      const itemData: Record<string, Object> | null = getObjectField(item, 'data')
      if (itemData === null) {
        continue
      }

      if (type === 'video') {
        const video: VideoResult = parseVideoItem(itemData)
        videoResults.push(video)
      } else if (type === 'followCard') {
        const video: VideoResult | null = parseFollowCardItem(itemData)
        if (video !== null) {
          videoResults.push(video)
        }
      } else if (type === 'briefCard') {
        const author: AuthorResult = parseAuthorItem(itemData)
        authorResults.push(author)
      } else if (type === 'textCard') {
        const topic: TopicResult = parseTopicItem(itemData)
        topicResults.push(topic)
      }
    }
  }

  const nextPageUrl: string = getStringField(data, 'nextPageUrl')
  const totalCount: number = getNumberField(data, 'count', videoResults.length)

  const page: SearchResultPage = {
    videoResults: videoResults,
    authorResults: authorResults,
    topicResults: topicResults,
    totalCount: totalCount,
    hasMore: nextPageUrl.length > 0,
    nextPageUrl: nextPageUrl
  }
  return page
}

// ========== API 请求类 ==========

export class SearchApi {
  private session: rcp.Session | null = null

  constructor() {
    this.session = rcp.createSession()
  }

  // 获取热门搜索词
  // 接口：https://baobab.kaiyanapp.com/api/v3/queries/hot
  async fetchHotKeywords(): Promise<HotKeyword[]> {
    if (this.session === null) {
      return []
    }
    try {
      const response = await this.session.get(HOT_KEYWORD_URL)
      const bodyStr: string = response.body?.toString() ?? ''
      const parsed: Object | null = JSON.parse(bodyStr)
      return parseHotKeywords(parsed)
    } catch (err) {
      const be = err as BusinessError
      console.error(`fetchHotKeywords failed: code=${be.code}, message=${be.message}`)
      return []
    }
  }

  // 获取搜索联想词（输入时实时联想）
  // 接口：https://baobab.kaiyanapp.com/api/v1/search/suggest?query=关键词
  async fetchSuggestions(query: string): Promise<SearchSuggestion[]> {
    if (this.session === null || query.trim().length === 0) {
      return []
    }
    try {
      const url: string = `${SUGGEST_URL}?query=${encodeURIComponent(query)}`
      const response = await this.session.get(url)
      const bodyStr: string = response.body?.toString() ?? ''
      const parsed: Object | null = JSON.parse(bodyStr)
      return parseSuggestions(parsed)
    } catch (err) {
      const be = err as BusinessError
      console.error(`fetchSuggestions failed: code=${be.code}, message=${be.message}`)
      return []
    }
  }

  // 执行搜索，获取搜索结果
  // 接口：https://baobab.kaiyanapp.com/api/v1/search?query=关键词
  async search(query: string): Promise<SearchResultPage> {
    if (this.session === null || query.trim().length === 0) {
      return createEmptyResultPage()
    }
    try {
      const url: string = `${SEARCH_URL}?query=${encodeURIComponent(query)}`
      const response = await this.session.get(url)
      const bodyStr: string = response.body?.toString() ?? ''
      const parsed: Object | null = JSON.parse(bodyStr)
      return parseSearchResultPage(parsed)
    } catch (err) {
      const be = err as BusinessError
      console.error(`search failed: code=${be.code}, message=${be.message}`)
      return createEmptyResultPage()
    }
  }

  // 加载更多页（使用 nextPageUrl）
  async searchNextPage(nextPageUrl: string): Promise<SearchResultPage> {
    if (this.session === null || nextPageUrl.length === 0) {
      return createEmptyResultPage()
    }
    try {
      const response = await this.session.get(nextPageUrl)
      const bodyStr: string = response.body?.toString() ?? ''
      const parsed: Object | null = JSON.parse(bodyStr)
      return parseSearchResultPage(parsed)
    } catch (err) {
      const be = err as BusinessError
      console.error(`searchNextPage failed: code=${be.code}, message=${be.message}`)
      return createEmptyResultPage()
    }
  }

  // 关闭会话，释放资源
  close(): void {
    if (this.session !== null) {
      this.session.close()
      this.session = null
    }
  }
}
