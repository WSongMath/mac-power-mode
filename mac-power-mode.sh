#!/bin/bash
# mac-power-mode.sh
# MacBook 电源模式切换：合盖休眠 / 合盖不休眠 / 电池锁屏保持联网 / 恢复默认
# 修改设置需要管理员权限，未以 root 运行时会自动通过 sudo 提权。

set -euo pipefail

# 本机修改前的初始设置（2026-12-20 记录），“恢复默认”还原为这些值
ORIG_BATTERY_SLEEP=1
ORIG_BATTERY_DISPLAYSLEEP=30
ORIG_AC_SLEEP=0
ORIG_AC_DISPLAYSLEEP=0

# 解析脚本的绝对路径，方便 sudo 提权后重新执行自己
SCRIPT_PATH="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"

usage() {
  cat <<'EOF'
用法: mac-power-mode.sh <模式>

模式:
  status        显示当前电源/睡眠状态
  current-mode  只打印当前模式名称
  lid-sleep     合盖休眠（恢复合盖自动睡眠，其他空闲策略保持不变）
  lid-awake     合盖不休眠（强制保持运行；屏幕仍会熄灭）
  battery-keep  电池锁屏保持联网（关闭电池空闲睡眠；合盖仍会休眠）
  default       恢复默认（电池 sleep=1/displaysleep=30；插电 sleep=0/displaysleep=0）
  menu          终端文字菜单（交互）
  help          显示本帮助

说明:
  * 合盖不休眠 (pmset -a disablesleep 1) 重启后仍然有效，
    务必用 lid-sleep 或 default 关闭。
  * 合盖不休眠时不要放进背包，MacBook Air 无风扇，会积热并持续耗电。
EOF
}

if [ "${1:-}" = "" ] || [ "${1:-}" = "help" ] || [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

# 只有 status / current-mode 不需要提权
case "$1" in
  status|current-mode)
    ;;
  menu|lid-sleep|lid-awake|battery-keep|default)
    if [ "$(id -u)" -ne 0 ]; then
      exec sudo -- "$SCRIPT_PATH" "$@"
    fi
    ;;
  *)
    usage
    exit 2
    ;;
esac

get_bat() {
  pmset -g custom | awk -v key="$1" '
    /^Battery Power:/ {inb=1; next}
    /^AC Power:/ {inb=0; next}
    inb && $1==key {print $2; exit}'
}

get_ac() {
  pmset -g custom | awk -v key="$1" '
    /^AC Power:/ {ina=1; next}
    ina && $1==key {print $2; exit}'
}

is_sleep_disabled() {
  local v
  v="$(pmset -g | awk '$1=="SleepDisabled" {print $2; exit}')"
  [ "${v:-0}" = "1" ]
}

current_mode() {
  local bs bd as ad
  bs="$(get_bat sleep)"
  bd="$(get_bat displaysleep)"
  as="$(get_ac sleep)"
  ad="$(get_ac displaysleep)"

  if is_sleep_disabled; then
    echo "合盖不休眠（强制保持运行）"
  elif [ "$bs" = "0" ]; then
    echo "电池锁屏保持联网（合盖仍睡眠）"
  elif [ "$bs" = "$ORIG_BATTERY_SLEEP" ] && [ "$bd" = "$ORIG_BATTERY_DISPLAYSLEEP" ] \
       && [ "$as" = "$ORIG_AC_SLEEP" ] && [ "$ad" = "$ORIG_AC_DISPLAYSLEEP" ]; then
    echo "默认（修改前的初始设置）"
  else
    echo "自定义"
  fi
}

status() {
  local src batt bs bd as ad lid
  src="$(pmset -g batt | head -1 | sed "s/^Now drawing from //; s/^ *//")"
  batt="$(pmset -g batt | tail -1 | sed "s/^ *//")"
  bs="$(get_bat sleep)"
  bd="$(get_bat displaysleep)"
  as="$(get_ac sleep)"
  ad="$(get_ac displaysleep)"
  if is_sleep_disabled; then
    lid="不休眠 (SleepDisabled=1)"
  else
    lid="会休眠 (SleepDisabled=0)"
  fi

  echo "电源：$src"
  echo "电池：$batt"
  echo "电池模式：sleep=${bs} 分钟, displaysleep=${bd} 分钟"
  echo "插电模式：sleep=${as} 分钟, displaysleep=${ad} 分钟"
  echo "合盖行为：$lid"
  echo "当前模式：$(current_mode)"
}

apply_lid_sleep() {
  pmset -a disablesleep 0
}

apply_lid_awake() {
  pmset -a disablesleep 1
}

apply_battery_keep() {
  pmset -a disablesleep 0
  pmset -b sleep 0
  pmset -b displaysleep 5
}

apply_default() {
  pmset -a disablesleep 0
  pmset -b sleep "$ORIG_BATTERY_SLEEP"
  pmset -b displaysleep "$ORIG_BATTERY_DISPLAYSLEEP"
  pmset -c sleep "$ORIG_AC_SLEEP"
  pmset -c displaysleep "$ORIG_AC_DISPLAYSLEEP"
}

run_mode() {
  case "$1" in
    lid-sleep)    apply_lid_sleep ;;
    lid-awake)    apply_lid_awake ;;
    battery-keep) apply_battery_keep ;;
    default)      apply_default ;;
    *) echo "未知模式: $1" >&2; exit 2 ;;
  esac
  status
}

case "$1" in
  status)
    status
    ;;
  current-mode)
    current_mode
    ;;
  lid-sleep|lid-awake|battery-keep|default)
    run_mode "$1"
    ;;
  menu)
    while true; do
      clear || true
      status
      echo
      echo "选择模式："
      echo "  1) 合盖休眠（恢复合盖自动睡眠，其他空闲策略不变）"
      echo "  2) 合盖不休眠（强制保持运行）"
      echo "  3) 电池锁屏保持联网（合盖仍睡眠）"
      echo "  4) 恢复默认"
      echo "  q) 退出"
      read -r -p "请输入 1-4 或 q: " choice
      case "$choice" in
        1)
          run_mode lid-sleep
          read -r -p "按回车继续..." _
          ;;
        2)
          read -r -p "警告：合盖不休眠会让 Mac 在包里也持续运行并发热。继续？[y/N] " ans
          case "$ans" in
            y|Y)
              run_mode lid-awake
              read -r -p "按回车继续..." _
              ;;
          esac
          ;;
        3)
          run_mode battery-keep
          read -r -p "按回车继续..." _
          ;;
        4)
          run_mode default
          read -r -p "按回车继续..." _
          ;;
        q|Q)
          break
          ;;
        *)
          ;;
      esac
    done
    ;;
esac
