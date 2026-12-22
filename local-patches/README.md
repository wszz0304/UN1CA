# 子模块本地补丁（c2q / 港版适配）

这些改动不落进子模块自身的提交历史（子模块是第三方仓库、处于 detached HEAD，无法推送），
因此以补丁形式归档在主仓库，保证 Mac 与 VM 两边可复现。

当前 **Mac 工作区与 VM 工作区都已应用** 下列改动，本目录只是备份与还原手段。

| 补丁 | 目标子模块 | 内容 | 作用 |
|---|---|---|---|
| `01-apktool-build-options.patch` | `external/apktool` | 新增 `-srp/--shorten-res-paths`、`-ese/--enable-sparse-encoding`、`-crn/--collapse-res-names` 三个 build 选项（Main.java / Config.java / AaptInvoker.java，+107 行） | 资源表瘦身相关的实验性能力。当前 `unica/` 脚本未调用，保留备用，不影响现有构建 |
| `02-signapk-aliyun-maven.patch` | `external/signapk` | `settings.gradle.kts` + `signapk/build.gradle.kts` 增加阿里云 Maven 镜像 | 大陆网络下拉 Gradle 插件/依赖不超时，签名工具才能编译出来 |
| `03-erofs-libselinux-macos.patch` | `external/erofs-utils/src/selinux` | `libselinux/src/init.c` 增加 `#ifndef __APPLE__` 守卫与 `sys/mount.h` | 让 erofs 相关工具能在 macOS 上编译（Linux 构建不受影响） |

## 应用 / 还原

```sh
# 应用（在仓库根目录）
git -C external/apktool          apply ../../../local-patches/01-apktool-build-options.patch
git -C external/signapk          apply ../../../local-patches/02-signapk-aliyun-maven.patch
git -C external/erofs-utils/src/selinux apply ../../../../../local-patches/03-erofs-libselinux-macos.patch

# 还原
git -C external/apktool          checkout -- .
git -C external/signapk          checkout -- settings.gradle.kts signapk/build.gradle.kts
git -C external/erofs-utils/src/selinux checkout -- libselinux/src/init.c
```

## 不属于补丁、可随时丢弃的本地噪声

- `external/samloader/build/`：Python 打包产物（`bdist.linux-aarch64`），随源码迁移带过来的，已删
- `external/erofs-utils/src/libfuse/include/{fuse,libfuse}_config.h`：configure/meson 生成的头文件，已删
- `external/signapk/gradlew.bat`：上游把这个 `.bat` 以 CRLF 提交，而 `.gitattributes` 里 `*.bat text eol=crlf` 会在入库时归一化成 LF，于是产生"永远脏"的幻影差异（内容完全一样）。已用 `git update-index --assume-unchanged` 在本机屏蔽，需要恢复跟踪时执行 `git -C external/signapk update-index --no-assume-unchanged gradlew.bat`
- `external/android-tools/vendor/*` 若干嵌套子模块指针与 `external/erofs-utils/src/{libfuse,selinux}` 的 dirty 标记：属于子模块依赖的检出状态，VM 侧完全一致，不做处理

作者：XqFeng
