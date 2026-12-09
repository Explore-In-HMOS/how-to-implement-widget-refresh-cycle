let storageLocal = new LocalStorage();

@Entry(storageLocal)
@Component
struct WidgetCard {
  @LocalStorageProp('title') title: string = 'Refresh Cycle';
  @LocalStorageProp('time') time: string = '--:--:--';
  @LocalStorageProp('count') count: string = '0';
  @LocalStorageProp('source') source: string = 'onAddForm';
  @LocalStorageProp('interval') interval: string = '5 min';
  @LocalStorageProp('cycle') cycle: string = '';

  build() {
    Column() {
      Row() {
        Text(this.title)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#F9FAFB')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        Text(`#${this.count}`)
          .fontSize(11)
          .fontColor('#93C5FD')
      }
      .width('100%')

      Text(this.time)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .maxLines(1)

      Column() {
        Text(`Source: ${this.source}`)
          .fontSize(9)
          .fontColor('#D1D5DB')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`Next: ${this.interval}`)
          .fontSize(9)
          .fontColor('#D1D5DB')
          .maxLines(1)
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Button('Refresh now')
        .fontSize(10)
        .height(24)
        .width('100%')
        .backgroundColor('#2563EB')
        .fontColor('#FFFFFF')
        .onClick(() => {
          postCardAction(this, {
            action: 'message',
            params: {
              message: 'refresh'
            }
          });
        })
    }
    .width('100%')
    .height('100%')
    .padding(8)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor('#111827')
    .borderRadius(16)
  }
}
