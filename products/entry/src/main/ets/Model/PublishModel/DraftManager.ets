import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { DraftInfo } from './PublishModels'

class DraftManagerClass {
  private prefName: string = 'publish_draft_prefs'
  private draftKey: string = 'draft_list'

  // todo 保存草稿
  async saveDraft(draft: DraftInfo): Promise<void> {
    const context: common.UIAbilityContext | null = AppStorage.get('abilityContext') as common.UIAbilityContext
    if (context === null) {
      console.error('保存草稿失败: abilityContext 为空')
      throw new Error('abilityContext 为空')
    }
    const pref: preferences.Preferences = await preferences.getPreferences(context, this.prefName)

    // 读取已有草稿列表
    const existingJson: string = (await pref.get(this.draftKey, '[]')) as string
    const parsed: Object | null = JSON.parse(existingJson)
    if (parsed === null) {
      return
    }
    const drafts: DraftInfo[] = parsed as DraftInfo[]

    // 检查是否已存在同名草稿（覆盖更新）
    const existIndex: number = drafts.findIndex((d: DraftInfo) => d.id === draft.id)
    if (existIndex >= 0) {
      drafts[existIndex] = draft
    } else {
      drafts.push(draft)
    }

    // 写回存储
    await pref.put(this.draftKey, JSON.stringify(drafts))
    await pref.flush()
  }

  // todo 获取所有草稿
  async getAllDrafts(): Promise<DraftInfo[]> {
    const context: common.UIAbilityContext | null = AppStorage.get('abilityContext') as common.UIAbilityContext
    if (context === null) {
      console.error('获取草稿失败: abilityContext 为空')
      return []
    }
    const pref: preferences.Preferences = await preferences.getPreferences(context, this.prefName)
    const json: string = (await pref.get(this.draftKey, '[]')) as string
    const parsed: Object | null = JSON.parse(json)
    if (parsed === null) {
      return []
    }
    return parsed as DraftInfo[]
  }

  // todo 获取指定草稿
  async getDraft(draftId: string): Promise<DraftInfo | null> {
    const drafts = await this.getAllDrafts()
    const draft = drafts.find((d: DraftInfo) => d.id === draftId)
    return draft || null
  }

  // todo 删除草稿
  async deleteDraft(draftId: string): Promise<void> {
    const context: common.UIAbilityContext | null = AppStorage.get('abilityContext') as common.UIAbilityContext
    if (context === null) {
      console.error('删除草稿失败: abilityContext 为空')
      throw new Error('abilityContext 为空')
    }
    const pref: preferences.Preferences = await preferences.getPreferences(context, this.prefName)
    const json: string = (await pref.get(this.draftKey, '[]')) as string
    const parsed: Object | null = JSON.parse(json)
    if (parsed === null) {
      return
    }
    const drafts: DraftInfo[] = parsed as DraftInfo[]
    const filtered: DraftInfo[] = drafts.filter((d: DraftInfo) => d.id !== draftId)
    await pref.put(this.draftKey, JSON.stringify(filtered))
    await pref.flush()
  }
}

export const DraftManager: DraftManagerClass = new DraftManagerClass()
