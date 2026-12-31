#!/bin/sh
# Preserve Computer Use's turn-ended handler and its original arguments.
'/Users/nao/.codex/computer-use/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient' turn-ended "$@"
# Codex can invoke notify before task_complete is flushed to disk.
ids=$(printf '%s' "$1" | /usr/bin/jq -er '
  select(.type == "agent-turn-complete")
  | [."thread-id", ."turn-id"]
  | select(all(.[]; type == "string" and test("^[a-fA-F0-9-]+$")))
  | join(" ")') || exit 0
thread=${ids% *}
turn=${ids#* }
sessions=${CODEX_HOME:-"$HOME/.codex"}/sessions
log=$(find "$sessions" -name "rollout-*-$thread.jsonl" -print -quit)
[ -f "$log" ] || exit 0

LC_ALL=C grep -E '"type":"task_(started|complete)"' "$log" |
  /usr/bin/jq -Rse --arg turn "$turn" '
    [split("\n")[] | fromjson? | select(.type == "event_msg" and .payload.turn_id == $turn)]
    | last
    | if .payload.type == "task_complete" then .payload.duration_ms
      elif .payload.type == "task_started" then
        (.timestamp | capture("^(?<sec>[^.]+)(?<frac>[.][0-9]+)?Z$")) as $t
        | (now - (($t.sec + "Z") | fromdateiso8601) - (("0" + ($t.frac // "")) | tonumber)) * 1000
      else null end
    | type == "number" and . >= 30000' >/dev/null || exit 0

/usr/bin/osascript -e 'display notification "作業が完了しました。次の入力を待っています。" with title "Codex" sound name "Glass"'
