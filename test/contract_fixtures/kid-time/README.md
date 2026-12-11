# kid-time vectors

Shared cases for `KidTimeView` (Glint docs/design/kid-time-2026-11.md §9). Each file is one case: Hearth's
`time` object as sent, the moment it's read (`now`, `zone`, `h24`), the caller's `stop` words and
`stale_since` when set, the person-level counts Hearth 2026.11.61 sends beside `time` (`person`:
`total_minutes`, `used_minutes`, `unlimited_minutes`; absent from an older Hearth), and what every client must
show (`expect`). `KidTimeVectorsTest` runs them all; the
wall panel (and any copy of these rules in another language) runs the same files.

`expect` keys, each checked only when present: `left`, `out`, `unlimited`, `used_line` (null: none), `tighter`
(category ids, fewest left first), `info` (the ⓘ lines), `as_of`, `can_add`, `reason`, and `bar` (the kinds of the
bar's parts, in order).

`left` and the used line say time left in its long form (`TimeLeft`: "1 h 10 min left today", "20 min left"); a client
draws `TimeLeft.compact` of the same words ("1h 10m left today") only where the long form doesn't fit (owner 2026-11-25,
"min if it fits").
