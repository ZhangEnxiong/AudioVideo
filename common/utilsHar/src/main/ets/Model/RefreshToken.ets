export interface RefreshToken{
  renewalToken:string
}

interface Result{
  accessToken:string
  avatar:string
  nickname:string
  renewalToken:string
}
export interface Token{
  code:number
  msg:string
  resTime:string
  result:Result
  tips:string
}