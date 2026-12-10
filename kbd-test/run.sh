#!/bin/bash
# run.sh <label> <command...>: starts the program, types on it, prints what it saw.
# Keys are evdev keycodes, so positions: 24 = QWERTY Q, 38 = QWERTY A, 37 = Ctrl. Menu (135) switches layout.
label=$1; shift
held() { xdotool keydown 24; sleep 0.2; /tmp/group 0 >/dev/null; sleep 0.2; xdotool keyup 24; }
for layouts in fr,us us,fr; do
  setxkbmap -rules evdev -model pc105 -layout $layouts -option '' -option grp:menu_toggle
  log=$(mktemp); stdbuf -oL "$@" >"$log" 2>&1 & pid=$!
  win=$(timeout 60 xdotool search --sync --onlyvisible --name '^kbdtest$' | head -1)
  sleep 2; xdotool windowactivate --sync "$win"; xdotool mousemove --window "$win" 150 150 click 1; sleep 1
  /tmp/group 0 >/dev/null; xdotool key 135; sleep 0.3; echo "$label [$layouts] group after Menu: $(/tmp/group)"; /tmp/group 0 >/dev/null
  first=${layouts%,*}; second=${layouts#*,}
  step() { # step <name> <xdotool args...>: the key events this step caused, minus Ctrl and Menu
    local name=$1 before; shift; before=$(wc -l <"$log")
    "$@"; sleep 0.7
    echo "$label [$layouts] (group $(/tmp/group)) $name => $(tail -n +$((before+1)) "$log" | grep -E '^(DOWN|UP)' | grep -vE 'vk=(17|525|0)( |$)' | sed -E 's/ physical=[^ ]*//' | paste -sd';')"
  }
  step "$first active, Ctrl+key at Q" xdotool keydown 37 key 24 keyup 37
  step "$first active, Ctrl+key at A" xdotool keydown 37 key 38 keyup 37
  /tmp/group 1 >/dev/null; sleep 0.5
  step "$second active, Ctrl+key at Q" xdotool keydown 37 key 24 keyup 37
  step "$second active, Ctrl+key at A" xdotool keydown 37 key 38 keyup 37
  step "$second active, Ctrl+Shift+key at Q" xdotool keydown 37 keydown 50 key 24 keyup 50 keyup 37
  step "key at Q held while switching $second to $first" held
  echo "--- raw"; cat "$log" | head -60
  kill $pid; wait $pid 2>/dev/null; sleep 1
done
