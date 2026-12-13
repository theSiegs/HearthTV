# Glint's look, copied from Glint

These files are copies from Glint's `glint-look` module (theSiegs/Glint, commit 9b6544cd1), taken at build time. Hearth
TV draws its Glint card style, the dock's Glint glass and the shelf from them; nothing reads Glint at run time.

To take a newer copy: copy the files from Glint, update the commit and the hashes below, run `flutter test
test/glint_look_test.dart`, and make `lib/glint_look.dart` follow any value the test says changed.

| file | from (Glint) | sha256 |
| --- | --- | --- |
| `glint-tokens.json` | `glint-look/tokens/glint-tokens.json` | `523120aa6bf3038f2293146d4945a91e9924dc50d0baa83c1a38364a4e0d98db` |
| `SELAWIK-OFL.txt` | `glint-look/SELAWIK-OFL.txt` | `77b7c2506d4efb22e09c8ccf10159f4956eab3ef7c007fef95de136bcf45300c` |
| `fonts/glint_sans_light.ttf` | `glint-look/src/main/res/font/glint_sans_light.ttf` | `dc0c64497f43b6466ef53c3f43c9bf6d0a8b7ee0bbfc8a01b165d95bca8a7770` |
| `fonts/glint_sans_semilight.ttf` | `glint-look/src/main/res/font/glint_sans_semilight.ttf` | `5c42ff7a6487053be609cf49a9536cab7d0224eec5b8044a6de7f5d7a2f074ec` |
| `fonts/selawik_semibold.ttf` | `glint-look/src/main/res/font/selawik_semibold.ttf` | `0a9e9d0549a10f24bef9b3a29e06fe6e0b5c21e7a784c503b048a307841a7783` |

The fonts are Selawik (Microsoft) under the SIL Open Font License 1.1 (`SELAWIK-OFL.txt`); Glint Sans is Glint's
build of Selawik Light and Semilight with tabular figures added. The licence is shown in About → licences.
