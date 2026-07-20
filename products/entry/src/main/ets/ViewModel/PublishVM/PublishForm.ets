import { PublishFormData, TagInfo, VisibilityType } from '../../Model/PublishModel/PublishModels'

@Component
export struct PublishForm {
  @Prop formData: PublishFormData
  onFormChange: (data: PublishFormData) => void = () => {}

  // todo 可用标签列表
  @State availableTags: TagInfo[] = this.initTags()
  // todo 标签选择面板是否展开
  @State isTagPanelOpen: boolean = false

  build() {
    Column({ space: 16 }) {
      // todo 标题输入
      this.buildTitleSection()

      // todo 描述输入
      this.buildDescriptionSection()

      // todo 标签选择
      this.buildTagSection()

      // todo 可见性设置
      this.buildVisibilitySection()

      // todo 互动设置
      this.buildInteractionSection()
    }
    .width('100%')
  }

  // todo 初始化标签列表
  initTags(): TagInfo[] {
    const rawTags: string[] = ['生活', '美食', '旅行', '科技', '音乐', '游戏', '体育', '知识']
    const tags: TagInfo[] = []
    for (let i = 0; i < rawTags.length; i++) {
      const tag: TagInfo = {
        id: `tag_${i}`,
        name: rawTags[i],
        isSelected: false
      }
      tags.push(tag)
    }
    return tags
  }

  // todo 标题输入区域
  @Builder
  buildTitleSection() {
    Column({ space: 8 }) {
      Row() {
        Text('标题')
          .fontSize(14)
          .fontColor('#333333')
        Text('*')
          .fontSize(14)
          .fontColor('#FF0000')
      }

      TextInput({
        text: this.formData.title,
        placeholder: '请输入视频标题（最多50字）'
      })
        .maxLength(50)
        .height(48)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')
        .onChange((value: string) => {
          const newData: PublishFormData = {
            title: value,
            description: this.formData.description,
            coverUri: this.formData.coverUri,
            tags: this.formData.tags,
            visibility: this.formData.visibility,
            allowComment: this.formData.allowComment,
            allowDownload: this.formData.allowDownload
          }
          this.onFormChange(newData)
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  // todo 描述输入区域
  @Builder
  buildDescriptionSection() {
    Column({ space: 8 }) {
      Text('描述')
        .fontSize(14)
        .fontColor('#333333')

      TextArea({
        text: this.formData.description,
        placeholder: '添加视频描述（最多200字）'
      })
        .maxLength(200)
        .height(100)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')
        .onChange((value: string) => {
          const newData: PublishFormData = {
            title: this.formData.title,
            description: value,
            coverUri: this.formData.coverUri,
            tags: this.formData.tags,
            visibility: this.formData.visibility,
            allowComment: this.formData.allowComment,
            allowDownload: this.formData.allowDownload
          }
          this.onFormChange(newData)
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  // todo 标签选择区域
  @Builder
  buildTagSection() {
    Column({ space: 8 }) {
      Row() {
        Text('标签')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Text(`已选 ${this.formData.tags.length}/3`)
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')

      // 已选标签展示
      if (this.formData.tags.length > 0) {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.availableTags.filter((t: TagInfo) => this.formData.tags.includes(t.id)),
            (tag: TagInfo) => {
              Row({ space: 4 }) {
                Text(`# ${tag.name}`)
                  .fontSize(12)
                  .fontColor('#007DFF')
                Text('×')
                  .fontSize(12)
                  .fontColor('#999999')
                  .onClick(() => {
                    this.toggleTag(tag.id)
                  })
              }
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor('#E6F0FF')
              .borderRadius(12)
              .margin({ right: 8, bottom: 8 })
            }, (tag: TagInfo) => tag.id)
        }
        .width('100%')
      }

      // 添加标签按钮
      if (this.formData.tags.length < 3) {
        Text('+ 添加标签')
          .fontSize(13)
          .fontColor('#007DFF')
          .onClick(() => {
            this.isTagPanelOpen = !this.isTagPanelOpen
          })
      }

      // 标签选择面板
      if (this.isTagPanelOpen) {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.availableTags, (tag: TagInfo) => {
            Text(`# ${tag.name}`)
              .fontSize(13)
              .fontColor(this.formData.tags.includes(tag.id) ? '#FFFFFF' : '#333333')
              .backgroundColor(this.formData.tags.includes(tag.id) ? '#007DFF' : '#F5F5F5')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .borderRadius(16)
              .margin({ right: 8, bottom: 8 })
              .onClick(() => {
                this.toggleTag(tag.id)
              })
          }, (tag: TagInfo) => tag.id)
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#FAFAFA')
        .borderRadius(8)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  // todo 切换标签选中状态
  toggleTag(tagId: string): void {
    const currentTags: string[] = [...this.formData.tags]
    const index: number = currentTags.indexOf(tagId)
    if (index >= 0) {
      currentTags.splice(index, 1)
    } else {
      if (currentTags.length >= 3) {
        return
      }
      currentTags.push(tagId)
    }
    const newData: PublishFormData = {
      title: this.formData.title,
      description: this.formData.description,
      coverUri: this.formData.coverUri,
      tags: currentTags,
      visibility: this.formData.visibility,
      allowComment: this.formData.allowComment,
      allowDownload: this.formData.allowDownload
    }
    this.onFormChange(newData)
  }

  // todo 可见性设置
  @Builder
  buildVisibilitySection() {
    Column({ space: 8 }) {
      Text('可见范围')
        .fontSize(14)
        .fontColor('#333333')

      Row({ space: 16 }) {
        this.buildVisibilityOption('公开', VisibilityType.PUBLIC)
        this.buildVisibilityOption('仅粉丝', VisibilityType.FOLLOWERS)
        this.buildVisibilityOption('私密', VisibilityType.PRIVATE)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  // todo 可见性选项
  @Builder
  buildVisibilityOption(label: string, value: VisibilityType) {
    Row({ space: 6 }) {
      Radio({ value: value, group: 'visibility' })
        .checked(this.formData.visibility === value)
        .onChange((isChecked: boolean) => {
          if (isChecked) {
            const newData: PublishFormData = {
              title: this.formData.title,
              description: this.formData.description,
              coverUri: this.formData.coverUri,
              tags: this.formData.tags,
              visibility: value,
              allowComment: this.formData.allowComment,
              allowDownload: this.formData.allowDownload
            }
            this.onFormChange(newData)
          }
        })
      Text(label)
        .fontSize(13)
        .fontColor('#333333')
    }
  }

  // todo 互动设置
  @Builder
  buildInteractionSection() {
    Column({ space: 12 }) {
      Text('互动设置')
        .fontSize(14)
        .fontColor('#333333')

      Row() {
        Text('允许评论')
          .fontSize(13)
          .layoutWeight(1)
        Toggle({ type: ToggleType.Switch, isOn: this.formData.allowComment })
          .onChange((isOn: boolean) => {
            const newData: PublishFormData = {
              title: this.formData.title,
              description: this.formData.description,
              coverUri: this.formData.coverUri,
              tags: this.formData.tags,
              visibility: this.formData.visibility,
              allowComment: isOn,
              allowDownload: this.formData.allowDownload
            }
            this.onFormChange(newData)
          })
      }
      .width('100%')

      Row() {
        Text('允许下载')
          .fontSize(13)
          .layoutWeight(1)
        Toggle({ type: ToggleType.Switch, isOn: this.formData.allowDownload })
          .onChange((isOn: boolean) => {
            const newData: PublishFormData = {
              title: this.formData.title,
              description: this.formData.description,
              coverUri: this.formData.coverUri,
              tags: this.formData.tags,
              visibility: this.formData.visibility,
              allowComment: this.formData.allowComment,
              allowDownload: isOn
            }
            this.onFormChange(newData)
          })
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
