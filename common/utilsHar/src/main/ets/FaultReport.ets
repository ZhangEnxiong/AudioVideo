import { FaultLogger } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Fault, Faults } from './Model/faults';

export async function getLog(faultType: FaultLogger.FaultType) {
  let faults:Faults = {faults:[]}
  let fault:Fault
  try {
    let value: Array<FaultLogger.FaultLogInfo> = await FaultLogger.query(faultType);
    if (value) {
      console.info("value length is " + value.length);
      let len: number = value.length;
      for (let i = 0; i < len; i++) {
        fault = {
          fullLog:value[i].fullLog,
          module:value[i].module,
          pid:value[i].pid,
          reason:value[i].reason,
          summary:value[i].summary,
          timestamp:value[i].timestamp,
          type:value[i].type,
          uid:value[i].uid
        }
        faults.faults.push(fault)
        console.info("log: " + i);
        console.info("Log pid: " + value[i].pid);
        console.info("Log uid: " + value[i].uid);
        console.info("Log type: " + value[i].type);
        console.info("Log timestamp: " + value[i].timestamp);
        console.info("Log reason: " + value[i].reason);
        console.info("Log module: " + value[i].module);
        console.info("Log summary: " + value[i].summary);
        console.info("Log text: " + value[i].fullLog);
      }
    }
  } catch (err) {
    console.error(`code: ${(err as BusinessError).code}, message: ${(err as BusinessError).message}`);
  }
  return faults
}