<h1 align="center"><img src="assets/icon/icon.png" width="36" alt="" /> Glacier</h1>

<p align="center">面向 Android 的媒体浏览器与播放器，支持本地目录、WebDAV 和 Emby。</p>

<p align="center"><strong><a href="https://github.com/HlONGlin/Glacier/releases">Android 下载</a></strong> · <a href="ANDROID_WALKTHROUGH.md">真机使用指南</a> · <a href="#开发">本地构建</a></p>

<p align="center"><img src="assets/feature/readme/glacier-preview.jpg" width="800" alt="Glacier 真机预览：目录画廊、Emby 专属首页和影片详情" /></p>

<p align="center"><sub>查看原图：<a href="assets/feature/readme/default-layout-gallery.png">默认目录画廊</a> · <a href="assets/feature/readme/emby-home-top.png">Emby 首页</a> · <a href="assets/feature/readme/sea-video-details.png">影片详情</a></sub></p>

## 主要功能

- **多种媒体来源**：浏览本地目录、WebDAV 和 Emby 媒体库。
- **按自己的方式浏览**：搜索、标签筛选和排序；目录提供列表、画廊与网格三种布局。
- **顺手的图片查看**：支持缩放、分页与连续浏览，返回目录时定位到上次浏览项。
- **完整的移动播放体验**：横竖屏播放、倍速、手势跳转、字幕、播放列表和续播。
- **Emby 专属界面**：从媒体库和继续观看进入内容，并查看影片与剧集详情。
- **资料由自己掌握**：导出或恢复账号、收藏、标签与设置；账号凭据可使用口令加密后备份。

## 默认 UI

默认界面围绕收藏夹和目录浏览组织。可以从收藏夹进入文件夹，并在列表、画廊和网格布局之间切换。

<table>
  <tr>
    <td align="center"><img src="assets/feature/readme/default-favorites-home.png" width="260" alt="默认 UI 收藏夹首页完整页面，显示卡片和列表切换" /><br /><sub>收藏夹首页</sub></td>
    <td align="center"><img src="assets/feature/readme/default-folder-entry.png" width="260" alt="默认 UI 文件夹入口完整页面，显示 Photos 和 Videos 目录" /><br /><sub>文件夹入口</sub></td>
  </tr>
</table>

### 文件夹布局

以下截图展示默认目录浏览中的列表、画廊和网格视图。

<table>
  <tr>
    <td align="center"><img src="assets/feature/readme/default-layout-list.png" width="240" alt="默认 UI 图片目录列表布局" /><br /><sub>列表</sub></td>
    <td align="center"><img src="assets/feature/readme/default-layout-gallery.png" width="240" alt="默认 UI 图片目录画廊布局" /><br /><sub>画廊</sub></td>
    <td align="center"><img src="assets/feature/readme/default-layout-grid.png" width="240" alt="默认 UI 图片目录网格布局" /><br /><sub>网格</sub></td>
  </tr>
</table>

### 图片查看

支持分页切换单张图片，也支持纵向连续浏览整个目录。

<table>
  <tr>
    <td align="center"><img src="assets/feature/readme/default-image-viewer-paged.png" width="100%" alt="默认 UI 图片查看器分页浏览，横屏显示单张图片与页码控件" /><br /><sub>分页浏览</sub></td>
    <td align="center"><img src="assets/feature/readme/default-image-viewer-continuous.png" width="100%" alt="默认 UI 图片查看器连续浏览，纵向排列目录图片" /><br /><sub>连续浏览</sub></td>
  </tr>
</table>

## Emby 专属 UI

Emby 模式提供独立首页，并可浏览媒体库分类、文件夹、图片和视频。以下界面素材来自 Emby 测试库，由 Android 真机截取。

### Emby 首页

<table>
  <tr>
    <td align="center"><img src="assets/feature/readme/emby-home-top.png" width="260" alt="Emby 专属首页主视觉和继续观看" /><br /><sub>首页与继续观看</sub></td>
    <td align="center"><img src="assets/feature/readme/emby-home-shelves.jpg" width="260" alt="Emby 专属首页的继续观看、资源库和媒体库区域" /><br /><sub>首页内容分区</sub></td>
  </tr>
</table>

### Emby 媒体库

<table>
  <tr>
    <td align="center"><img src="assets/feature/readme/emby-library-categories.jpg" width="240" alt="Emby 媒体库分类" /><br /><sub>媒体库分类</sub></td>
    <td align="center"><img src="assets/feature/readme/emby-library-folders.jpg" width="240" alt="Emby Photos 和 Videos 媒体目录" /><br /><sub>媒体目录</sub></td>
    <td align="center"><img src="assets/feature/readme/emby-photos.jpg" width="240" alt="Emby 图片媒体视图" /><br /><sub>图片视图</sub></td>
  </tr>
</table>

<details>
<summary>查看 Emby 首页下方的媒体库</summary>

<p align="center"><a href="assets/feature/readme/emby-home-scroll.png"><img src="assets/feature/readme/emby-home-scroll.png" width="280" alt="Emby 首页滚动后的媒体库内容" /></a></p>

</details>

### Emby 视频与播放

从 Emby 视频列表打开影片详情，或从上次进度继续观看。示例影片没有可用的字幕轨道。

<table>
  <tr>
    <td align="center"><img src="assets/feature/readme/sea-video-details.png" width="240" alt="海岸动画详情和媒体信息" /><br /><sub>影片详情</sub></td>
    <td align="center"><img src="assets/feature/readme/sea-player-portrait.jpg" width="240" alt="海岸动画竖屏播放器" /><br /><sub>竖屏播放</sub></td>
    <td align="center"><img src="assets/feature/readme/sea-resume.jpg" width="240" alt="从 06:06 继续播放海岸动画" /><br /><sub>从 06:06 续播</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="assets/feature/readme/sea-playlist-full.png" width="240" alt="海岸动画播放列表" /><br /><sub>播放列表</sub></td>
    <td align="center"><img src="assets/feature/readme/sea-subtitles-full.png" width="240" alt="字幕选择面板，显示当前视频没有可用字幕" /><br /><sub>字幕面板</sub></td>
    <td align="center"><img src="assets/feature/readme/emby-videos-top.png" width="240" alt="Emby Videos 列表首屏" /><br /><sub>Videos 列表（共 15 项）</sub></td>
  </tr>
</table>

<details>
<summary>Videos 列表下滑后的其余项目</summary>

<p align="center">
  <a href="assets/feature/readme/emby-videos-scroll.png"><img src="assets/feature/readme/emby-videos-scroll.png" width="280" alt="Emby Videos 列表下滑后的其余项目" /></a>
</p>

</details>

<p align="center"><a href="assets/feature/readme/sea-player-landscape.jpg"><img src="assets/feature/readme/sea-player-landscape.gif" width="800" alt="Emby 测试库视频横屏播放实录，含播放控制和进度条" /></a></p>

<p align="center"><sub>横屏播放实录 · <a href="assets/feature/readme/sea-player-landscape.jpg">查看静态截图</a></sub></p>

完整操作步骤见[真机使用指南](ANDROID_WALKTHROUGH.md)。

## 开发

开发环境：Flutter `3.50.1`、Dart `3.14.0`、JDK 17 和 Android SDK。

```bash
flutter pub get
flutter run
```

运行测试：

```bash
flutter test
```

构建 Android APK：

```bash
flutter build apk --release
```

APK 输出到 `build/app/outputs/flutter-apk/app-release.apk`。覆盖安装需要使用与设备上现有应用相同的签名。

## 技术与目录

Glacier 使用 Flutter 构建，玻璃质感控件来自 [`liquid_glass_widgets`](https://github.com/DFelten/liquid_glass_widgets)，媒体播放使用 `media_kit`、`media_kit_video` 和 `video_player`。

| 目录 | 内容 |
| --- | --- |
| `lib/emby/` | Emby 专属界面、媒体库与详情 |
| `lib/player/` | 播放器控制、字幕和播放进度 |
| `lib/image/` | 图片查看、预加载与连续浏览 |
| `lib/pages/` | 收藏夹、目录浏览、设置和历史 |
| `lib/core/` | 设置、缓存、安全存储与备份 |
