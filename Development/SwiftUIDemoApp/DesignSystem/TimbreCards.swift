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

/// A pastel card that leads into a curated voice collection.
struct TimbreCollectionCard: View {

  let collection: TimbreCollection

  var body: some View {
    HStack(spacing: Timbre.Spacing.l) {
      ZStack {
        LinearGradient(
          colors: [Color(timbreHex: 0x2A2A2E), Color(timbreHex: 0x0B0B0C)],
          startPoint: .topLeading,
          endPoint: .bottomTrailing
        )
        TimbreOrb(palette: collection.palette)
          .frame(width: 120, height: 120)
          .offset(x: 36, y: 40)
          .opacity(0.55)
          .blur(radius: 6)
        Text(collection.mark)
          .font(.system(.largeTitle, design: .rounded).weight(.bold))
          .foregroundStyle(.white)
      }
      .frame(width: 112, height: 112)
      .clipShape(RoundedRectangle(cornerRadius: Timbre.Radius.tile, style: .continuous))

      Text(collection.title)
        .font(.timbreHeadline)
        .foregroundStyle(.timbreLabel)
        .lineLimit(3)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(Timbre.Spacing.s)
    .padding(.trailing, Timbre.Spacing.xs)
    .background(collection.tint, in: RoundedRectangle(cornerRadius: Timbre.Radius.card, style: .continuous))
  }
}

/// Audio levels drawn as rounded bars, filled up to the playback position.
struct TimbreWaveform: View {

  let levels: [CGFloat]
  var progress: Double = 0

  var body: some View {
    GeometryReader { proxy in
      let count = levels.count
      let spacing: CGFloat = 3
      let barWidth = max(2, (proxy.size.width - spacing * CGFloat(count - 1)) / CGFloat(count))
      HStack(alignment: .center, spacing: spacing) {
        ForEach(levels.indices, id: \.self) { index in
          Capsule()
            .fill(Double(index) / Double(count) < progress ? TimbreColor.timbreLabel : .timbreHairline)
            .frame(width: barWidth, height: max(barWidth, proxy.size.height * levels[index]))
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .accessibilityHidden(true)
  }

  /// Deterministic levels that read as speech.
  static func speech(count: Int = 36) -> [CGFloat] {
    (0..<count).map { index in
      let x = Double(index)
      let value = 0.5 + 0.3 * sin(x * 0.9) + 0.2 * sin(x * 2.3 + 1)
      return CGFloat(min(1, max(0.15, value)))
    }
  }
}

/// A compact player for a generated clip.
struct TimbreMiniPlayer: View {

  let voice: TimbreVoice
  let title: String
  @Binding var isPlaying: Bool
  var progress: Double

  var body: some View {
    VStack(alignment: .leading, spacing: Timbre.Spacing.m) {
      HStack(spacing: Timbre.Spacing.s) {
        TimbreOrb(palette: voice.palette)
          .frame(width: 44, height: 44)
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .font(.timbreHeadline)
            .foregroundStyle(.timbreLabel)
          Text(voice.name)
            .font(.timbreSubheadline)
            .foregroundStyle(.timbreSecondaryLabel)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)

        Button(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill") {
          isPlaying.toggle()
        }
        .buttonStyle(.timbreCircle(.filled, diameter: 44))
        .contentTransition(.symbolEffect(.replace))
      }

      HStack(spacing: Timbre.Spacing.s) {
        TimbreWaveform(levels: TimbreWaveform.speech(), progress: progress)
          .frame(height: 28)
        Text(Duration.seconds(42 * progress), format: .time(pattern: .minuteSecond))
          .font(.caption.monospacedDigit())
          .foregroundStyle(.timbreSecondaryLabel)
      }
    }
    .padding(Timbre.Spacing.m)
    .background(.timbreElevated, in: RoundedRectangle(cornerRadius: Timbre.Radius.card, style: .continuous))
    .timbreShadow()
  }
}

private struct MiniPlayerPreview: View {

  @State private var isPlaying = false

  var body: some View {
    TimbreMiniPlayer(
      voice: .theo,
      title: "Chapter 1 — The Lighthouse",
      isPlaying: $isPlaying,
      progress: 0.38
    )
  }
}

#Preview("Card - Collections") {
  ScrollView(.horizontal, showsIndicators: false) {
    HStack(spacing: Timbre.Spacing.s) {
      ForEach(TimbreCollection.all) { collection in
        TimbreCollectionCard(collection: collection)
          .frame(width: 300)
      }
    }
    .padding(Timbre.Spacing.xl)
  }
  .frame(maxHeight: .infinity, alignment: .top)
  .background(.timbreBackground)
}

#Preview("Mini Player") {
  MiniPlayerPreview()
    .padding(.top, Timbre.Spacing.m)
    .timbreCanvas()
}

#Preview("Waveform") {
  VStack(spacing: Timbre.Spacing.l) {
    ForEach([0, 0.35, 1] as [Double], id: \.self) { progress in
      TimbreWaveform(levels: TimbreWaveform.speech(), progress: progress)
        .frame(height: 32)
    }
  }
  .timbreCanvas()
}
