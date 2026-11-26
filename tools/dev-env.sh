# SPDX-License-Identifier: GPL-3.0-or-later
# Ambiente de desenvolvimento do SoundMix para Git Bash.
# Uso: source tools/dev-env.sh
# Variáveis lidas por programas Windows (Gradle, Flutter) ficam em formato Windows.
DEV_UNIX="$HOME/develop"
export ANDROID_HOME="$(cygpath -w "$DEV_UNIX/android-sdk")"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export JAVA_HOME="$(cygpath -w "$LOCALAPPDATA")\\Programs\\Android Studio\\jbr"
export PUB_CACHE="$(cygpath -w "$DEV_UNIX/pub-cache")"
# Dentro do app Claude, o Java precisa criar sockets AF_UNIX numa pasta real (ver dev-env.ps1).
mkdir -p "$DEV_UNIX/tmp"
export JAVA_TOOL_OPTIONS="-Djdk.net.unixdomain.tmpdir=$(cygpath -w "$DEV_UNIX/tmp")"
export PATH="$DEV_UNIX/flutter/bin:$DEV_UNIX/android-sdk/platform-tools:$DEV_UNIX/android-sdk/emulator:$DEV_UNIX/android-sdk/cmdline-tools/latest/bin:$DEV_UNIX/tools/yt-dlp:$DEV_UNIX/tools/gh/bin:$PATH"
