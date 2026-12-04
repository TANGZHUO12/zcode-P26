# 构建环境：在 shell 里 `source tools/env.sh`（bash、zsh 都可以）。
# 写死项目根目录，避免依赖「脚本自己在哪」这种各 shell 不一样的取法。
export ZCODE_Q25_ROOT="/Users/tangzhuo/Desktop/zcode-Q25"
# JDK 21：与 DSH-Android 共用
export JAVA_HOME="$HOME/.dshlauncher/tools/jdk-21.0.13.1+2/Contents/Home"
# ZCode 要求 Node >= 24.14
export NODE_HOME="$ZCODE_Q25_ROOT/tools/node-v24.14.0-darwin-arm64"
export PATH="$NODE_HOME/bin:$ZCODE_Q25_ROOT/tools/bin:$JAVA_HOME/bin:$PATH"
# npm 走国内镜像
export COREPACK_NPM_REGISTRY=https://registry.npmmirror.com
export COREPACK_ENABLE_DOWNLOAD_PROMPT=0
export npm_config_registry=https://registry.npmmirror.com
# 装 ZCode 依赖时不需要的东西
export HUSKY=0
export ELECTRON_SKIP_BINARY_DOWNLOAD=1
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
export PUPPETEER_SKIP_DOWNLOAD=1
export CYPRESS_INSTALL_BINARY=0
