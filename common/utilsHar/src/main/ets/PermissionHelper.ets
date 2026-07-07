import { abilityAccessCtrl, bundleManager, Permissions } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';

/**
 * 权限检查结果
 */
export interface PermissionCheckResult {
  allGranted: boolean;      // 是否所有权限都已授权
  grantedList: string[];    // 已授权的权限列表
  deniedList: string[];     // 未授权的权限列表（包括拒绝和不再询问）
}

/**
 * 权限管理助手，提供权限检查、申请、确保授权等通用能力
 */
export class PermissionHelper {
  private static tokenId: number | null = null;

  /**
   * 获取当前应用的 tokenId（应用身份标识，用于权限校验）
   * 结果会被静态缓存，避免重复获取
   */
  private static async getTokenId(): Promise<number> {
    if (PermissionHelper.tokenId !== null) {
      return PermissionHelper.tokenId;
    }
    try {
      const bundleInfo = bundleManager.getBundleInfoForSelfSync(
        bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION
      );
      const tokenId = bundleInfo.appInfo.accessTokenId;
      PermissionHelper.tokenId = tokenId;
      return tokenId;
    } catch (error) {
      const err = error as BusinessError;
      throw new Error(`获取 tokenId 失败: ${err.message}`);
    }
  }

  /**
   * 检查权限状态（仅检查，不弹窗）
   * @param permissions 权限列表
   * @returns 授权结果，包含哪些已授权、哪些未授权
   */
  static async checkPermissions(permissions: Permissions[]): Promise<PermissionCheckResult> {
    const tokenId = await PermissionHelper.getTokenId();
    const atManager = abilityAccessCtrl.createAtManager();

    const grantedList: string[] = [];
    const deniedList: string[] = [];

    for (const permission of permissions) {
      try {
        const result = atManager.checkAccessTokenSync(tokenId, permission);
        if (result === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
          grantedList.push(permission);
        } else {
          deniedList.push(permission);
        }
      } catch (error) {
        deniedList.push(permission);
      }
    }

    return {
      allGranted: grantedList.length === permissions.length,
      grantedList,
      deniedList,
    };
  }

  /**
   * 申请权限（自动弹窗）
   * 内部会先检查，仅申请未授权的权限，申请后重新检查并返回最终状态
   * @param context UIAbilityContext，用于弹窗
   * @param permissions 需要申请的权限列表
   * @returns 申请后的最终授权结果
   */
  static async requestPermissions(
    context: common.UIAbilityContext,
    permissions: Permissions[]
  ): Promise<PermissionCheckResult> {
    const beforeCheck = await PermissionHelper.checkPermissions(permissions);
    if (beforeCheck.allGranted) {
      return beforeCheck;
    }

    // 筛选出真正需要申请（未授权）的权限
    const needRequestPermissions = permissions.filter(p => !beforeCheck.grantedList.includes(p));
    if (needRequestPermissions.length === 0) {
      return beforeCheck;
    }

    const atManager = abilityAccessCtrl.createAtManager();
    try {
      await atManager.requestPermissionsFromUser(context, needRequestPermissions);
      // 申请后重新检查所有权限的最终状态
      const afterCheck = await PermissionHelper.checkPermissions(permissions);
      return afterCheck;
    } catch (error) {
      const err = error as BusinessError;
      throw new Error(`申请权限失败: ${err.message}`);
    }
  }
}