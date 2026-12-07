#!/bin/bash
# 对设备执行 adb，所有调试脚本都经过它：tools/device.sh <adb 参数…>
# 用哪一台由环境变量 ZCODE_DEVICE 定：
#   p26       P26 真机（1440×1440，序列号 202611000452）
#   q25       Q25 真机（720×720，序列号 202512002912）
#   emu-q25   模拟器 zcode-q25（720×720、232dpi，端口 5558）
#   emu-p26   模拟器 p26（1440×1440、416dpi，端口 5556）
# 不指定（auto）时：两台真机里只连着哪台就用哪台；都连着或都没连，用 P26。
# 例：ZCODE_DEVICE=q25 tools/dev-cycle.sh --no-engine
#
# 🔴 auto 是个坑：只要变量没传到，它就会挑一台真机。2026-12-05 出过事——四个包装脚本（p26.sh、q25.sh、emu-p26.sh、
# emu-q25.sh）设了变量却没 export，这里收不到，退回 auto 挑了唯一连着的真机，结果一整轮「模拟器实验」全做到了 Q25 真机上
# （装了可调试的实验包、往 App 私有目录里推了测试文件）。所以：包装脚本必须 export；指定模拟器时下面会先确认对方真是模拟器。
# 改了这一片之后跑 node tools/test-device-wrappers.cjs。
ADB="${ANDROID_HOME:-/Users/tangzhuo/Library/Android/sdk}/platform-tools/adb"
if [ ! -x "$ADB" ]; then ADB=/Users/tangzhuo/Library/Android/sdk/platform-tools/adb; fi
P26=202611000452
Q25=202512002912
case "${ZCODE_DEVICE:-auto}" in
  p26) serial=$P26 ;;
  q25) serial=$Q25 ;;
  emu-q25) serial=emulator-5558 ;;
  emu-p26) serial=emulator-5556 ;;
  auto)
    present=$("$ADB" devices 2>/dev/null | awk '$2 == "device" {print $1}')
    has_p26=no; has_q25=no
    echo "$present" | grep -qx "$P26" && has_p26=yes
    echo "$present" | grep -qx "$Q25" && has_q25=yes
    if [ "$has_p26" = yes ] && [ "$has_q25" = no ]; then serial=$P26
    elif [ "$has_q25" = yes ] && [ "$has_p26" = no ]; then serial=$Q25
    else serial=$P26; fi ;;
  *) echo "不认识的 ZCODE_DEVICE：$ZCODE_DEVICE（可以是 p26 / q25 / emu-q25 / emu-p26）" >&2; exit 2 ;;
esac
# 指定的是模拟器时，先确认那头真的是模拟器（内核带 qemu 标记），不是或者没连上就拒绝执行，免得命令落到真机上。
case "$serial" in
  emulator-*)
    # 这一句必须 </dev/null：adb shell 会把标准输入整个读走，不挡住的话，后面真正的命令（比如「… tee 文件 < 某个配置」）拿到的是空的输入。
    if [ "$("$ADB" -s "$serial" shell getprop ro.kernel.qemu 2>/dev/null </dev/null | tr -d '\r')" != "1" ]; then
      echo "device.sh：$serial 不是模拟器，或者没连上。拒绝执行，免得命令落到真机上。" >&2
      exit 2
    fi ;;
esac
exec "$ADB" -s "$serial" "$@"
