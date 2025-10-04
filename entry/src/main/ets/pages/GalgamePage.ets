import router from '@ohos.router';

// 定义角色接口
interface Character {
  name: string;
  color: string;
}

// 定义对话项接口
interface DialogueItem {
  role?: Character;
  narrator?: boolean;
  text?: string;
  image?: string;
  background?: string;
  sound?: string;
  imagePosition?: 'left' | 'center' | 'right'; // 添加图片位置属性
  bgm?:string;
  stopBgm?:boolean;
}

@Component
struct CharacterDialog {
  @Prop name: string = '';
  @Prop text: string = '';
  @Prop image: string = '';
  @Prop isNvl: boolean = false;
  @Prop imagePosition: 'left' | 'center' | 'right' = 'left'; // 添加图片位置属性

  build() {
    if (this.isNvl) {
      // NVL模式对话框
      Row() {
        if (this.image !== '') {
          Image($rawfile(this.image))
            .width(160)
            .height(160)
            .borderRadius(80)
            .margin({ right: 16 })
        }
        Column() {
          if (this.name !== '') {
            Text(this.name)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#c8c8ff')
          }
          Text(this.text)
            .fontSize(24)
            .maxLines(3)
        }
        .layoutWeight(1)
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#00000080')
    } else {
      // ADV模式对话框 - 支持图片位置
      Column() {
        if (this.image !== '') {
          Row() {
            // 根据图片位置添加空白填充
            if (this.imagePosition === 'center') {
              Blank()
                .layoutWeight(1)
            } else if (this.imagePosition === 'right') {
              Blank()
                .layoutWeight(1)
            }
            
            Image($rawfile(this.image))
              .width(200)
              .height(200)
              .borderRadius(100)
            
            if (this.imagePosition === 'center') {
              Blank()
                .layoutWeight(1)
            } else if (this.imagePosition === 'left') {
              Blank()
                .layoutWeight(1)
            }
          }
          .width('100%')
          .margin({ bottom: 16 })
        }
        if (this.name !== '') {
          Text(this.name)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#c8c8ff')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })
        }
        Text(this.text)
          .fontSize(28)
          .maxLines(4)
          .textAlign(TextAlign.Start)
      }
      .width('100%')
      .padding(24)
      .backgroundColor('#00000080')
    }
  }
}

@Entry
@Component
struct GalgamePage {
  // 角色定义
  private role1: Character = { name: 'a', color: '#c8c8ff' };

  // 场景背景
  @State currentBackground: string = 'rawfile/images/bg1.jpg';
  @State currentName: string = '';
  @State currentText: string = '点击屏幕开始游戏';
  @State currentImage: string = '';
  @State isNvlMode: boolean = false;

  // 游戏状态
  @State currentStep: number = 0;
  @State gameEnded: boolean = false;

    // 对话内容
  private dialogues: DialogueItem[] = [
    { role: this.role1, text: '你好' },
    { background: '' },
  ];

  aboutToAppear() {
    // 初始化游戏
  }

  playNextDialogue() {
    if (this.currentStep >= this.dialogues.length) {
      this.gameEnded = true;
      this.currentText = 'END - 点击返回主菜单';
      return;
    }

    const dialogue = this.dialogues[this.currentStep];
    
    // 处理背景切换
    if (dialogue.background) {
      this.currentBackground = dialogue.background;
    }
    
    // 处理角色对话
    if (dialogue.role) {
      this.currentName = dialogue.role.name;
      this.currentText = dialogue.text || '';
      this.currentImage = dialogue.image || '';
      this.isNvlMode = false;
    }
    
    // 处理叙述者
    if (dialogue.narrator) {
      this.currentName = '';
      this.currentText = dialogue.text || '';
      this.currentImage = dialogue.image || '';
      this.isNvlMode = false;
    }
    
    this.currentStep++;
  }

  onScreenTap() {
    if (!this.gameEnded) {
      this.playNextDialogue();
    } else {
      // 游戏结束，返回主菜单
      router.pushUrl({ url: 'pages/Index' });
    }
  }

  build() {
    Stack() {
      // 背景图片
      Image($rawfile(this.currentBackground))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      // 对话框
      Column() {
        Blank()
          .layoutWeight(1)
        
        // 显示对话内容
        CharacterDialog({
          name: this.currentName,
          text: this.currentText,
          image: this.currentImage,
          isNvl: this.isNvlMode,
          imagePosition: this.dialogues[this.currentStep - 1]?.imagePosition || 'left'
        })
        
        // 点击提示
        Text('点击屏幕继续')
          .fontSize(20)
          .fontColor('#ffffff80')
          .alignSelf(ItemAlign.End)
          .margin({ right: 32, bottom: 32 })
      }
      .width('100%')
      .height('100%')
      .onClick(() => {
        this.onScreenTap();
      })
    }
    .width('100%')
    .height('100%')
  }
}
