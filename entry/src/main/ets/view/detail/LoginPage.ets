import { AppRepository } from '../../viewmodel/AppRepository';
import { AppRouter } from '../../utils/AppRouter';
import { MOCK_VERIFY_CODE } from '../../model/MockData';

/**
 * 登录页（设计稿未给出此页，按同一套视觉 token 补齐）
 * 暂无后端：验证码为本地演示码，登录只切换 AppStorage 里的登录态。
 * 后续接真接口时，把 onGetCode / onLogin / onWechatLogin 换成 viewmodel 的 http 调用即可，
 * 页面结构不用改。
 */
@Component
export struct LoginPage {
  @State phone: string = '';
  @State code: string = '';
  @State agreed: boolean = false;
  @State countdown: number = 0;
  @State tip: string = '';
  private timerId: number = -1;

  /** 普通自定义组件只有 3 个生命周期；这里只做定时器清理，不修改状态 */
  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private isPhoneValid(): boolean {
    return this.phone.length === 11 && this.phone.charAt(0) === '1';
  }

  private isCodeValid(): boolean {
    return this.code.length === 6;
  }

  private canLogin(): boolean {
    return this.isPhoneValid() && this.isCodeValid() && this.agreed;
  }

  private startCountdown(): void {
    this.countdown = 60;
    this.timerId = setInterval((): void => {
      this.countdown = this.countdown - 1;
      if (this.countdown <= 0) {
        clearInterval(this.timerId);
        this.timerId = -1;
      }
    }, 1000);
  }

  private onGetCode(): void {
    this.tip = '';
    if (this.countdown > 0) {
      return;
    }
    if (!this.isPhoneValid()) {
      this.tip = '请输入正确的 11 位手机号';
      return;
    }
    // 演示环境无短信通道，直接把演示码填入输入框
    this.code = MOCK_VERIFY_CODE;
    this.tip = `演示验证码 ${MOCK_VERIFY_CODE}，已自动填入`;
    this.startCountdown();
  }

  private onLogin(): void {
    this.tip = '';
    if (!this.isPhoneValid()) {
      this.tip = '请输入正确的 11 位手机号';
      return;
    }
    if (!this.isCodeValid()) {
      this.tip = '请输入 6 位验证码';
      return;
    }
    if (!this.agreed) {
      this.tip = '请先同意《用户协议》与《隐私政策》';
      return;
    }
    if (this.code !== MOCK_VERIFY_CODE) {
      this.tip = `验证码不正确，演示码为 ${MOCK_VERIFY_CODE}`;
      return;
    }
    AppRepository.login(this.phone);
    this.finishLogin();
  }

  private onWechatLogin(): void {
    this.tip = '';
    if (!this.agreed) {
      this.tip = '请先同意《用户协议》与《隐私政策》';
      return;
    }
    AppRepository.loginWithWechat();
    this.finishLogin();
  }

  /**
   * 登录成功：先 pop 回「我的」页，再消费登录前暂存的动作，自动继续原来想进的页面。
   * pop 与随后的 push 在同一同步流程内，与 clearAndPush 的处理方式一致。
   */
  private finishLogin(): void {
    AppRouter.back();
    const pending: (() => void) | null = AppRepository.getInstance().consumePendingAction();
    if (pending !== null) {
      const run: () => void = pending as () => void;
      run();
    }
  }

  /** 放弃登录：清掉暂存动作，避免下次进入登录页时误触发上次的入口 */
  private cancelLogin(): void {
    AppRepository.getInstance().clearPendingAction();
    AppRouter.back();
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(26)
          .fontColor($r('app.color.text_title'))
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.cancelLogin();
          })
        Text('登录')
          .fontSize($r('app.float.font_size_subtitle'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_title'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('游客浏览')
          .fontSize($r('app.float.font_size_caption'))
          .fontColor($r('app.color.primary'))
          .onClick(() => {
            this.cancelLogin();
          })
      }
      .width('100%')
      .padding({ top: 10, bottom: 6 })

      Scroll() {
        Column() {
          Column() {
            Stack({ alignContent: Alignment.Center }) {
              Text('陇')
                .fontSize(34)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.bg_card'))
            }
            .width(76)
            .height(76)
            .backgroundColor($r('app.color.primary'))
            .borderRadius(38)

            Text($r('app.string.app_name'))
              .fontSize($r('app.float.font_size_title'))
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary'))
              .margin({ top: 14 })
            Text($r('app.string.app_slogan'))
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_muted'))
              .margin({ top: 6 })
          }
          .width('100%')
          .margin({ top: 24, bottom: 28 })

          Column() {
            Text('手机号登录')
              .fontSize($r('app.float.font_size_subtitle'))
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_title'))
              .width('100%')
            Text('未注册的手机号将自动创建账号')
              .fontSize($r('app.float.font_size_caption'))
              .fontColor($r('app.color.text_muted'))
              .width('100%')
              .margin({ top: 4, bottom: 18 })

            // $$this 双向绑定时不要再写 onChange，否则会覆盖框架内部的绑定回调
            Row() {
              Text('+86')
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_title'))
                .margin({ right: 10 })
              TextInput({ text: $$this.phone, placeholder: '请输入手机号' })
                .type(InputType.Number)
                .maxLength(11)
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_title'))
                .placeholderColor($r('app.color.text_muted'))
                .backgroundColor(Color.Transparent)
                .padding(0)
                .layoutWeight(1)
            }
            .width('100%')
            .height(46)
            .padding({ left: 14, right: 14 })
            .backgroundColor($r('app.color.bg_page'))
            .borderRadius(10)

            Row() {
              TextInput({ text: $$this.code, placeholder: '请输入验证码' })
                .type(InputType.Number)
                .maxLength(6)
                .fontSize($r('app.float.font_size_body'))
                .fontColor($r('app.color.text_title'))
                .placeholderColor($r('app.color.text_muted'))
                .backgroundColor(Color.Transparent)
                .padding(0)
                .layoutWeight(1)
              Text(this.countdown > 0 ? `${this.countdown}s 后重发` : '获取验证码')
                .fontSize($r('app.float.font_size_caption'))
                .fontColor(this.countdown > 0 ? $r('app.color.text_muted') : $r('app.color.primary'))
                .padding({ left: 8, top: 6, bottom: 6 })
                .onClick(() => {
                  this.onGetCode();
                })
            }
            .width('100%')
            .height(46)
            .padding({ left: 14, right: 10 })
            .backgroundColor($r('app.color.bg_page'))
            .borderRadius(10)
            .margin({ top: 12 })

            if (this.tip !== '') {
              Text(this.tip)
                .fontSize(11)
                .fontColor($r('app.color.accent'))
                .width('100%')
                .margin({ top: 8 })
            }

            Row() {
              Checkbox()
                .select($$this.agreed)
                .selectedColor($r('app.color.primary'))
                .width(18)
                .height(18)
              Text('我已阅读并同意《用户协议》与《隐私政策》')
                .fontSize(11)
                .fontColor($r('app.color.text_body'))
                .layoutWeight(1)
                .margin({ left: 6 })
                .onClick(() => {
                  this.agreed = !this.agreed;
                  this.tip = '';
                })
            }
            .width('100%')
            .margin({ top: 16 })

            Button('登录')
              .width('100%')
              .height(46)
              .fontSize($r('app.float.font_size_body'))
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.bg_card'))
              .backgroundColor(this.canLogin() ? $r('app.color.primary') : $r('app.color.tab_unselected'))
              .borderRadius(23)
              .enabled(this.canLogin())
              .margin({ top: 20 })
              .onClick(() => {
                this.onLogin();
              })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(18)
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(16)

          Row() {
            Text('')
              .height(1)
              .backgroundColor($r('app.color.divider'))
              .layoutWeight(1)
            Text('其他方式登录')
              .fontSize(11)
              .fontColor($r('app.color.text_muted'))
              .margin({ left: 10, right: 10 })
            Text('')
              .height(1)
              .backgroundColor($r('app.color.divider'))
              .layoutWeight(1)
          }
          .width('100%')
          .margin({ top: 26, bottom: 18 })

          Row() {
            Text('微')
              .fontSize(13)
              .fontColor($r('app.color.bg_card'))
              .width(24)
              .height(24)
              .borderRadius(12)
              .textAlign(TextAlign.Center)
              .backgroundColor('#2E9B57')
            Text('微信一键登录')
              .fontSize($r('app.float.font_size_body'))
              .fontColor($r('app.color.text_title'))
              .margin({ left: 8 })
          }
          .width('100%')
          .height(44)
          .justifyContent(FlexAlign.Center)
          .backgroundColor($r('app.color.bg_card'))
          .border({ width: 1, color: $r('app.color.divider') })
          .borderRadius(22)
          .onClick(() => {
            this.onWechatLogin();
          })

          Text('演示环境 · 不涉及真实账号与短信发送')
            .fontSize(11)
            .fontColor($r('app.color.text_muted'))
            .margin({ top: 24, bottom: 24 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor($r('app.color.bg_page'))
  }
}
