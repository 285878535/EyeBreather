# EyeBreather 👁️

<p align="center">
  <img src="EyeBreather/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="128" height="128" alt="EyeBreather Icon">
</p>

<p align="center">
  <strong>Gracefully guard your eyes · 优雅守护你的眼睛</strong><br>
  A beautiful macOS eye-care app based on the 20-20-20 rule<br>
  一款精美的 macOS 护眼提醒应用，基于 20-20-20 法则
</p>

<p align="center">
  <a href="https://github.com/285878535/EyeBreather/releases">
    <img src="https://img.shields.io/github/v/release/285878535/EyeBreather?style=flat-square" alt="Release">
  </a>
  <img src="https://img.shields.io/badge/platform-macOS%2013.4%2B-blue?style=flat-square" alt="Platform">
  <img src="https://img.shields.io/badge/Swift-5.9-orange?style=flat-square" alt="Swift">
  <img src="https://img.shields.io/badge/license-MIT-green?style=flat-square" alt="License">
</p>

<p align="center">
  <a href="#english">English</a> ·
  <a href="#中文">中文</a>
</p>

---

<a id="english"></a>

## English

> 🎨 Beautiful frosted-glass break screen · 🌅 Screen eye-protection (blue-light reduction) · 🧠 Smart auto-pause · 🔒 Fully offline

### What is the 20-20-20 rule?

Every **20 minutes**, take a **20-second** break and look at something **20 feet** (about 6 meters) away. It's a simple, effective method recommended by ophthalmologists to relieve eye strain from prolonged screen use.

### Features

#### 🌅 Screen eye-protection (blue-light reduction)

Warm the screen color temperature to cut blue light and relieve eye fatigue — the same principle as macOS Night Shift / f.lux, implemented via the display gamma curve so it covers fullscreen apps and every display without adding any overlay window.

- **Manual control** — toggle on/off and drag the intensity slider right from the menu bar
- **Auto schedule** — automatically turn on during a time window (e.g. 20:00–07:00) and off outside it
- **Sunset-style gradient** — intensity eases in after the start time and eases out before the end, like a real sunset (smooth 30-minute transitions at each edge)

> ⚠️ This shares the gamma mechanism with the system's Night Shift, so the two override each other — enable only one.

#### 🎯 Smart break reminders

- **20-20-20 rule** with customizable work and break durations
- **Pre-break warning** notifies you up to 60 seconds early so it doesn't break your flow

#### 🔄 Three reminder modes

| Mode | Behavior |
|:---:|:---|
| **Gentle** | A notification you can skip or postpone |
| **Forced** | A full-screen overlay you must complete |
| **Progressive** | Becomes forced automatically after too many skips |

#### 🧠 Smart auto-pause

- **Activity detection** — pauses the timer when the mouse/keyboard go idle
- **Meeting detection** — pauses when the camera is in use
- **Focus apps** — pauses while apps like Zoom or Tencent Meeting are running

#### 💎 Beautiful break screen

Frosted glass · Liquid glass (macOS 26 style) · Desktop wallpaper · Dark · Eye-care tips · Custom image.

#### ✨ More

- 📊 Break statistics and visualization
- 🌙 Do-not-disturb hours
- 🚀 Launch at login
- 🎨 Light / Dark / System appearance
- 🖥️ Multi-display support

### Requirements

- macOS 13.4 (Ventura) or later
- Apple Silicon or Intel

### Install

**Option 1 — Download (recommended)**

1. Go to the [Releases](https://github.com/285878535/EyeBreather/releases) page
2. Download the latest `.dmg`
3. Open the DMG and drag EyeBreather into Applications
4. On first launch, right-click the app → Open → click "Open"

**Option 2 — Build from source**

```bash
git clone https://github.com/285878535/EyeBreather.git
cd EyeBreather
open EyeBreather.xcodeproj   # build & run in Xcode
```

### Usage

1. After launching, an eye icon 👁️ appears in the menu bar
2. Click it to see the current timer, today's stats, and the **Screen eye-protection** quick toggle
3. Open **Settings** to adjust work/break durations, reminder mode, and the eye-protection schedule

### Privacy

EyeBreather runs **fully offline** and never collects or uploads any data. Activity and camera detection are used only to decide whether to pause the timer; all settings and stats are stored locally.

### Tech stack

Swift 5.9 + SwiftUI · pure native, no third-party dependencies · CoreGraphics gamma API for eye-protection.

---

<a id="中文"></a>

## 中文

> 🎨 精美毛玻璃休息界面 · 🌅 屏幕护眼（降蓝光） · 🧠 智能自动暂停 · 🔒 完全离线

### 什么是 20-20-20 法则？

每隔 **20 分钟**，休息 **20 秒**，看向 **20 英尺**（约 6 米）外的地方。这是眼科医生推荐的简单有效的护眼方法，能缓解长时间用眼的疲劳。

### 功能特性

#### 🌅 屏幕护眼（降蓝光）

调暖屏幕色温、降低蓝光、缓解眼疲劳——与系统「夜览」/ f.lux 原理相同，通过显示器 gamma 曲线实现，覆盖全屏应用和所有显示器，且不增加任何叠加窗口图层。

- **手动控制** —— 在菜单栏一键开关、直接拖动强度滑块
- **自动调度** —— 在设定时段内（如 20:00–07:00）自动开启，时段外自动关闭
- **日落式渐变** —— 强度在开始时间后由浅入深渐渐变暖，结束前再渐渐褪去，像真实日落（首尾各 30 分钟平滑过渡）

> ⚠️ 本功能与系统「夜览」共用 gamma 机制，二者会互相覆盖，建议只开启其一。

#### 🎯 智能休息提醒

- **20-20-20 法则**，工作/休息时长可自定义
- **休息预警**：最多提前 60 秒通知，不打断思路

#### 🔄 三种提醒模式

| 模式 | 特点 |
|:---:|:---|
| **温和** | 弹出通知，可跳过或延迟 |
| **强制** | 全屏遮罩，必须完成 |
| **渐进** | 多次跳过后自动变为强制 |

#### 🧠 智能自动暂停

- **活动检测**：鼠标/键盘空闲时自动暂停计时
- **会议检测**：摄像头使用时自动暂停
- **专注应用**：Zoom、腾讯会议等运行时自动暂停

#### 💎 精美休息界面

毛玻璃 · 液态玻璃（macOS 26 风格）· 桌面壁纸 · 深色 · 护眼提示 · 自定义图片。

#### ✨ 更多特性

- 📊 休息统计数据与可视化
- 🌙 勿扰时段设置
- 🚀 开机自启动
- 🎨 浅色 / 深色 / 跟随系统
- 🖥️ 多显示器支持

### 系统要求

- macOS 13.4 (Ventura) 或更高版本
- Apple Silicon 或 Intel 处理器

### 安装

**方式一：下载安装包（推荐）**

1. 前往 [Releases](https://github.com/285878535/EyeBreather/releases) 页面
2. 下载最新版本的 `.dmg` 文件
3. 打开 DMG，将 EyeBreather 拖入 Applications 文件夹
4. 首次打开时，右键点击应用 → 打开 → 点击「打开」

**方式二：从源码构建**

```bash
git clone https://github.com/285878535/EyeBreather.git
cd EyeBreather
open EyeBreather.xcodeproj   # 在 Xcode 中构建运行
```

### 使用说明

1. 启动后，菜单栏会显示眼睛图标 👁️
2. 点击图标可查看计时状态、今日统计，以及**屏幕护眼**快捷开关
3. 进入**设置**调整工作/休息时长、提醒模式，以及护眼的自动调度

### 隐私说明

EyeBreather **完全离线运行**，不会收集或上传任何数据。活动检测与摄像头检测仅用于判断是否暂停计时，所有设置和统计数据仅存储在本地。

### 技术栈

Swift 5.9 + SwiftUI · 纯原生实现，无第三方依赖 · 护眼基于 CoreGraphics gamma API。

---

## License · 许可证

[MIT License](LICENSE) © 2026 jiaxingxing

Based on the open-source project [EyeBreather by Arkycher](https://github.com/Arkycher/EyeBreather), with added screen eye-protection (blue-light reduction) and a leaner codebase.

本项目基于开源项目 [Arkycher/EyeBreather](https://github.com/Arkycher/EyeBreather)，新增了屏幕护眼（降蓝光）功能并精简了代码。

<p align="center">
  如果这个项目对你有帮助，欢迎 ⭐️ Star 支持！· If this helps you, a ⭐️ is appreciated!
</p>
