# 汎用的なユーティリティコマンド

# mkdir と cd を同時に実行するコマンド mkcd の定義
function mkcd () { mkdir -p "$@" && eval cd "\"\$$#\""; }

# 退勤時刻の計算
taikin() {
  if [[ -z "$1" ]]; then
    echo "使用方法: taikin HH:MM"
    return 1
  fi

  # 入力が HH:MM の形式か確認
  if [[ "$1" =~ ^([01]?[0-9]|2[0-3]):[0-5][0-9]$ ]]; then
    # macOS の BSD date は -d を持たないため、分単位の算術で 8時間30分を加算する
    # 10# を付けて "09" などを8進数として解釈されるのを防ぐ
    local h=${1%%:*} m=${1##*:}
    local total=$(( (10#$h * 60 + 10#$m + 8 * 60 + 30) % (24 * 60) ))
    printf "%02d:%02d\n" $(( total / 60 )) $(( total % 60 ))
  else
    echo "時刻は HH:MM の形式で入力してください"
    return 1
  fi
}
