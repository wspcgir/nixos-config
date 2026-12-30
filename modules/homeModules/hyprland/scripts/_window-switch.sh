# No shebang needed when wrapped with writeShellApplication

declare -A addr_map
labels=""

while IFS=$'\t' read -r addr label; do
  addr_map["$label"]="$addr"
  labels+="$label"$'\n'
done < <(
  hyprctl clients -j | jq -r '
    .[] | select(.mapped == true)
    | "\(.address)\t\(.class) — \(.title) [ws:\(.workspace.id)]"
  '
)

# `|| true` prevents `set -e` from exiting with an error if you hit Escape
choice=$(printf '%s' "$labels" | wofi --dmenu --prompt "Windows" || true)
[ -n "$choice" ] && hyprctl dispatch "hl.dsp.focus({ window = \"address:${addr_map[$choice]}\" })"
