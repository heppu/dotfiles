#!/bin/sh

zalpine-status --json 2>/dev/null | jq -c '
  if (.behind // 0) > 0 then
    {text: "\(.behind)", class: "update", tooltip: "\(.current.version // "unknown") -> \(.next.version // "unknown")\nbehind: \(.behind)"}
  else
    {text: "", class: "", tooltip: ""}
  end'
