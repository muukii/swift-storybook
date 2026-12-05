//
// Copyright (c) 2020 Eureka, Inc.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Timbre is the design system of the demo's fictional voice app.
///
/// The interface stays monochrome so that color belongs to content: voice
/// orbs, collection cards, and the occasional badge. Surfaces are flat grays,
/// controls are pills, and floating chrome carries a soft shadow.
enum Timbre {

  /// The 4-point spacing scale.
  enum Spacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let s: CGFloat = 12
    static let m: CGFloat = 16
    static let l: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
  }

  /// Continuous corner radii. Controls use capsules instead.
  enum Radius {
    static let tile: CGFloat = 16
    static let row: CGFloat = 20
    static let card: CGFloat = 28
  }
}

// MARK: - Color

/// A Timbre color token with a light and a dark value.
///
/// It resolves from SwiftUI's color scheme, so a page-level appearance
/// override applies without relaunching. UIKit views use ``uiColor``.
struct TimbreColor: ShapeStyle {

  let name: String
  let light: UInt32
  let dark: UInt32

  func resolve(in environment: EnvironmentValues) -> Color {
    Color(timbreHex: environment.colorScheme == .dark ? dark : light)
  }

  #if canImport(UIKit)
  var uiColor: UIColor {
    UIColor { traits in
      UIColor(timbreHex: traits.userInterfaceStyle == .dark ? dark : light)
    }
  }
  #endif
}

extension ShapeStyle where Self == TimbreColor {

  static var timbreBackground: TimbreColor {
    .init(name: "Background", light: 0xFFFFFF, dark: 0x000000)
  }

  /// Flat fill for rows, secondary buttons, and fields.
  static var timbreSurface: TimbreColor {
    .init(name: "Surface", light: 0xF2F2F3, dark: 0x1C1C1E)
  }

  /// Floating chrome: tab bar, search field, close button.
  static var timbreElevated: TimbreColor {
    .init(name: "Elevated", light: 0xFFFFFF, dark: 0x2C2C2E)
  }

  static var timbreLabel: TimbreColor {
    .init(name: "Label", light: 0x0B0B0C, dark: 0xF5F5F7)
  }

  static var timbreSecondaryLabel: TimbreColor {
    .init(name: "Secondary Label", light: 0x86868B, dark: 0x98989F)
  }

  static var timbreHairline: TimbreColor {
    .init(name: "Hairline", light: 0xE5E5E7, dark: 0x38383A)
  }

  /// The primary action fill: black in light, white in dark.
  static var timbreInverse: TimbreColor {
    .init(name: "Inverse", light: 0x0B0B0C, dark: 0xF5F5F7)
  }

  static var timbreOnInverse: TimbreColor {
    .init(name: "On Inverse", light: 0xFFFFFF, dark: 0x0B0B0C)
  }

  /// The only saturated UI color, reserved for "new" badges.
  static var timbreHighlight: TimbreColor {
    .init(name: "Highlight", light: 0xF97316, dark: 0xFB8A3C)
  }

  static var timbreSky: TimbreColor {
    .init(name: "Sky", light: 0xE2EEFB, dark: 0x1E2A38)
  }

  static var timbreBlush: TimbreColor {
    .init(name: "Blush", light: 0xFDE6E3, dark: 0x3A2624)
  }

  static var timbreMint: TimbreColor {
    .init(name: "Mint", light: 0xDDF5EA, dark: 0x1D3329)
  }
}

extension Color {

  init(timbreHex hex: UInt32) {
    self.init(
      .sRGB,
      red: Double((hex >> 16) & 0xFF) / 255,
      green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255
    )
  }
}

#if canImport(UIKit)
extension UIColor {

  convenience init(timbreHex hex: UInt32) {
    self.init(
      red: CGFloat((hex >> 16) & 0xFF) / 255,
      green: CGFloat((hex >> 8) & 0xFF) / 255,
      blue: CGFloat(hex & 0xFF) / 255,
      alpha: 1
    )
  }
}
#endif

// MARK: - Typography

extension Font {

  /// Screen titles. Medium weight keeps large type calm.
  static let timbreDisplay = Font.largeTitle.weight(.medium)
  static let timbreTitle = Font.title2.weight(.medium)
  static let timbreHeadline = Font.body.weight(.medium)
  static let timbreBody = Font.body
  static let timbreSubheadline = Font.subheadline
  static let timbreCaption = Font.caption2.weight(.medium)
}

// MARK: - Elevation

extension View {

  /// The soft, wide shadow of floating chrome.
  func timbreShadow() -> some View {
    shadow(color: .black.opacity(0.04), radius: 2, y: 1)
      .shadow(color: .black.opacity(0.08), radius: 24, y: 10)
  }

  /// Gives component previews the Timbre background and margins.
  func timbreCanvas(maxWidth: CGFloat = 420) -> some View {
    frame(maxWidth: maxWidth)
      .padding(Timbre.Spacing.xl)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      .background(.timbreBackground)
  }
}

// MARK: - Token previews

private struct ColorTokensPreview: View {

  private let tokens: [TimbreColor] = [
    .timbreBackground, .timbreSurface, .timbreElevated,
    .timbreLabel, .timbreSecondaryLabel, .timbreHairline,
    .timbreInverse, .timbreOnInverse, .timbreHighlight,
    .timbreSky, .timbreBlush, .timbreMint,
  ]

  var body: some View {
    LazyVGrid(
      columns: [GridItem(.adaptive(minimum: 96), spacing: Timbre.Spacing.m)],
      alignment: .leading,
      spacing: Timbre.Spacing.l
    ) {
      ForEach(tokens, id: \.name) { token in
        VStack(alignment: .leading, spacing: Timbre.Spacing.xs) {
          RoundedRectangle(cornerRadius: Timbre.Radius.tile, style: .continuous)
            .fill(token)
            .frame(height: 64)
            .overlay {
              RoundedRectangle(cornerRadius: Timbre.Radius.tile, style: .continuous)
                .strokeBorder(.timbreHairline)
            }
          Text(token.name)
            .font(.timbreCaption)
            .foregroundStyle(.timbreLabel)
          Text(hex(token))
            .font(.caption2.monospaced())
            .foregroundStyle(.timbreSecondaryLabel)
        }
      }
    }
  }

  @Environment(\.colorScheme) private var colorScheme

  private func hex(_ token: TimbreColor) -> String {
    String(format: "#%06X", colorScheme == .dark ? token.dark : token.light)
  }
}

private struct TypographyTokensPreview: View {

  private let styles: [(name: String, font: Font, sample: String)] = [
    ("Display", .timbreDisplay, "Voices"),
    ("Title", .timbreTitle, "Voice collections"),
    ("Headline", .timbreHeadline, "Text to Speech"),
    ("Body", .timbreBody, "Bring a script to life in any voice."),
    ("Subheadline", .timbreSubheadline, "English · Narration · Calm"),
    ("Caption", .timbreCaption, "Home"),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: Timbre.Spacing.l) {
      ForEach(styles, id: \.name) { style in
        VStack(alignment: .leading, spacing: Timbre.Spacing.xxs) {
          Text(style.name.uppercased())
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.timbreSecondaryLabel)
          Text(style.sample)
            .font(style.font)
            .foregroundStyle(.timbreLabel)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
  }
}

#Preview("Tokens - Color") {
  ScrollView {
    ColorTokensPreview()
      .timbreCanvas(maxWidth: 560)
  }
  .background(.timbreBackground)
}

#Preview("Tokens - Typography") {
  TypographyTokensPreview()
    .timbreCanvas()
}
