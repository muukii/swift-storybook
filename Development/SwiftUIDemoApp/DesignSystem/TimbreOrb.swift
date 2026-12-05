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

/// The pastel gradients that give each voice its identity.
struct TimbreOrbPalette: Hashable {

  let name: String
  let hexes: [UInt32]
  let angle: Double

  var colors: [Color] {
    hexes.map(Color.init(timbreHex:))
  }

  static let ember = TimbreOrbPalette(
    name: "Ember",
    hexes: [0xFF8A5B, 0xFFE1CC, 0xFF5E7E, 0xFFB38A],
    angle: 20
  )
  static let lagoon = TimbreOrbPalette(
    name: "Lagoon",
    hexes: [0x4FDDF2, 0xE3FCFF, 0x1FB8E0, 0xA7F0FF],
    angle: 140
  )
  static let tide = TimbreOrbPalette(
    name: "Tide",
    hexes: [0x2C7DFF, 0x9ADCFF, 0x0B3D91, 0x47B2FF],
    angle: 260
  )
  static let amber = TimbreOrbPalette(
    name: "Amber",
    hexes: [0xFFC94D, 0xFFF4D6, 0xF59E0B, 0xFFE08A],
    angle: 80
  )
  static let moss = TimbreOrbPalette(
    name: "Moss",
    hexes: [0x4FD69B, 0xE6FFF2, 0x16A574, 0xA8F0CB],
    angle: 200
  )
  static let rose = TimbreOrbPalette(
    name: "Rose",
    hexes: [0xFF7AA8, 0xFFE3EC, 0xE8466B, 0xFFB3C7],
    angle: 320
  )

  static let all: [TimbreOrbPalette] = [.ember, .lagoon, .tide, .amber, .moss, .rose]
}

/// A voice's avatar: a conic swirl with a soft highlight.
struct TimbreOrb: View {

  let palette: TimbreOrbPalette

  var body: some View {
    GeometryReader { proxy in
      let diameter = min(proxy.size.width, proxy.size.height)
      let colors = palette.colors
      ZStack {
        AngularGradient(
          colors: colors + [colors[0]],
          center: .center,
          angle: .degrees(palette.angle)
        )
        AngularGradient(
          colors: colors.reversed() + [colors[colors.count - 1]],
          center: UnitPoint(x: 0.62, y: 0.4),
          angle: .degrees(palette.angle + 90)
        )
        .blur(radius: diameter * 0.12)
        .opacity(0.65)
        RadialGradient(
          colors: [.white.opacity(0.6), .white.opacity(0)],
          center: UnitPoint(x: 0.36, y: 0.3),
          startRadius: 0,
          endRadius: diameter * 0.45
        )
      }
      .frame(width: diameter, height: diameter)
      .clipShape(Circle())
      .overlay {
        Circle().strokeBorder(.white.opacity(0.3), lineWidth: max(0.5, diameter * 0.01))
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityHidden(true)
  }
}

/// The signed-in person's initial, ringed so it reads on any background.
struct TimbreAvatar: View {

  let initial: String
  var tint: Color = Color(timbreHex: 0x3A9CA8)

  var body: some View {
    Text(initial)
      .font(.timbreHeadline)
      .foregroundStyle(.white)
      .frame(width: 40, height: 40)
      .background(tint, in: Circle())
      .padding(3)
      .background(.timbreElevated, in: Circle())
      .timbreShadow()
      .accessibilityLabel("Account")
  }
}

#if canImport(UIKit)
/// ``TimbreOrb`` for UIKit screens, drawn with a conic gradient layer.
final class TimbreOrbView: UIView {

  override class var layerClass: AnyClass {
    CAGradientLayer.self
  }

  private let highlight = CAGradientLayer()

  init(palette: TimbreOrbPalette) {
    super.init(frame: .zero)
    let gradient = layer as! CAGradientLayer
    gradient.type = .conic
    gradient.colors = (palette.hexes + [palette.hexes[0]]).map {
      UIColor(timbreHex: $0).cgColor
    }
    gradient.startPoint = CGPoint(x: 0.5, y: 0.5)
    let radians = palette.angle * .pi / 180
    gradient.endPoint = CGPoint(x: 0.5 + cos(radians) * 0.5, y: 0.5 + sin(radians) * 0.5)

    highlight.type = .radial
    highlight.colors = [
      UIColor.white.withAlphaComponent(0.6).cgColor,
      UIColor.white.withAlphaComponent(0).cgColor,
    ]
    highlight.startPoint = CGPoint(x: 0.36, y: 0.3)
    highlight.endPoint = CGPoint(x: 0.86, y: 0.8)
    layer.addSublayer(highlight)

    clipsToBounds = true
    isAccessibilityElement = false
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    layer.cornerRadius = min(bounds.width, bounds.height) / 2
    highlight.frame = bounds
  }
}
#endif

#Preview("Orb - Palettes") {
  LazyVGrid(
    columns: [GridItem(.adaptive(minimum: 96), spacing: Timbre.Spacing.l)],
    spacing: Timbre.Spacing.xl
  ) {
    ForEach(TimbreOrbPalette.all, id: \.self) { palette in
      VStack(spacing: Timbre.Spacing.xs) {
        TimbreOrb(palette: palette)
          .frame(width: 72, height: 72)
        Text(palette.name)
          .font(.timbreCaption)
          .foregroundStyle(.timbreSecondaryLabel)
      }
    }
  }
  .timbreCanvas()
}

#Preview("Orb - Sizes") {
  HStack(alignment: .bottom, spacing: Timbre.Spacing.s) {
    ForEach([20, 32, 48, 72, 112] as [CGFloat], id: \.self) { size in
      TimbreOrb(palette: .lagoon)
        .frame(width: size, height: size)
    }
  }
  .timbreCanvas(maxWidth: 560)
}

#Preview("Avatar") {
  HStack(spacing: Timbre.Spacing.l) {
    TimbreAvatar(initial: "J")
    TimbreAvatar(initial: "M", tint: Color(timbreHex: 0x2C7DFF))
    TimbreAvatar(initial: "K", tint: Color(timbreHex: 0xF97316))
  }
  .padding(.vertical, Timbre.Spacing.m)
  .timbreCanvas()
}
