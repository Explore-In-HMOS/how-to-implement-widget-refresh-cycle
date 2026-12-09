import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { formBindingData, formProvider } from '@kit.FormKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN: number = 0x0000;
const TAG: string = 'FormRefreshUtil';
const PREF_NAME: string = 'form_refresh_cycle';
const FORM_IDS_KEY: string = 'form_ids';

export const REFRESH_INTERVAL_MINUTES: number = 5;

export interface WidgetData {
  formId: string;
  title: string;
  time: string;
  count: string;
  source: string;
  interval: string;
  cycle: string;
}

function logError(action: string, error: BusinessError): void {
  hilog.error(DOMAIN, TAG, '%{public}s failed, code=%{public}d, message=%{public}s',
    action, error.code, error.message);
}

function getStore(context: common.Context): preferences.Preferences | undefined {
  try {
    return preferences.getPreferencesSync(context, { name: PREF_NAME });
  } catch (error) {
    logError('getPreferencesSync', error as BusinessError);
    return undefined;
  }
}

function pad(value: number): string {
  return value < 10 ? `0${value}` : `${value}`;
}

function formatTime(date: Date): string {
  return `${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
}

export class FormRefreshUtil {
  static registerForm(context: common.Context, formId: string): void {
    const store: preferences.Preferences | undefined = getStore(context);
    if (!store) {
      return;
    }
    try {
      const formIds: string[] = store.getSync(FORM_IDS_KEY, []) as string[];
      if (!formIds.includes(formId)) {
        formIds.push(formId);
        store.putSync(FORM_IDS_KEY, formIds);
        store.flush().catch((error: BusinessError) => {
          logError('flush', error);
        });
      }
    } catch (error) {
      logError('registerForm', error as BusinessError);
    }
  }

  static unregisterForm(context: common.Context, formId: string): void {
    const store: preferences.Preferences | undefined = getStore(context);
    if (!store) {
      return;
    }
    try {
      const formIds: string[] = store.getSync(FORM_IDS_KEY, []) as string[];
      const index: number = formIds.indexOf(formId);
      if (index >= 0) {
        formIds.splice(index, 1);
        store.putSync(FORM_IDS_KEY, formIds);
      }
      store.deleteSync(`${formId}_count`);
      store.deleteSync(`${formId}_source`);
      store.flush().catch((error: BusinessError) => {
        logError('flush', error);
      });
    } catch (error) {
      logError('unregisterForm', error as BusinessError);
    }
  }

  static getFormIds(context: common.Context): string[] {
    const store: preferences.Preferences | undefined = getStore(context);
    if (!store) {
      return [];
    }
    try {
      return store.getSync(FORM_IDS_KEY, []) as string[];
    } catch (error) {
      logError('getFormIds', error as BusinessError);
      return [];
    }
  }

  static buildData(context: common.Context, formId: string, source: string): WidgetData {
    let count: number = 1;
    const store: preferences.Preferences | undefined = getStore(context);
    if (store) {
      try {
        count = (store.getSync(`${formId}_count`, 0) as number) + 1;
        store.putSync(`${formId}_count`, count);
        store.putSync(`${formId}_source`, source);
        store.flush().catch((error: BusinessError) => {
          logError('flush', error);
        });
      } catch (error) {
        logError('buildData', error as BusinessError);
      }
    }
    return {
      formId: formId,
      title: 'Refresh Cycle',
      time: formatTime(new Date()),
      count: `${count}`,
      source: source,
      interval: `${REFRESH_INTERVAL_MINUTES} min`,
      cycle: 'setFormNextRefreshTime + updateDuration'
    };
  }

  static armNextRefresh(formId: string): void {
    try {
      formProvider.setFormNextRefreshTime(formId, REFRESH_INTERVAL_MINUTES).catch((error: BusinessError) => {
        logError('setFormNextRefreshTime', error);
      });
    } catch (error) {
      logError('setFormNextRefreshTime', error as BusinessError);
    }
  }

  static armAll(context: common.Context): void {
    FormRefreshUtil.getFormIds(context).forEach((formId: string) => {
      FormRefreshUtil.armNextRefresh(formId);
    });
  }

  static updateForm(context: common.Context, formId: string, source: string): Promise<void> {
    const data: WidgetData = FormRefreshUtil.buildData(context, formId, source);
    try {
      return formProvider.updateForm(formId, formBindingData.createFormBindingData(data));
    } catch (error) {
      logError('updateForm', error as BusinessError);
      return Promise.reject(error);
    }
  }

  static refreshNow(context: common.Context, formId: string, source: string): Promise<void> {
    return FormRefreshUtil.updateForm(context, formId, source).then(() => {
      FormRefreshUtil.armNextRefresh(formId);
    });
  }

  static refreshAll(context: common.Context, source: string): Promise<void[]> {
    return Promise.all(FormRefreshUtil.getFormIds(context).map((formId: string) => {
      return FormRefreshUtil.refreshNow(context, formId, source);
    }));
  }
}
