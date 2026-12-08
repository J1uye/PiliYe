<div align="center">
  <img width="140" height="140" src="assets/images/piliye_logo.png" alt="PiliYe Logo" />
  <h1>PiliYe</h1>
  <p>基于 <strong>PiliPlus</strong> 二次定制的 Flutter 第三方 BiliBili 客户端 · 融入 <strong>Miuix (HyperOS)</strong> 澎湃视觉风格</p>
</div>

---

## 项目说明

**PiliYe** 是由 [J1uye](https://github.com/J1uye) 基于开源项目 **[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)** Fork 而来的个人定制版本。

在完整保留上游核心功能的前提下，本仓库采用**低侵入、独立目录隔离**的改造方式，重点探索更克制、通透、高流畅的澎湃风（Miuix）界面体验，同时便于持续同步上游原库更新。

### 定制特性

- **独立架构设计**：所有定制主题、配置、组件与页面集中维护于 `lib/piliye_miuix/` 目录，最大限度减少对上游原库代码的侵入。
- **Miuix 澎湃主题层**：支持浅色（`#F7F7F7` + 纯白卡片）与深色（`#000000` + `#1A1A1A` 卡片）双态层次，提供超椭圆大圆角（Squircle）卡片与多套主题种子色（澎湃蓝 / 哔哩粉 / 松石绿 / 星夜紫）。
- **悬浮胶囊底栏**：首页底部提供磨砂悬浮胶囊导航栏，支持跟手下滑隐藏与一键切回原版底栏。
- **Folme 澎湃物理动画**：内置基于阻尼谐振子公式的 Folme 弹簧曲线，提供联动缩放页面转场（`MIUI 澎湃`）与移动端列表橡皮筋阻尼回弹。
- **独立身份与共存**：使用独立 Android 包名（`com.j1uye.piliye`）、应用名与专属澎湃图标，可与原版 PiliPlus 共存。
- **PiliYe · Miuix 外观中心**：在设置页提供独立入口，可随时开关澎湃外观、切换主题色与体验自定义交互组件。

### 适配平台

继承自上游 PiliPlus，支持 Android、iOS、平板（Pad）、Windows 与 Linux。

---

## 分支与同步约定

- `main`：保持与上游 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 一致，用于拉取原库最新更新。
- `piliye-dev`：PiliYe 专属开发与定制分支。

---

## 来源与声明

本项目（**PiliYe**）仅出于个人兴趣进行学习、定制与测试，请于下载后 24 小时内删除。所用 API 皆来自公开网络整理，不提供任何破解内容。

- **本仓库 Fork 自**：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- **致敬原作者**：[guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- **致敬上游作者**：[orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)

感谢各位原作者与开源社区的无私贡献与开源精神。

---

## 致谢

感谢以下优秀的开源项目与设计灵感：

- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [compose-miuix-ui/miuix](https://github.com/compose-miuix-ui/miuix)（HyperOS 澎湃 UI 设计风格参考）
- [ChuxinNeko/flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix)（Folme 物理弹簧动效思路参考）
- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- 以及所有为上游项目与 Flutter 生态做出贡献的开发者们。
