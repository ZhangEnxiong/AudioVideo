import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { SearchHistoryItem, SearchType } from './SearchModels'

const PREFERENCES_NAME: string = 'search_history_prefs'
const HISTORY_KEY: string = 'search_history_list'
const MAX_HISTORY_SIZE: number = 20

// JSON 解析辅助函数：将 Object | null 转换为 SearchHistoryItem 数组
function parseHistoryList(raw: Object | null): SearchHistoryItem[] {
  if (raw === null || raw === undefined) {
    return []
  }
  const arr = raw as Object[]
  const result: SearchHistoryItem[] = []
  for (let i = 0; i < arr.length; i++) {
    const item = arr[i] as Record<string, Object>
    const historyItem: SearchHistoryItem = {
      keyword: item['keyword'] as string,
      timestamp: item['timestamp'] as number,
      type: item['type'] as SearchType
    }
    result.push(historyItem)
  }
  return result
}

export class SearchHistoryManager {
  private prefs: preferences.Preferences | null = null

  // 初始化，获取 Preferences 实例
  async init(context: common.UIAbilityContext): Promise<void> {
    try {
      this.prefs = await preferences.getPreferences(context, PREFERENCES_NAME)
    } catch (err) {
      console.error(`SearchHistoryManager init failed: ${JSON.stringify(err)}`)
    }
  }

  // 获取所有搜索历史
  async getHistoryList(): Promise<SearchHistoryItem[]> {
    if (this.prefs === null) {
      return []
    }
    try {
      const raw: Object | null = await this.prefs.get(HISTORY_KEY, null)
      return parseHistoryList(raw)
    } catch (err) {
      console.error(`getHistoryList failed: ${JSON.stringify(err)}`)
      return []
    }
  }

  // 添加一条搜索历史（自动去重，新记录置顶，超出上限截断）
  async addHistory(keyword: string, type: SearchType): Promise<void> {
    if (keyword.trim().length === 0 || this.prefs === null) {
      return
    }

    const currentList: SearchHistoryItem[] = await this.getHistoryList()
    // 去重：移除已存在的相同关键词记录
    const filteredList: SearchHistoryItem[] = currentList.filter(
      (item: SearchHistoryItem): boolean => item.keyword !== keyword
    )

    // 创建新记录
    const newItem: SearchHistoryItem = {
      keyword: keyword,
      timestamp: Date.now(),
      type: type
    }

    // 置顶插入
    filteredList.unshift(newItem)

    // 截断到最大数量
    const trimmedList: SearchHistoryItem[] =
      filteredList.length > MAX_HISTORY_SIZE
        ? filteredList.slice(0, MAX_HISTORY_SIZE)
        : filteredList

    try {
      await this.prefs.put(HISTORY_KEY, JSON.stringify(trimmedList))
      await this.prefs.flush()
    } catch (err) {
      console.error(`addHistory failed: ${JSON.stringify(err)}`)
    }
  }

  // 删除单条搜索历史
  async removeHistory(keyword: string): Promise<void> {
    if (this.prefs === null) {
      return
    }
    const currentList: SearchHistoryItem[] = await this.getHistoryList()
    const filteredList: SearchHistoryItem[] = currentList.filter(
      (item: SearchHistoryItem): boolean => item.keyword !== keyword
    )
    try {
      await this.prefs.put(HISTORY_KEY, JSON.stringify(filteredList))
      await this.prefs.flush()
    } catch (err) {
      console.error(`removeHistory failed: ${JSON.stringify(err)}`)
    }
  }

  // 清空所有搜索历史
  async clearHistory(): Promise<void> {
    if (this.prefs === null) {
      return
    }
    try {
      await this.prefs.delete(HISTORY_KEY)
      await this.prefs.flush()
    } catch (err) {
      console.error(`clearHistory failed: ${JSON.stringify(err)}`)
    }
  }
}
