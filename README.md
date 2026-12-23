# 百蛊问道 · 山寨试锋

Godot 4.4.1 的小型 3D 卡牌对战样板。雪后山寨，七处落点，双方暗排、同息出招。画面由程序化几何体、实时灯光与粒子绘制，固定斜俯视镜头。

![演武场实机](MountainDuel/screenshots/arena.png)

## 运行

使用 Godot 4.4.1 标准版导入 [MountainDuel/project.godot](MountainDuel/project.godot)，按 F5。Windows 也可以把 Godot_v4.4.1-stable_win64.exe 放入仓库根目录的 runtime 文件夹，双击「山寨试锋.cmd」。仓库不含编辑器。推荐使用安装有微软雅黑和楷体的 Windows 系统。

## 第一场对战

- 墨方白豕蛊战前增力。靠近后出拳可打 10 点伤害。玉方用玉皮蛊保护自己，承伤还要消耗真元。双方都能用月光蛊。
- 点击青圈安排移动，选择蛊虫或功能牌，按「锁定本息」。右键撤回。月刃自动瞄准，出拳以最终距离为准。每息抓三张牌，中心回元更快。
- 默认单人对战，可换边。点「联机」创建房间，另一台电脑填房主的局域网地址加入。同机可双开，地址保留 127.0.0.1。使用 UDP 28640，仅供可信局域网，两端需要同一版本。无公网匹配和断线重连。
- 再战继承耐久，换边或关闭游戏会重置。原型只保留月光蛊、玉皮蛊和白豕蛊，未接入春秋蝉、杀招或跨存档经营。

![月刃与玉皮](MountainDuel/screenshots/action.png)

## 验证

在项目根目录执行以下命令。联机测试用两个终端先后运行最后两条，间隔约一秒。两端打完五息进入再战，应显示 NET_OK，月光蛊剩 115 耐久。

```sh
godot --headless --path MountainDuel -- --smoke
godot --headless --path MountainDuel -- --host
godot --headless --path MountainDuel -- --guest
```

## 早期原型

「一息棋境.html」是浏览器单机原型。旧版双人网页见 [duel](duel/README.md)。两者与 Godot 版本独立运行。
