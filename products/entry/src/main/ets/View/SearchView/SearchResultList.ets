import {
  VideoResult, AuthorResult, TopicResult, SearchType
} from '../../Model/SearchModel/SearchModels'

// 格式化播放数量
function formatCount(count: number): string {
  if (count >= 100000000) {
    return `${(count / 100000000).toFixed(1)}亿`
  } else if (count >= 10000) {
    return `${(count / 10000).toFixed(1)}万`
  } else {
    return count.toString()
  }
}

// 格式化时长（秒转 mm:ss）
function formatDuration(seconds: number): string {
  const minutes: number = Math.floor(seconds / 60)
  const secs: number = seconds % 60
  const secStr: string = secs < 10 ? `0${secs}` : secs.toString()
  return `${minutes}:${secStr}`
}

// 视频搜索结果项
@Component
struct VideoResultItem {
  @Prop item: VideoResult

  build() {
    Row({ space: 12 }) {
      // 封面图
      Image(this.item.cover.feed)
        .width(120)
        .height(80)
        .borderRadius(8)
        .backgroundColor('#F0F0F0')

      // 视频信息
      Column({ space: 6 }) {
        Text(this.item.title)
          .fontSize(15)
          .fontColor('#333333')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(this.item.author.name)
          .fontSize(12)
          .fontColor('#999999')
          .maxLines(1)

        Row({ space: 12 }) {
          Text(`${formatCount(this.item.consumption.playCount)}次播放`)
            .fontSize(11)
            .fontColor('#AAAAAA')

          Text(formatDuration(this.item.duration))
            .fontSize(11)
            .fontColor('#AAAAAA')
        }
        .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({
      left: 16,
      right: 16,
      top: 10,
      bottom: 10
    })
    .backgroundColor('#FFFFFF')
  }
}

// 作者搜索结果项
@Component
struct AuthorResultItem {
  @Prop item: AuthorResult

  build() {
    Row({ space: 12 }) {
      // 头像
      Image(this.item.icon)
        .width(50)
        .height(50)
        .borderRadius(25)
        .backgroundColor('#F0F0F0')

      Column({ space: 6 }) {
        Text(this.item.name)
          .fontSize(15)
          .fontColor('#333333')
          .maxLines(1)

        Text(`${formatCount(this.item.followCount)}粉丝 · ${formatCount(this.item.videoCount)}视频`)
          .fontSize(12)
          .fontColor('#999999')

        Text(this.item.description)
          .fontSize(12)
          .fontColor('#AAAAAA')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 关注按钮
      Button('关注')
        .fontSize(13)
        .height(32)
        .borderRadius(16)
        .backgroundColor('#FF4500')
        .fontColor('#FFFFFF')
    }
    .width('100%')
    .padding({
      left: 16,
      right: 16,
      top: 10,
      bottom: 10
    })
    .backgroundColor('#FFFFFF')
  }
}

// 话题搜索结果项
@Component
struct TopicResultItem {
  @Prop item: TopicResult

  build() {
    Row({ space: 12 }) {
      Column({ space: 6 }) {
        Text(`#${this.item.text}`)
          .fontSize(15)
          .fontColor('#333333')
          .maxLines(1)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({
      left: 16,
      right: 16,
      top: 10,
      bottom: 10
    })
    .backgroundColor('#FFFFFF')
  }
}

// 搜索结果列表容器
@Component
export struct SearchResultList {
  @Prop searchType: SearchType
  @Prop videoResults: VideoResult[]
  @Prop authorResults: AuthorResult[]
  @Prop topicResults: TopicResult[]
  @Prop isLoading: boolean
  @Prop hasMore: boolean
  // 加载更多回调
  onLoadMore: () => void = (): void => {
  }

  build() {
    Column() {
      if (this.isLoading && this.videoResults.length === 0
        && this.authorResults.length === 0 && this.topicResults.length === 0) {
        // 加载中状态
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#FF4500')
          Text('搜索中...')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 8 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        // 根据搜索类型展示不同列表
        if (this.searchType === SearchType.VIDEO) {
          this.VideoListSection()
        } else if (this.searchType === SearchType.AUTHOR) {
          this.AuthorListSection()
        } else {
          this.TopicListSection()
        }
      }
    }
    .width('100%')
    .height('100%')
  }

  // 视频列表区域
  @Builder
  VideoListSection() {
    List({ space: 1 }) {
      ForEach(this.videoResults, (item: VideoResult) => {
        ListItem() {
          VideoResultItem({ item: item })
        }
      }, (item: VideoResult) => `${item.id}`)

      if (this.hasMore) {
        ListItem() {
          this.LoadMoreItem()
        }
      }
    }
    .width('100%')
    .layoutWeight(1)
    .divider({ strokeWidth: 0.5, color: '#EEEEEE' })
    .onReachEnd(() => {
      if (this.hasMore && !this.isLoading) {
        this.onLoadMore()
      }
    })
  }

  // 作者列表区域
  @Builder
  AuthorListSection() {
    List({ space: 1 }) {
      ForEach(this.authorResults, (item: AuthorResult) => {
        ListItem() {
          AuthorResultItem({ item: item })
        }
      }, (item: AuthorResult) => `${item.id}`)

      if (this.hasMore) {
        ListItem() {
          this.LoadMoreItem()
        }
      }
    }
    .width('100%')
    .layoutWeight(1)
    .divider({ strokeWidth: 0.5, color: '#EEEEEE' })
    .onReachEnd(() => {
      if (this.hasMore && !this.isLoading) {
        this.onLoadMore()
      }
    })
  }

  // 话题列表区域
  @Builder
  TopicListSection() {
    List({ space: 1 }) {
      ForEach(this.topicResults, (item: TopicResult) => {
        ListItem() {
          TopicResultItem({ item: item })
        }
      }, (item: TopicResult) => `${item.id}`)

      if (this.hasMore) {
        ListItem() {
          this.LoadMoreItem()
        }
      }
    }
    .width('100%')
    .layoutWeight(1)
    .divider({ strokeWidth: 0.5, color: '#EEEEEE' })
    .onReachEnd(() => {
      if (this.hasMore && !this.isLoading) {
        this.onLoadMore()
      }
    })
  }

  // 加载更多项
  @Builder
  LoadMoreItem() {
    Row() {
      if (this.isLoading) {
        LoadingProgress().width(20).height(20)
        Text('加载更多...')
          .fontSize(13)
          .fontColor('#999999')
          .margin({ left: 8 })
      } else {
        Text('上拉加载更多')
          .fontSize(13)
          .fontColor('#999999')
      }
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.onLoadMore()
    })
  }
}
