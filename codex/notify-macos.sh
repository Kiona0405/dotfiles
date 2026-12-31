#!/bin/sh
# Preserve Computer Use's turn-ended handler and its original arguments.
'/Users/nao/.codex/computer-use/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient' turn-ended "$@"
/usr/bin/osascript -e 'display notification "作業が完了しました。次の入力を待っています。" with title "Codex" sound name "Glass"'
