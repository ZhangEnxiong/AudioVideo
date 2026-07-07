export interface Fault{
  fullLog:string
  module:string
  pid:number
  reason:string
  summary:string
  timestamp:number
  type:number
  uid:number
}

export interface Faults{
  faults:Fault[]
}

