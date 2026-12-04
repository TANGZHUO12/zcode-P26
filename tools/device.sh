#!/bin/bash
# 对设备执行 adb，所有调试脚本都经过它：tools/device.sh <adb 参数…>
# 用哪一台由环境变量 ZCODE_DEVICE 定：
#   p26       P26 真机（1440×1440，序列号 202611000452）
#   q25       Q25 真机（720×720，序列号 202512002912）
#   emu-q25   模拟器 zcode-q25（720×720、232dpi，端口 5558）
#   emu-p26   模拟器 p26（1440×1440、416dpi，端口 5556）
# 不指定（auto）时：两台真机里只连着哪台就用哪台；都连着或都没连，用 P26。
# 例：ZCODE_DEVICE=q25 tools/dev-cycle.sh --no-engine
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
exec "$ADB" -s "$serial" "$@"
