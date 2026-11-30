# Glacier Android 真机使用指南

本指南记录 2026 年 11 月 30 日在 Android 16 手机上对 Emby 测试账号和测试媒体库的实际浏览。文中的 Emby 截图均来自切换后的 Emby 测试库，不使用 NAS 账号或旧 NAS 视频素材。播放器截图中的海岸动画时长为 `7:20`、文件大小为 `66.7 MB`。

## 1. 打开 Emby 专属界面

1. 在收藏夹首页点右上角「更多」，进入「设置」，向下滚动到「收藏夹」设置区。
2. 打开「启用 Emby 专用收藏夹 UI」。该开关只影响 Emby 来源的收藏夹；本次实测结束时已恢复为开启状态。
3. 返回首页并进入 Emby 专属界面。确认顶部当前账号标题为 `Emby`，首页会显示继续观看和媒体库内容。

| Emby 专属首页顶部 | 首页向下滚动 |
| --- | --- |
| ![Emby 专属首页顶部与继续观看](assets/feature/readme/emby-home-top.png) | ![Emby 首页下滑后的继续观看、资源库与媒体库入口](assets/feature/readme/emby-home-scroll.png) |

## 2. 浏览 Emby 媒体库

打开 `test` 收藏夹，依次进入「特定资源库」和「Emby素材库」。分类视图列出媒体目录；打开素材库后可见 `Photos` 和 `Videos`。顶部的分段选项可在分类、图片与视频视图之间切换。

| 媒体库分类 | Photos 与 Videos |
| --- | --- |
| ![Emby 媒体库分类视图](assets/feature/readme/emby-library-categories.jpg) | ![Emby 素材库中的 Photos 和 Videos](assets/feature/readme/emby-library-folders.jpg) |

`Videos` 目录共 15 项。下方两张真机截图分别对应列表顶部和向下滚动后的位置，合起来展示当前完整列表。

| Videos 列表首屏 | Videos 列表下滑后 |
| --- | --- |
| ![Emby Videos 列表首屏，共 15 项](assets/feature/readme/emby-videos-top.png) | ![Emby Videos 列表继续下滑后的剩余项目](assets/feature/readme/emby-videos-scroll.png) |

## 3. 查看详情与切换布局

在 `Videos` 中打开海岸动画查看媒体详情。详情页显示分辨率 `1920×1080`、时长 `7:20`、大小 `66.7 MB` 和码率 `1.3 Mbps`，与当前 Emby 测试库数据一致。

![Emby 测试库海岸动画详情与媒体信息](assets/feature/readme/sea-video-details.png)

同一 Emby 图片目录可用三种普通浏览布局查看。进入 `Photos` 下的 `anime girl blue eyes`，打开视图菜单，在列表、画廊和网格之间切换；这些截图均来自该 Emby 测试库目录。

| 列表 | 画廊 | 网格 |
| --- | --- | --- |
| ![Emby 图片目录列表布局](assets/feature/readme/emby-layout-list.png) | ![Emby 图片目录画廊布局](assets/feature/readme/emby-layout-gallery.png) | ![Emby 图片目录网格布局](assets/feature/readme/emby-layout-grid.png) |

## 4. 播放海岸动画

1. 在 Emby 素材库打开 `Videos`，选择海岸动画。目录条目显示大小 `66.7 MB`，播放器总时长为 `7:20`。
2. 竖屏播放器可显示当前画面、进度、倍速和播放控制。旋转手机进入横屏，可查看横向布局；下方动图为真机播放录制。
3. 点右上角列表图标打开当前播放列表；点字幕图标查看字幕面板。字幕轨是否可用以当前服务器内容为准。

![Emby 视频目录中的海岸动画，大小 66.7 MB](assets/feature/readme/sea-folder.jpg)

![海岸动画竖屏播放](assets/feature/readme/sea-player-portrait.jpg)

播放列表截图完整展示当前队列中的视频条目：

![海岸动画当前播放列表完整截图](assets/feature/readme/sea-playlist-full.png)

![Emby 测试库海岸动画横屏播放实录](assets/feature/readme/sea-player-landscape.gif)

[查看横屏播放高清截图](assets/feature/readme/sea-player-landscape.jpg)

字幕面板完整显示当前可选状态。该视频没有可用字幕轨，因此界面显示「未找到可用字幕」。

![海岸动画字幕面板完整截图](assets/feature/readme/sea-subtitles-full.png)

## 5. 查看历史并恢复进度

从「更多 → 历史记录」选择海岸动画。实测续播提示为 `06:06`，也可选择从头播放；播放器总时长为 `7:20`。

![从 06:06 继续播放或从头播放](assets/feature/readme/sea-resume.jpg)

本次指南覆盖 Emby 专属首页、媒体库分类、图片和视频、三种目录布局、媒体信息、横竖屏播放器、播放列表、字幕面板、历史与续播。真机功能验收由使用者自行完成。
