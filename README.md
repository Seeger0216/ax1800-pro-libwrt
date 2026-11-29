# JDCloud AX1800 Pro (亚瑟 / RE-SS-01) 云编译工程

专为 **原版 512MB 内存 + 64GB eMMC（已刷 `uboot2.0` + 6M 内核 / 512M 大分区 GPT）** 定制的 `LiBwrt/LibWrt`（`25.12-nss` 稳定发行版）精简固件云编译仓库。

## 固件包含内容

* **底包与加速**：`LiBwrt/LibWrt` 最新稳定 Release（如 `v25.12.2`，Linux 6.12），满血 NSS + `ATH11K 512M` / `NSS Medium` 内存优化，已剔除多余 NSS 隧道模块。
* **本地透明代理 + 回家服务端**：`luci-app-passwall2`（仅编入单核心 `sing-box`，原生支持 `VLESS+Reality` 与 `Hysteria2` 客户端/服务端，不含 `xray` / `haproxy` / `ssr` 等冗余包）。
* **DNS 分流**：`luci-app-mosdns`（v5），支持国内外分流走不同 DoH 与去广告。
* **QoS 抗游戏延迟**：`luci-app-sqm` + `sqm-scripts-nss`（`nssfq_codel`）+ `kmod-sched-cake`（`CAKE`）。
* **ESP32-C3 USB 通信**：`kmod-usb-acm`（`/dev/ttyACM0`）+ `kmod-usb-serial-ch341` / `cp210x` + `socat` + `usbutils`。
* **回家配套与轻量工具**：`luci-app-ddns-go`、`luci-app-acme`（含 `acme-acmesh-dnsapi`）、`dufs`（轻量 WebDAV）、`luci-theme-argon`、`luci-app-ttyd`、`openssh-sftp-server`、`zram-swap`。
* **Docker 预留**：全部 Cgroups / Namespaces / `kmod-veth` / `kmod-br-netfilter` 等底层内核依赖均已内置；`dockerd` / `docker` / `containerd` / `runc` 编为 `=m` 并打包为 `docker-offline-pkgs.tar.gz` 附件，平时 0 内存占用，将来有需要可直接离线安装。
* **默认后台**：`http://192.168.10.1`（避开移动光猫 `192.168.1.1` 网段冲突），用户名 `root`，默认无密码，默认中文 + Argon 主题。

## 如何在 GitHub 上触发云编译

1. 在 GitHub 上新建一个仓库（**建议设为 Public 公开仓库**，GitHub Actions 免费额度不限时长；Private 私有仓库每月有 2000 分钟免费额度，一次编译约 45~70 分钟也够用）。
2. 将本目录文件推送到你的 GitHub 仓库（参见终端操作步骤）。
3. 在 GitHub 仓库页面点击顶部 **Settings → Actions → General → Workflow permissions**，确认勾选 **Read and write permissions**（用于自动创建 Release 发布成品）并点击 **Save**。
4. 点击顶部 **Actions** 标签 → 左侧选择 **Build LiBwrt 25.12-NSS for JDCloud AX1800 Pro (Arthur)** → 点击右侧 **Run workflow** → 保持默认参数再点绿色的 **Run workflow** 即可开始编译。
5. 等待约 **45~75 分钟**编译完成后，在仓库右侧 **Releases**（或该次 Action 底部的 **Artifacts**）下载：
   * `*-jdcloud_re-ss-01-squashfs-factory.bin`（**首次通过 U-Boot Web 刷机用这个**）
   * `*-jdcloud_re-ss-01-squashfs-sysupgrade.bin`（以后同系固件在 LuCI 后台升级用这个）
   * `docker-offline-pkgs.tar.gz`（可选，将来想装 Docker 时使用）

> **若编译时偶发提示内核超过 `6144k`（6MB）**：在 **Run workflow** 界面勾选 **`use_lzma_kernel`** 重新运行即可（已验证亚瑟上的 `uboot2.0` 原生支持 LZMA 内核解压，可把内核压到 ~3.8 MB）。

## 刷机提醒（无需动 U-Boot 和 GPT）

1. 路由器断电，按住 Reset 键插电约 8~10 秒松开，电脑网线接 LAN 口手动设 IP `192.168.1.6`（子网掩码 `255.255.255.0`）。
2. 浏览器访问 `http://192.168.1.1` 进入 `uboot2.0` 恢复页面，**只点 `Firmware update`**，选择 `*-jdcloud_re-ss-01-squashfs-factory.bin` 上传刷写（**切勿触碰 U-Boot / IMG / ART / CDT 更新页面**）。
3. 刷写完成后等待约 2 分钟自动重启，将电脑网卡改回自动获取 IP，浏览器访问 **`http://192.168.10.1`** 进入新系统。
