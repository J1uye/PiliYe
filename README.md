<div align="center">
  <img width="140" height="140" src="assets/images/piliye_logo.png" alt="PiliYe Logo" />
  <h1>PiliYe</h1>
  <p>基于 <strong>PiliPlus</strong> 二次定制的 Flutter 第三方 BiliBili 客户端 · 融入 <strong>Miuix (HyperOS)</strong> 澎湃视觉风格</p>
</div>

---

## 项目说明

**PiliYe** 是由 [J1uye](https://github.com/J1uye) 基于开源项目 **[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)** 进行深度定制的个人客户端版本。

在完整保留上游核心功能的前提下，本仓库采用**低侵入、独立目录隔离**的改造方式，重点探索更克制、通透、高流畅的澎湃风（Miuix）界面与一镜到底交互体验，同时保留持续同步上游原库更新的能力。

### 定制特性

- **独立架构设计**：所有定制主题、配置、组件与页面集中维护于 `lib/piliye_miuix/` 目录，最大限度减少对上游原库代码的侵入。
- **Miuix 澎湃主题层**：支持浅色（`#F7F7F7` + 纯白卡片）与深色（`#000000` + `#1A1A1A` 卡片）双态层次，提供超椭圆大圆角（Squircle）卡片与多套主题种子色（澎湃蓝 / 哔哩粉 / 松石绿 / 星夜紫）。
- **悬浮胶囊底栏**：首页底部提供紧凑精致的磨砂悬浮胶囊导航栏，内置 Folme 物理弹簧滑行指示器，支持跟手下滑隐藏与一键切回原版底栏。
- **Haze 通透磨砂与渐进模糊**：默认内置多层通透磨砂玻璃表面、顶部渐进式羽化模糊与弹窗景深虚化，兼顾视觉通透度与跨端流畅度。
- **SharedView 一镜到底无缝转场**：点击视频卡片时从原卡片位置与圆角展开，伴随动态背景高斯模糊与卡片封面无缝交叉融合，返回时精准缩回原位。
- **Folme 澎湃物理动画**：内置基于阻尼谐振子公式的 Folme 弹簧曲线，提供联动缩放页面转场（`MIUI 澎湃`）与移动端列表橡皮筋阻尼回弹。
- **独立身份与共存**：使用独立 Android 包名（`com.j1uye.piliye`）、应用名与全平台专属澎湃图标，可与原版 PiliPlus 共存。
- **PiliYe · Miuix 外观中心**：在设置页提供独立入口，可随时开关澎湃外观、一镜到底转场、切换主题色与体验自定义交互组件。

### 适配平台

继承自上游 PiliPlus，支持 Android、iOS、平板（Pad）、Windows 与 Linux。

---

## 分支与同步约定

- `main`：保持与上游 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 一致，用于拉取原库最新更新。
- `piliye-dev`：PiliYe 专属开发与定制分支。

---

## 来源与声明

本项目（**PiliYe**）仅出于个人兴趣进行学习、定制与测试，请于下载后 24 小时内删除。所用 API 皆来自公开网络整理，不提供任何破解内容。

- **本仓库基于**：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- **致敬原作者**：[guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- **致敬上游作者**：[orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)

感谢各位原作者与开源社区的无私贡献与开源精神。

---

## 致谢

感谢以下优秀的开源项目与设计灵感：

- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [jay3-yy/BiliPai](https://github.com/jay3-yy/BiliPai)（一镜到底交互体验与纯净 B 站客户端设计参考）
- [compose-miuix-ui/miuix](https://github.com/compose-miuix-ui/miuix)（HyperOS 澎湃 UI 设计风格参考）
- [ChuxinNeko/flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix)（Folme 物理弹簧动效思路参考）
- [itgsa_sharedviewkit/SharedViewDemo](https://gitee.com/itgsa_sharedviewkit/SharedViewDemo)（金标联盟一镜到底无缝转场理念参考）
- [chrisbanes/haze](https://github.com/chrisbanes/haze)（实时背景磨砂与渐进式模糊视觉效果参考）
- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- 以及所有为上游项目与 Flutter 生态做出贡献的开发者们。
