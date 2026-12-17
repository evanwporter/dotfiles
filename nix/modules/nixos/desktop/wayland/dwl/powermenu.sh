action=$(printf '%s\n' \
    '󰌾 lock' \
    '󰍃 leave dwl' \
    '󰒲 hibernate' \
    '󰜉 reboot' \
    '󰐥 shutdown' \
    '󰒲 sleep' | dmenu-wl -i -p 'Action: ' -h 36 \
        -fn 'JetBrainsMonoNL NFP Bold 20' \
        -nb '#282828' -nf '#ebdbb2' -sb '#e78a3e' -sf '#fbf1c7') || exit 0

case "$action" in
'󰌾 lock') swaylock ;;
'󰍃 leave dwl') loginctl terminate-session "$XDG_SESSION_ID" ;;
'󰒲 hibernate') swaylock -f && systemctl hibernate -i ;;
'󰜉 reboot') systemctl reboot -i ;;
'󰐥 shutdown') systemctl poweroff -i ;;
'󰒲 sleep') swaylock -f && systemctl suspend -i ;;
esac
