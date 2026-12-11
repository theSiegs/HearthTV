# kid-time vectors: a copy of Glint's

These files are byte-for-byte copies of Glint's `hearth-client/core/src/test/resources/kid-time/` (what a kid's time
left reads as, Glint docs/design/kid-time-2026-11.md §9). Glint is the one source: change the cases there, never here.

- Glint commit: d76f23221 (main)
- sha256 of each file:

```
a6fdd6e1fbad16f02e4dd1d7dc251a6f5f9e8d5da902eae9dbd17ee31acf7dcd  01-plain-day.json
36f47262afca264fdaa13ce1018f821767d0b15223fcefdddd71b5d2dfe8ab2a  02-category-done.json
8e1078883f1fa47483cc4e481bfafa1fde2e6e3412b86bc40de33b1a531abe34  03-category-tighter.json
80e8651f1a571e536dd5085270d5f0a5f4cb2f516459de0e5c8f6897f7dd4631  04-out.json
3d4cb9b2d15e2f67cea534953ddd68c283eaa27760fe14d509298f632061b6ab  05-unlimited-today.json
a371d4a442d65ed402441db66b98e4ca5189211f7ef4d0bfaa450736e7bd7fd8  06-unlimited-until.json
c8f6ff2010ba9af802e4b4804b8003880b7b06220cb951616478a3db0309ae89  07-no-daily-time.json
d5a645b69d56b837dd5ee74374a91d253fc38a47c3f2727cd6d7d663670f387f  08-off-today.json
fbb4eb1ef57a7c3a3a546d1956b86c2b934c6debacdea33178e7e7c3304da12b  09-out-of-reach.json
92c82d0b08b04410341adf845d18e8235019da7115dfbbcf65bc6e3353116d82  10-paused.json
ce36ede8cb4afde4822ca90f9b9a45e01c6bc567232636567a6a9521c5d7b812  11-outside-daily-time.json
b5f51a6342f2e3553daa007eb5cec15892eb1f1b62d600a2042850b66d133076  12-nothing-yet.json
77e947023ff691237cc248455ccb133e9fc0bff441a7abc9ddebd2cc5eff5d9e  13-unlimited-older-hearth.json
004aa100636c7bee0c41b35110a779a9a7e3361fd47dfc8a0089c98f15986ff2  README.md
```

`test/contract_fixtures/kid_time_vectors_test.dart` refuses a copy whose sha256 differs from these lines, then runs
every case's `left`, `out` and `unlimited` through Hearth TV's own today's line (`timeLeftLine`). Hearth TV draws
only that line of Glint's view; the used line, the bar, `tighter`, `info`, `as_of`, `can_add` and `reason` have no
counterpart on the TV and aren't checked. Where Hearth TV says it differently on purpose today, the test lists the
difference and the words Hearth TV says, so a change on either side shows.

To take a newer copy: copy the folder from Glint, rewrite the lines above (`sha256sum *.json README.md`) and the
commit, and run `flutter test test/contract_fixtures`.
