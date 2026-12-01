pkill -f startxfce4; pkill -f "Xwayland :5"; sleep 2
WAYLAND_DISPLAY=wayland-1 Xwayland :5 -geometry 1480x924 -noreset &
sleep 2
unset WAYLAND_DISPLAY
export GDK_BACKEND=x11 XDG_SESSION_TYPE=x11 DISPLAY=:5
dbus-launch startxfce4 > ~/xfce.log 2>&1
