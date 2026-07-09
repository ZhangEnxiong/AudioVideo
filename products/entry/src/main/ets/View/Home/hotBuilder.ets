@Builder
export  function hotBuilder(){
    Column({space:10}){
      Image($r('app.media.startIcon'))
        .width('100%')
        .height(100)
        .borderRadius(8)
      Row({space:5}){
        Image($r('app.media.startIcon')).width(40).height(40).borderRadius(20).clip(true)
        Column(){
          Text("123")
          Text("123")
        }
      }.width('100%')
    }
}