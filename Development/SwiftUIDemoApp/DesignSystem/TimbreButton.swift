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

/// Timbre's pill buttons.
///
/// Regular and large buttons fill the available width, as on sign-in and
/// confirmation screens. Small buttons hug their label.
struct TimbreButtonStyle: ButtonStyle {

  enum Kind: CaseIterable {
    /// The single most important action on a screen.
    case primary
    case secondary
    case outline
  }

  let kind: Kind

  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.controlSize) private var controlSize

  func makeBody(configuration: Configuration) -> some View {
    let isCompact = controlSize == .small || controlSize == .mini
    configuration.label
      .font(isCompact ? .timbreSubheadline.weight(.medium) : .timbreHeadline)
      .lineLimit(1)
      .foregroundStyle(foreground)
      .padding(.horizontal, isCompact ? Timbre.Spacing.m : Timbre.Spacing.xl)
      .frame(maxWidth: isCompact ? nil : .infinity)
      .frame(height: height)
      .background(background, in: Capsule())
      .overlay {
        if kind == .outline {
          Capsule().strokeBorder(.timbreHairline)
        }
      }
      .contentShape(Capsule())
      .opacity(isEnabled ? 1 : 0.4)
      .scaleEffect(configuration.isPressed ? 0.97 : 1)
      .opacity(configuration.isPressed ? 0.85 : 1)
      .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
  }

  private var height: CGFloat {
    switch controlSize {
    case .mini, .small:
      return 36
    case .large, .extraLarge:
      return 56
    default:
      return 48
    }
  }

  private var foreground: TimbreColor {
    kind == .primary ? .timbreOnInverse : .timbreLabel
  }

  private var background: TimbreColor {
    switch kind {
    case .primary:
      return .timbreInverse
    case .secondary:
      return .timbreSurface
    case .outline:
      return .timbreBackground
    }
  }
}

/// Circular icon buttons: a filled one for adding, an elevated one for chrome.
struct TimbreCircleButtonStyle: ButtonStyle {

  enum Kind {
    case filled
    case elevated
  }

  let kind: Kind
  var diameter: CGFloat = 48

  @Environment(\.isEnabled) private var isEnabled

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(.title3.weight(.regular))
      .labelStyle(.iconOnly)
      .foregroundStyle(kind == .filled ? TimbreColor.timbreOnInverse : .timbreLabel)
      .frame(width: diameter, height: diameter)
      .background(kind == .filled ? TimbreColor.timbreInverse : .timbreElevated, in: Circle())
      .modifier(ElevationIfNeeded(isElevated: kind == .elevated))
      .contentShape(Circle())
      .opacity(isEnabled ? 1 : 0.4)
      .scaleEffect(configuration.isPressed ? 0.92 : 1)
      .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
  }

  private struct ElevationIfNeeded: ViewModifier {

    let isElevated: Bool

    func body(content: Content) -> some View {
      if isElevated {
        content.timbreShadow()
      } else {
        content
      }
    }
  }
}

extension ButtonStyle where Self == TimbreButtonStyle {

  static func timbre(_ kind: TimbreButtonStyle.Kind) -> Self {
    TimbreButtonStyle(kind: kind)
  }
}

extension ButtonStyle where Self == TimbreCircleButtonStyle {

  static func timbreCircle(
    _ kind: TimbreCircleButtonStyle.Kind,
    diameter: CGFloat = 48
  ) -> Self {
    TimbreCircleButtonStyle(kind: kind, diameter: diameter)
  }
}

#Preview("Button - Styles") {
  VStack(spacing: Timbre.Spacing.s) {
    Button("Continue with Apple", systemImage: "apple.logo") {}
      .buttonStyle(.timbre(.primary))
    Button("Continue with Google", systemImage: "globe") {}
      .buttonStyle(.timbre(.secondary))
    Button("Continue with email", systemImage: "envelope.fill") {}
      .buttonStyle(.timbre(.outline))
    Button("Continue with SSO") {}
      .buttonStyle(.timbre(.outline))
  }
  .controlSize(.large)
  .timbreCanvas()
}

#Preview("Button - Sizes") {
  VStack(alignment: .leading, spacing: Timbre.Spacing.xl) {
    ForEach(TimbreButtonStyle.Kind.allCases, id: \.self) { kind in
      VStack(spacing: Timbre.Spacing.s) {
        Button("Generate speech") {}
          .controlSize(.large)
        Button("Generate speech") {}
        HStack {
          Button("Preview", systemImage: "play.fill") {}
          Button("Share", systemImage: "square.and.arrow.up") {}
        }
        .controlSize(.small)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .buttonStyle(.timbre(kind))
    }
  }
  .timbreCanvas()
}

#Preview("Button - Disabled") {
  VStack(spacing: Timbre.Spacing.s) {
    ForEach(TimbreButtonStyle.Kind.allCases, id: \.self) { kind in
      Button("Generate speech") {}
        .buttonStyle(.timbre(kind))
    }
  }
  .disabled(true)
  .timbreCanvas()
}

#Preview("Button - Circle") {
  HStack(spacing: Timbre.Spacing.l) {
    Button("Add voice", systemImage: "plus") {}
      .buttonStyle(.timbreCircle(.filled))
    Button("Create", systemImage: "plus") {}
      .buttonStyle(.timbreCircle(.elevated, diameter: 56))
    Button("Close", systemImage: "xmark") {}
      .buttonStyle(.timbreCircle(.elevated, diameter: 40))
    Button("Play", systemImage: "play.fill") {}
      .buttonStyle(.timbreCircle(.filled, diameter: 40))
  }
  .padding(.vertical, Timbre.Spacing.xl)
  .timbreCanvas()
}
