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

/// A section title with an optional supporting line.
struct TimbreSectionHeader: View {

  let title: String
  var subtitle: String?

  var body: some View {
    VStack(alignment: .leading, spacing: Timbre.Spacing.xxs) {
      Text(title)
        .font(.timbreTitle)
        .foregroundStyle(.timbreLabel)
      if let subtitle {
        Text(subtitle)
          .font(.timbreSubheadline)
          .foregroundStyle(.timbreSecondaryLabel)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(.isHeader)
  }
}

/// A small capsule that marks something as new.
struct TimbreBadge: View {

  let text: String

  var body: some View {
    Text(text.uppercased())
      .font(.caption2.weight(.semibold))
      .foregroundStyle(.white)
      .padding(.horizontal, Timbre.Spacing.xs)
      .padding(.vertical, 3)
      .background(.timbreHighlight, in: Capsule())
  }
}

/// A voice with its orb, name, and details.
struct TimbreVoiceRow: View {

  let voice: TimbreVoice

  var body: some View {
    HStack(spacing: Timbre.Spacing.m) {
      TimbreOrb(palette: voice.palette)
        .frame(width: 48, height: 48)
      VStack(alignment: .leading, spacing: Timbre.Spacing.xxs) {
        Text(voice.title)
          .font(.timbreHeadline)
          .foregroundStyle(.timbreLabel)
        Text(voice.details)
          .font(.timbreSubheadline)
          .foregroundStyle(.timbreSecondaryLabel)
      }
      .lineLimit(1)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .contentShape(Rectangle())
  }
}

/// A row whose leading circle button states the action.
struct TimbreActionRow: View {

  let title: String
  let subtitle: String
  var systemImage = "plus"
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      HStack(spacing: Timbre.Spacing.m) {
        Image(systemName: systemImage)
          .font(.title3)
          .foregroundStyle(.timbreOnInverse)
          .frame(width: 48, height: 48)
          .background(.timbreInverse, in: Circle())
        VStack(alignment: .leading, spacing: Timbre.Spacing.xxs) {
          Text(title)
            .font(.timbreHeadline)
            .foregroundStyle(.timbreLabel)
          Text(subtitle)
            .font(.timbreSubheadline)
            .foregroundStyle(.timbreSecondaryLabel)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}

/// A creation tool on a flat surface, with artwork fading in from the trailing edge.
struct TimbreToolRow: View {

  let tool: TimbreTool

  var body: some View {
    HStack(spacing: Timbre.Spacing.s) {
      Image(systemName: tool.systemImage)
        .font(.body.weight(.medium))
        .frame(width: 24)
      Text(tool.title)
        .font(.timbreBody)
      Spacer(minLength: Timbre.Spacing.m)
    }
    .foregroundStyle(.timbreLabel)
    .padding(.leading, Timbre.Spacing.l)
    .frame(height: 60)
    .frame(maxWidth: .infinity)
    .background(alignment: .trailing) {
      TimbreToolArtwork(palettes: tool.artwork)
        .frame(width: 120)
        .mask {
          LinearGradient(
            colors: [.clear, .black],
            startPoint: .leading,
            endPoint: UnitPoint(x: 0.45, y: 0.5)
          )
        }
    }
    .background(.timbreSurface)
    .clipShape(RoundedRectangle(cornerRadius: Timbre.Radius.row, style: .continuous))
    .overlay(alignment: .topTrailing) {
      if tool.isNew {
        TimbreBadge(text: "New")
          .offset(x: 4, y: -8)
      }
    }
    .contentShape(RoundedRectangle(cornerRadius: Timbre.Radius.row, style: .continuous))
  }
}

/// Scattered gradient tiles that hint at a tool's output.
private struct TimbreToolArtwork: View {

  let palettes: [TimbreOrbPalette]

  var body: some View {
    ZStack {
      ForEach(Array(palettes.enumerated()), id: \.offset) { index, palette in
        let layout = Self.layouts[index % Self.layouts.count]
        RoundedRectangle(cornerRadius: 8, style: .continuous)
          .fill(
            LinearGradient(
              colors: palette.colors,
              startPoint: .topLeading,
              endPoint: .bottomTrailing
            )
          )
          .frame(width: 40, height: 40)
          .rotationEffect(.degrees(layout.rotation))
          .offset(x: layout.x, y: layout.y)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .offset(x: 12)
  }

  private static let layouts: [(x: CGFloat, y: CGFloat, rotation: Double)] = [
    (8, -10, -8),
    (34, 14, 10),
    (-16, 18, 4),
  ]
}

#Preview("Row - Tools") {
  VStack(spacing: Timbre.Spacing.s) {
    ForEach(TimbreTool.all) { tool in
      TimbreToolRow(tool: tool)
    }
  }
  .timbreCanvas()
}

#Preview("Row - Voices") {
  VStack(alignment: .leading, spacing: Timbre.Spacing.l) {
    TimbreSectionHeader(title: "Default voices", subtitle: "Ready to use in every project")
    ForEach(TimbreVoice.library) { voice in
      TimbreVoiceRow(voice: voice)
    }
  }
  .timbreCanvas()
}

#Preview("Row - Action") {
  TimbreActionRow(title: "Add a new voice", subtitle: "Create or clone a voice in seconds") {}
    .timbreCanvas()
}

#Preview("Section Header and Badge") {
  VStack(alignment: .leading, spacing: Timbre.Spacing.xl) {
    TimbreSectionHeader(title: "Voice collections", subtitle: "Hand-picked for your projects")
    TimbreSectionHeader(title: "Recent")
    HStack(spacing: Timbre.Spacing.xs) {
      TimbreBadge(text: "New")
      TimbreBadge(text: "Beta")
    }
  }
  .timbreCanvas()
}
