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

import 'package:flutter/material.dart';

/// Glint's look on the TV, from `assets/glint/glint-tokens.json` (copied from Glint at build time; see
/// assets/glint/SOURCE.md). One Flutter logical pixel is one Glint dp, so the dp values are used as they are.
///
/// test/glint_look_test.dart reads the JSON and checks every value here against it, so a new copy of the tokens
/// that changes one fails until this file follows.
abstract final class GlintLook {
  /// `colors.accent.default` (Ember): lit strips, the focus ring, progress.
  static const Color accent = Color(0xFFF0955A);

  /// The accent as a Settings → Look → Accent value.
  static const String accentHex = "F0955A";

  /// `glass.dark`, at Smoke and the default clarity 40: strengthBase + strengthFrost × 0.4 + smoke.extra.
  static const Color glassDark = Color(0xFF0E1016);
  static const double glassAlpha = 0.06 + 0.49 * 0.40 + 0.12;

  /// `glass.hairline.onDark`, `widthDp`: the tile's edge.
  static const double hairlineAlpha = 0.16;
  static const double hairlineWidth = 1;

  /// `glass.shine`: the warm line along the top, `warm` mixed `warmMix` into white at `onDark`.
  static const Color shineWarm = Color(0xFFFFB27A);
  static const double shineWarmMix = 0.15;
  static const double shineAlpha = 0.16;
  static const double shineHeight = 2.5;

  /// `glass.tileTint.colorStripWidthDp`: the "on" strip.
  static const double onStripWidth = 4;

  /// `shape.tileCorner.defaultDp`.
  static const double corner = 12;

  /// `spacing.tileGapDp`.
  static const double tileGap = 8;

  /// `edges.deck`: a stack's edges peeking out bottom right.
  static const int deckEdges = 2;
  static const double deckStepLarge = 3;
  static const double deckFillAlpha = 0.28;
  static const double deckRimAlpha = 0.55;

  /// `type.styles.label`: lowercase, semibold. On the TV the label is twice Glint's sp (design §5).
  static const double labelSize = 12;
  static const FontWeight labelWeight = FontWeight.w600;

  /// `type.styles.title`.
  static const double titleSize = 24;

  /// `type.displayWeight`: big values in the light face.
  static const FontWeight displayWeight = FontWeight.w300;

  /// The faces bundled from Glint (pubspec.yaml): Glint Sans is Selawik's Light and Semilight with tabular figures.
  static const String faceFamily = "GlintSans";

  /// TV only (Glint has no D-pad): the focused tile grows 6 % and wears a 4 dp ring in the accent.
  static const double focusScale = 1.06;
  static const double focusRingWidth = 4;

  /// The tile's fill.
  static Color get glass => glassDark.withValues(alpha: glassAlpha);

  /// The tile's edge.
  static Color get hairline => Colors.white.withValues(alpha: hairlineAlpha);

  /// The warm shine along the top edge.
  static Color get shine => Color.lerp(Colors.white, shineWarm, shineWarmMix)!.withValues(alpha: shineAlpha);

  /// Text on a tile: a label at 72 % until its tile has focus (design §5).
  static TextStyle label({bool focused = false}) => TextStyle(
        fontFamily: faceFamily,
        fontSize: labelSize,
        fontWeight: labelWeight,
        color: Colors.white.withValues(alpha: focused ? 1 : 0.72),
        height: 1.2,
      );

  /// A tile's big value, bottom left.
  static TextStyle value(double size) => TextStyle(
        fontFamily: faceFamily,
        fontSize: size,
        fontWeight: displayWeight,
        color: Colors.white,
        height: 1.0,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
