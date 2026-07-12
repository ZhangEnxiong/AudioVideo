// 桥接 NAPI 原生模块 libloginhar.so，供 ArkTS 侧 import 使用
import loginhar from 'libloginhar.so';

export { loginhar };
export default loginhar;
