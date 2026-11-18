#!/bin/sh

zalpine-status --json 2>/dev/null | jq -c '
  if (.behind // 0) > 0 then
    {text: "\(.behind)", class: "update", tooltip: ([
      "\(.current.version // "unknown") -> \(.next.version // "unknown")",
      "behind: \(.behind)",
      (if .details then empty else "packages unknown until root runs zalpine-status" end),
      (.packages.upgraded[] | "\(.name) \(.from) -> \(.to)"),
      (.packages.added[] | "+ \(.name) \(.version)"),
      (.packages.removed[] | "- \(.name) \(.version)")
    ] | join("\n"))}
  else
    {text: "", class: "", tooltip: ""}
  end'
