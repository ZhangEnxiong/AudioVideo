@Builder
export function classifyPage(){
  Grid(){
    GridItem(){
      Image($r('app.media.startIcon'))
    }.border({width:1,color:Color.Black})
    GridItem(){
      Image($r('app.media.startIcon'))
    }.border({width:1,color:Color.Black})
  }.columnsTemplate('1fr 1fr')
  .width("100%")
  .layoutWeight(1)
  .padding({ left: 5, right: 5 })
  .columnsGap(5)
  .rowsGap(5)
}