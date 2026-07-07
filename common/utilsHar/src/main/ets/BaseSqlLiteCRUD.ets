import { relationalStore, ValuesBucket } from '@kit.ArkData';
import { JSON } from '@kit.ArkTS';

// todo 定义sqlLite数据库通用操作 T表示数据库中表的结构类型
export  class BaseSqlLiteCRUD{
  private  rdbInstance:relationalStore.RdbStore | undefined
  // todo 初始化数据库对象
  async initRdbStore(config: relationalStore.StoreConfig,context:Context){
    try {
      // todo 获取关系型数据库对象
      this.rdbInstance =await relationalStore.getRdbStore(context,config)
      // todo 当数据库创建时，数据库默认版本为0
      if (this.rdbInstance.version === 0) {
      }

      console.log("数据库对象获取成功")
    }catch (e) {
      console.log("数据库对象获取异常",JSON.stringify(e))
    }
  }

  // todo 创建表
  createTable(...sqls:string[]){
    try {
      // todo 创建表
      sqls.forEach(async sql=>{
        await this.rdbInstance?.execute(sql)
        console.log("创建表成功",sql)
      })
    }catch (e) {
      console.log("创建表异常",JSON.stringify(e))
    }
  }

  // todo 通用插入方法(返回Promise对象)
  async insertSql<T>(tabName: string, ...records: T[]): Promise<number> {
    if (!this.rdbInstance) {
      console.error("数据库未初始化");
      return -1;
    }
    if (records.length === 0) {
      return 0;
    }

    let successCount = 0;
    for (const record of records) {
      try {
        // 使用异步 insert 方法，返回 Promise<number>，rowId > 0 表示成功
        const rowId = await this.rdbInstance.insert(tabName, record as ValuesBucket);
        if (rowId > 0) {
          successCount++;
        } else {
          console.log(`插入失败，返回值 ${rowId}`);
        }
      } catch (e) {
        console.log("插入异常", JSON.stringify(e));
      }
    }
    console.log(`批量插入完成，成功 ${successCount} / ${records.length} 条`);
    return successCount;
  }

  // todo 单条插入，直接返回自增主键ID
  async insertAndGetId<T>(tabName: string, record: ValuesBucket): Promise<number> {
    if (!this.rdbInstance) {
      console.error("数据库未初始化");
      return -1;
    }
    try {
      const autoIncrementId = await this.rdbInstance.insert(tabName, record as ValuesBucket);
      console.log(`插入成功，自增ID = ${autoIncrementId}`);
      return autoIncrementId; // 直接返回自增ID
    } catch (e) {
      console.log("插入异常", JSON.stringify(e));
      return -1;
    }
  }

  // todo 通用删除方法(返回Promise对象)
  deleteSql(value: relationalStore.ValueType, filed: string, tabName: string): Promise<number> {
    return new Promise((resolve, reject) => {
      if (this.rdbInstance) {
        let predicates = new relationalStore.RdbPredicates(tabName);
        predicates.equalTo(filed, value);
        this.rdbInstance.delete(predicates, (err, rows) => {
          if (err) {
            console.log("删除异常", JSON.stringify(err));
            reject(err);
          } else {
            console.log("删除成功", rows);
            resolve(rows);
          }
        });
      } else {
        reject(new Error("数据库未初始化"));
      }
    });
  }

  // todo 通用更新方法(返回Promise对象)
  updateSql<T>(value: relationalStore.ValueType, filed: string, record: T, tabName: string): Promise<number> {
    return new Promise((resolve, reject) => {
      if (!this.rdbInstance) {
        reject(new Error("数据库未初始化"));
        return;
      }
      let predicates = new relationalStore.RdbPredicates(tabName);
      predicates.equalTo(filed, value);
      this.rdbInstance.update(record as ValuesBucket, predicates, (err, rows) => {
        if (err) {
          console.error("更新异常", JSON.stringify(err));
          reject(err);
        } else {
          console.log("更新成功，影响行数", rows);
          resolve(rows);
        }
      });
    });
  }

  // todo 通用查询方法
  querySql<T>(tabName: string,queryFileds:string[],value?: relationalStore.ValueType, filed?: string):Promise<Array<T>>{
    return new Promise((resolve, reject)=>{
      if (this.rdbInstance) {
        let predicates = new relationalStore.RdbPredicates(tabName);

        if (value && filed) {
          predicates.equalTo(filed, value);
        }

        this.rdbInstance.query(predicates, (err, resultSet) => {
          if (err) {
            reject(err)
            console.log("查询异常", JSON.stringify(err))
            return
          }
          // todo 定义临时接受数组值
          let records: Array<Record<string, relationalStore.ValueType>> = []
          while (resultSet.goToNextRow()) {
            let tempRecord: Record<string, relationalStore.ValueType> = {}
            queryFileds.forEach(key=>{
              let result = resultSet.getValue(resultSet.getColumnIndex(key))
              tempRecord[key] = result
            })
            records.push(tempRecord)
          }
          console.log("querySql 原始记录:", JSON.stringify(records));
          resolve(records as T[])
        })
      }
    })
  }
}