# 子模块本地补丁（c2q / 港版适配）

子模块是第三方仓库、处于 detached HEAD，本地适配无法进它们自己的提交历史，
也无法随主仓库推送（否则主仓库会记录下远端不存在的子模块提交，别人 clone 时直接失败）。
因此这些改动统一导出成本目录的补丁，按需套用。

**当前状态**：Mac 端子模块已全部还原为上游记录状态（工作区 100% 干净，IDEA 不再显示改动）；
VM 端（构建机）保持已应用状态，构建行为不变。

| 补丁 | 目标子模块 | 内容 | 作用 |
|---|---|---|---|
| `01-apktool-build-options.patch` | `external/apktool` | 新增 `-srp/--shorten-res-paths`、`-ese/--enable-sparse-encoding`、`-crn/--collapse-res-names` 三个 build 选项（Main.java / Config.java / AaptInvoker.java，+107 行） | 资源表瘦身相关的实验性能力；当前 `unica/` 脚本未调用，留作备用，不影响现有构建 |
| `02-signapk-aliyun-maven.patch` | `external/signapk` | `settings.gradle.kts`(+9) 与 `signapk/build.gradle.kts`(+3) 增加阿里云 Maven 镜像 | 大陆网络下拉 Gradle 插件/依赖不超时，签名工具才编得出来 |
| `03-erofs-libselinux-macos.patch` | `external/erofs-utils/src/selinux` | `libselinux/src/init.c` 增加 `#ifndef __APPLE__` 守卫与 `sys/mount.h` | 让 erofs 相关工具能在 macOS 上编译（Linux 侧这些宏不生效） |
| `04-android-tools-vendor-pointers.txt` | `external/android-tools/vendor/*` | 9 个嵌套子模块当时的指针差异快照（纯 SHA 记录，非内容改动） | 仅留档，便于追溯那次检出状态 |

## 应用 / 还原

```sh
ROOT=$(git rev-parse --show-toplevel)

# 应用
git -C external/apktool                  apply "$ROOT/local-patches/01-apktool-build-options.patch"
git -C external/signapk                  apply "$ROOT/local-patches/02-signapk-aliyun-maven.patch"
git -C external/erofs-utils/src/selinux  apply "$ROOT/local-patches/03-erofs-libselinux-macos.patch"

# 还原
git -C external/apktool                  checkout -- .
git -C external/signapk                  checkout -- settings.gradle.kts signapk/build.gradle.kts
git -C external/erofs-utils/src/selinux  checkout -- libselinux/src/init.c
```

三个补丁都用 `git apply --check` 在当前（已还原）的子模块上验证过，可干净套用。

## 已在 Mac 端清理的噪声

- `external/samloader/build/`：Python 打包产物（`bdist.linux-aarch64`），随源码迁移带过来的 → 已删
- `external/erofs-utils/src/libfuse/include/{fuse,libfuse}_config.h`：configure/meson 生成的头文件 → 已删
- `external/signapk/gradlew.bat`：上游以 CRLF 提交，而 `.gitattributes` 的 `*.bat text eol=crlf` 会在入库时归一化成 LF，形成"内容相同却永远显示已修改"的幻影差异 → 已用 `git update-index --assume-unchanged` 屏蔽（恢复跟踪：`git -C external/signapk update-index --no-assume-unchanged gradlew.bat`）
- `external/android-tools/vendor/*` 的 9 个嵌套子模块：已用 `git -C external/android-tools submodule update --no-fetch` 回到 android-tools 记录的提交

作者：XqFeng
