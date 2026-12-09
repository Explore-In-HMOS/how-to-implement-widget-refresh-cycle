import { Want } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { formBindingData, FormExtensionAbility, formInfo } from '@kit.FormKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { FormRefreshUtil } from '../common/FormRefreshUtil';

const DOMAIN: number = 0x0000;
const TAG: string = 'EntryFormAbility';

export default class EntryFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId: string = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string ?? '';
    if (formId.length > 0) {
      FormRefreshUtil.registerForm(this.context, formId);
      FormRefreshUtil.armNextRefresh(formId);
    }
    const data = FormRefreshUtil.buildData(this.context, formId, 'onAddForm');
    return formBindingData.createFormBindingData(data);
  }

  onUpdateForm(formId: string): void {
    FormRefreshUtil.updateForm(this.context, formId, 'onUpdateForm').then(() => {
      FormRefreshUtil.armNextRefresh(formId);
    }).catch((err: BusinessError) => {
      hilog.error(DOMAIN, TAG, 'updateForm failed, code=%{public}d, message=%{public}s', err.code, err.message);
    });
  }

  onFormEvent(formId: string, message: string): void {
    hilog.info(DOMAIN, TAG, 'onFormEvent formId=%{public}s, message=%{public}s', formId, message);
    if (message === 'refresh') {
      FormRefreshUtil.refreshNow(this.context, formId, 'onFormEvent').catch((err: BusinessError) => {
        hilog.error(DOMAIN, TAG, 'refreshNow failed, code=%{public}d, message=%{public}s', err.code, err.message);
      });
    } else if (message === 'arm') {
      FormRefreshUtil.armNextRefresh(formId);
    }
  }

  onRemoveForm(formId: string): void {
    FormRefreshUtil.unregisterForm(this.context, formId);
  }

  onAcquireFormState(want: Want): formInfo.FormState {
    return formInfo.FormState.READY;
  }
}
