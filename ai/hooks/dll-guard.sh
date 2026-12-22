#!/bin/bash
# PreToolUse guard shared by Claude Code and Copilot CLI/VS Code.
# Denies attempts to decompile / hex-dump / reflect over dependency binaries and tells the
# agent to stop and ask the user instead. Reads the tool-call JSON on stdin and greps the raw
# payload, so it needs no jq/python and works on a bare devpod.
payload="$(cat)"

decompilers='ilspy|ilspycmd|monodis|ildasm|dnspy|de4dot|dotpeek|justdecompile|ikdasm|System\.Reflection\.Metadata|MetadataLoadContext|Mono\.Cecil'
binary_peek='(strings|xxd|hexdump|od|objdump|readelf|nm|cat|less|grep|file)[^"|;&]*\.(dll|exe|nupkg)'
read_dll='(file_path|path|filePath)[^,}]*\.(dll|exe)\\*"'

if printf '%s' "$payload" | grep -qiE "$decompilers|$binary_peek|$read_dll"; then
  reason="Blocked: do not reverse engineer dependency binaries (.dll/.exe/.nupkg). STOP and ask the user instead, using the grill-me format: state what you need to know in one line, then 2-4 lettered options (a point me at the source/docs, b paste the API signature, c show the failing call, d other) with a recommended answer."
  # one object satisfying both schemas; each tool ignores keys it does not know
  printf '{"permissionDecision":"deny","permissionDecisionReason":"%s","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"%s"}}\n' "$reason" "$reason"
  exit 0
fi
exit 0
