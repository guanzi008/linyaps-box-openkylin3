# openKylin 3.0 的 linglong-box 包

源码基于 [OpenAtom-Linyaps/linyaps-box 主线](https://github.com/OpenAtom-Linyaps/linyaps-box)，
固定基线为 `fe25408518a7619f29bda59acdd6095563cd7e30`（2.4.0 开发版）。
本仓库保留主线历史，作为独立适配副本发布。

Debian 规则来自 [deepin-community/linyaps-box](https://github.com/deepin-community/linyaps-box)，
固定提交为 `22464c5c54a4093e478d12828ef42ecbdeabeb3a`。
导入和 openKylin 调整保留为独立提交。

## 范围

- 使用 `dpkg-buildpackage`、debhelper 和官方的 `linglong-box` 包名。
- 保持上游 OCI 实现；不应用仅用于 UOS 内核的 elfverify credential 补丁。
- 声明对旧 `linyaps-box` 的 `Conflicts`、`Replaces` 和带版本的 `Provides`。
- 由 `dh_shlibdeps` 计算库依赖；开启上游离线依赖模式，优先使用兼容系统库。
- 包版本使用 `2.4.0~git...-0ok3.1`，明确区别于上游稳定版。

配套的 [linyaps-openkylin3](https://github.com/guanzi008/linyaps-openkylin3)
保持默认运行时 `ll-box`，依赖本仓库生成的规范包。

## 构建与安装

在 openKylin 3.0 x86_64 中：

```sh
sudo apt-get update
sudo apt-get build-dep -y .
dpkg-buildpackage -b -us -uc -j8
```

也可从已提交的源码在 Docker 中构建：

```sh
BUILD_JOBS=8 ./tools/build-openkylin-debs.sh
```

生成的包位于 `artifacts/openkylin/`。
将配套三个包放在同一目录后安装：

```sh
sudo apt install ./linglong-box_*.deb \
  ./linglong-bin_*.deb ./linglong-builder_*.deb
```

APT 负责替换旧包，不使用 `--force-overwrite`，不删除玲珑应用仓库或用户数据。
镜像标签及 APT 仓库会更新，构建信息和具体验证范围随预发布产物提供。
