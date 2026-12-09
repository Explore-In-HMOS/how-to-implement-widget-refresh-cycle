import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { FormRefreshUtil } from '../common/FormRefreshUtil';

@Entry
@Component
struct Index {
  @State status: string = 'Add the Refresh Cycle widget, then use these controls to arm and maintain its refresh cycle.';

  private getContext(): common.Context | undefined {
    return this.getUIContext().getHostContext();
  }

  private refreshAll(): void {
    const context: common.Context | undefined = this.getContext();
    if (!context) {
      this.status = 'Ability context is unavailable.';
      return;
    }
    const formIds: string[] = FormRefreshUtil.getFormIds(context);
    if (formIds.length === 0) {
      this.status = 'No widget on screen. Add the Refresh Cycle widget first.';
      return;
    }
    FormRefreshUtil.refreshAll(context, 'Index').then(() => {
      this.status = `Refreshed ${formIds.length} widget(s) and armed the next 5-minute cycle.`;
    }).catch((err: BusinessError) => {
      this.status = `Refresh failed: ${err.message}`;
    });
  }

  private armAll(): void {
    const context: common.Context | undefined = this.getContext();
    if (!context) {
      this.status = 'Ability context is unavailable.';
      return;
    }
    const formIds: string[] = FormRefreshUtil.getFormIds(context);
    if (formIds.length === 0) {
      this.status = 'No widget on screen. Add the Refresh Cycle widget first.';
      return;
    }
    FormRefreshUtil.armAll(context);
    this.status = `Armed the next refresh for ${formIds.length} widget(s).`;
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text($r('app.string.index_title'))
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111827')
          .width('100%')

        Text($r('app.string.index_desc'))
          .fontSize(13)
          .fontColor('#4B5563')
          .width('100%')

        Column({ space: 6 }) {
          Text('updateDuration: 1 hour (form_config.json)')
            .fontSize(12)
            .fontColor('#1F2937')
            .width('100%')
          Text('setFormNextRefreshTime: 5 minutes (onAddForm / onUpdateForm / onFormEvent)')
            .fontSize(12)
            .fontColor('#1F2937')
            .width('100%')
          Text('onUpdateForm re-arms setFormNextRefreshTime after every refresh')
            .fontSize(12)
            .fontColor('#1F2937')
            .width('100%')
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#E5E7EB')
        .borderRadius(12)

        Button($r('app.string.refresh_all'))
          .width('100%')
          .height(40)
          .backgroundColor('#2563EB')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.refreshAll();
          })

        Button($r('app.string.arm_all'))
          .width('100%')
          .height(40)
          .backgroundColor('#374151')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.armAll();
          })

        Text(this.status)
          .fontSize(12)
          .fontColor('#111827')
          .width('100%')
          .padding(12)
          .backgroundColor('#F3F4F6')
          .borderRadius(12)
      }
      .padding(16)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
