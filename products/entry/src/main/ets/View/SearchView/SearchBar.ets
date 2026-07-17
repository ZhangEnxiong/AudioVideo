// components/search/SearchBar.ets

@Component
export struct SearchBar {
  @Prop placeholder: string = '搜索视频、作者、话题'
  @Prop inputText: string = ''
  @Prop autoFocus: boolean = false

  onInputChange: (keyword: string) => void = (_keyword: string): void => {}
  onSubmit: (keyword: string) => void = (_keyword: string): void => {}
  onClear: () => void = (): void => {}

  private controller: SearchController = new SearchController()

  build() {
    Row({ space: 8 }) {
      Search({
        value: this.inputText,
        placeholder: this.placeholder,
        controller: this.controller
      })
        .searchIcon({ color: '#999999' })
        .placeholderColor('#999999')
        .placeholderFont({ size: 14 })
        .textFont({ size: 15 })
        .height(40)
        .borderRadius(20)
        .backgroundColor('#F5F5F5')
        .layoutWeight(1)
        .onSubmit((value: string) => {
          if (value.trim().length > 0) {
            this.onSubmit(value)
          }
        })
        .onChange((value: string) => {
          // 当输入内容被清空（用户点击清除按钮或手动删除全部内容）时触发 onClear
          if (value.length === 0) {
            this.onClear()
          } else {
            this.onInputChange(value)
          }
        })

      Text('取消')
        .fontSize(15)
        .fontColor('#666666')
        .onClick(() => {
          this.onClear()
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
  }
}
