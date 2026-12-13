/*
 * Hearth
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flauncher/glint_look.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/card_style.dart';
import 'package:flauncher/widgets/home_dock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Glint's tokens are a copy (assets/glint/SOURCE.md): the copy is pinned by hash, and every value GlintLook uses is
/// read from it here, so a new copy that changes one fails until lib/glint_look.dart follows.
void main() {
  final Map<String, dynamic> tokens =
      jsonDecode(File("assets/glint/glint-tokens.json").readAsStringSync()) as Map<String, dynamic>;
  dynamic at(String path) => path.split(".").fold<dynamic>(tokens, (node, key) => (node as Map<String, dynamic>)[key]);
  Color color(String path) => Color(int.parse((at(path) as String).substring(1), radix: 16));
  double number(String path) => (at(path) as num).toDouble();

  test('every copied file matches the hash SOURCE.md pins', () {
    final rows = RegExp(r"^\| `([^`]+)` \| `[^`]+` \| `([0-9a-f]{64})` \|$", multiLine: true)
        .allMatches(File("assets/glint/SOURCE.md").readAsStringSync())
        .toList();
    expect(rows, hasLength(5));
    for (final row in rows) {
      final bytes = File("assets/glint/${row.group(1)}").readAsBytesSync();
      expect(sha256.convert(bytes).toString(), row.group(2), reason: row.group(1));
    }
  });

  test('GlintLook follows the tokens', () {
    expect(GlintLook.accent, color("colors.accent.default"));
    expect(accentColorFromHex(GlintLook.accentHex), GlintLook.accent);
    expect(accentColorEmber, GlintLook.accentHex);
    expect(GlintLook.glassDark, color("glass.dark"));
    // Smoke at the default clarity (glass.clarity.default / 100)
    final clarity = number("glass.clarity.default") / 100;
    expect(GlintLook.glassAlpha,
        closeTo(number("glass.strengthBase") + number("glass.strengthFrost") * clarity + number("glass.smoke.extra"), 1e-9));
    expect(GlintLook.hairlineAlpha, number("glass.hairline.onDark"));
    expect(GlintLook.hairlineWidth, number("glass.hairline.widthDp"));
    expect(GlintLook.shineWarm, color("glass.shine.warm"));
    expect(GlintLook.shineWarmMix, number("glass.shine.warmMix"));
    expect(GlintLook.shineAlpha, number("glass.shine.onDark"));
    expect(GlintLook.shineHeight, number("glass.shine.heightDp"));
    expect(GlintLook.onStripWidth, number("glass.tileTint.colorStripWidthDp"));
    expect(GlintLook.corner, number("shape.tileCorner.defaultDp"));
    expect(GlintLook.tileGap, number("spacing.tileGapDp"));
    expect(GlintLook.deckEdges, at("edges.deck.edges"));
    expect(GlintLook.deckStepLarge, number("edges.deck.stepDp.large"));
    expect(GlintLook.deckFillAlpha, number("edges.deck.fillAlpha.plain"));
    expect(GlintLook.deckRimAlpha, number("edges.deck.rimAlpha.plain"));
    expect(GlintLook.labelSize, number("type.styles.label.sizeSp"));
    expect(GlintLook.labelWeight.value, at("type.styles.label.weight"));
    expect(GlintLook.titleSize, number("type.styles.title.sizeSp"));
    expect(GlintLook.displayWeight.value, at("type.displayWeight"));
    expect(at("type.case.label"), "lower");
  });

  test('the fonts pubspec.yaml bundles are the copied ones', () {
    final pubspec = File("pubspec.yaml").readAsStringSync();
    for (final font in ["glint_sans_light.ttf", "glint_sans_semilight.ttf", "selawik_semibold.ttf"]) {
      expect(pubspec, contains("assets/glint/fonts/$font"));
    }
    expect(pubspec, contains("family: ${GlintLook.faceFamily}"));
    expect(pubspec, contains("assets/glint/glint-tokens.json"));
  });

  test("Glint's card style: its corners, a 6 % grow and a 4 dp ring that glows", () {
    final style = CardStyle.of(CardStyle.glintStyle);
    expect(style.radius, GlintLook.corner);
    expect(style.focusScale, 1.06);
    expect(style.outlineWidth, 4);
    expect(style.glow, isTrue);
    expect(style.twoTone, isFalse);
    expect(CardStyle.isGlint("glint"), isTrue);
    expect(CardStyle.isGlint("modern"), isFalse);
    expect(dockRadiusForTheme("glint"), GlintLook.corner + kDockInnerPadding);
  });

  testWidgets("Glint's glass: smoke, hairline and the warm shine; faint has no shine", (tester) async {
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Row(children: [
        SizedBox(width: 100, height: 50, child: GlintGlass(shape: BorderRadius.circular(GlintLook.corner))),
        SizedBox(
            width: 100,
            height: 50,
            child: GlintGlass(key: const Key("faint"), shape: BorderRadius.circular(GlintLook.corner), faint: true)),
      ]),
    ));
    final box = tester.widget<DecoratedBox>(find.byKey(const Key("glint_glass")).first);
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, GlintLook.glass);
    expect((decoration.border as Border).top.color, GlintLook.hairline);
    expect(find.descendant(of: find.byKey(const Key("faint")), matching: find.byType(Container)), findsNothing);
    expect(find.byType(Container), findsOneWidget);
  });
}
