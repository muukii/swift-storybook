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

/// A compact summary of a speech generation job.
///
/// The card is stateless so each state can be rendered on its own in
/// Storybook. Callers that need interaction own the state and update it from
/// `onAction`.
struct TimbreStatusCard: View {

  enum Status: Equatable {

    /// Work is in progress. Pass `nil` when the total is unknown.
    case generating(progress: Double?)
    case ready
    case failed

    fileprivate var title: LocalizedStringResource {
      switch self {
      case .generating:
        return "Generating speech"
      case .ready:
        return "Your audio is ready"
      case .failed:
        return "Generation stopped"
      }
    }

    fileprivate var symbolName: String {
      switch self {
      case .generating:
        return "waveform"
      case .ready:
        return "checkmark"
      case .failed:
        return "exclamationmark"
      }
    }

    fileprivate var progress: Double? {
      guard case .generating(let progress) = self else {
        return nil
      }
      return progress
    }

    fileprivate var isGenerating: Bool {
      guard case .generating = self else {
        return false
      }
      return true
    }
  }

  let status: Status
  let message: LocalizedStringResource
  let actionTitle: LocalizedStringResource?
  let onAction: @MainActor () -> Void

  init(
    status: Status,
    message: LocalizedStringResource,
    actionTitle: LocalizedStringResource? = nil,
    onAction: @escaping @MainActor () -> Void = {}
  ) {
    self.status = status
    self.message = message
    self.actionTitle = actionTitle
    self.onAction = onAction
  }

  var body: some View {
    VStack(alignment: .leading, spacing: Timbre.Spacing.l) {
      HStack(spacing: Timbre.Spacing.s) {
        StatusIcon(status: status)
        Text(status.title)
          .font(.timbreHeadline)
          .foregroundStyle(.timbreLabel)
          .frame(maxWidth: .infinity, alignment: .leading)
      }

      Text(message)
        .font(.timbreBody)
        .foregroundStyle(.timbreSecondaryLabel)
        .fixedSize(horizontal: false, vertical: true)

      if status.isGenerating {
        GenerationProgress(progress: status.progress)
      }

      if let actionTitle {
        Button(action: onAction) {
          Text(actionTitle)
        }
        .buttonStyle(.timbre(status == .failed ? .primary : .secondary))
      }
    }
    .padding(Timbre.Spacing.l)
    .background(.timbreSurface, in: RoundedRectangle(cornerRadius: Timbre.Radius.card, style: .continuous))
  }
}

private struct StatusIcon: View {

  let status: TimbreStatusCard.Status

  var body: some View {
    Group {
      if status == .failed {
        Image(systemName: status.symbolName)
          .foregroundStyle(.white)
          .background(Circle().fill(.timbreHighlight).frame(width: 40, height: 40))
      } else {
        Image(systemName: status.symbolName)
          .foregroundStyle(.timbreOnInverse)
          .background(Circle().fill(.timbreInverse).frame(width: 40, height: 40))
      }
    }
    .font(.body.weight(.semibold))
    .frame(width: 40, height: 40)
    .accessibilityHidden(true)
  }
}

private struct GenerationProgress: View {

  let progress: Double?

  var body: some View {
    VStack(alignment: .leading, spacing: Timbre.Spacing.xs) {
      if let progress {
        GeometryReader { proxy in
          ZStack(alignment: .leading) {
            Capsule().fill(.timbreHairline)
            Capsule()
              .fill(.timbreInverse)
              .frame(width: proxy.size.width * progress)
          }
        }
        .frame(height: 6)
        HStack {
          Text("Progress")
          Spacer()
          Text(progress, format: .percent.precision(.fractionLength(0)))
            .monospacedDigit()
        }
        .font(.caption)
        .foregroundStyle(.timbreSecondaryLabel)
      } else {
        HStack(spacing: Timbre.Spacing.xs) {
          ProgressView()
            .controlSize(.small)
          Text("Preparing voice…")
            .font(.caption)
            .foregroundStyle(.timbreSecondaryLabel)
        }
      }
    }
  }
}

/// Owns the state for the interactive Storybook page.
private struct InteractiveStatusCardPreview: View {

  @State private var status: TimbreStatusCard.Status = .generating(progress: 0.42)

  var body: some View {
    TimbreStatusCard(
      status: status,
      message: message,
      actionTitle: actionTitle,
      onAction: advance
    )
  }

  private var message: LocalizedStringResource {
    switch status {
    case .generating:
      return "Theo is reading chapter one of The Lighthouse."
    case .ready:
      return "Four minutes of narration are ready to play and share."
    case .failed:
      return "The script has characters Theo can’t pronounce. Edit it and try again."
    }
  }

  private var actionTitle: LocalizedStringResource {
    switch status {
    case .generating:
      return "Finish now"
    case .ready:
      return "Simulate an error"
    case .failed:
      return "Try again"
    }
  }

  private func advance() {
    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
      switch status {
      case .generating:
        status = .ready
      case .ready:
        status = .failed
      case .failed:
        status = .generating(progress: 0.42)
      }
    }
  }
}

#Preview("Status Card - Success") {
  TimbreStatusCard(
    status: .ready,
    message: "Four minutes of narration are ready to play and share."
  )
  .timbreCanvas()
}

#Preview("Status Card - Loading") {
  TimbreStatusCard(
    status: .generating(progress: 0.68),
    message: "Mira is reading the onboarding script."
  )
  .timbreCanvas()
}

#Preview("Status Card - Error") {
  TimbreStatusCard(
    status: .failed,
    message: "Your monthly character quota ran out before the last paragraph.",
    actionTitle: "Upgrade plan"
  )
  .timbreCanvas()
}

#Preview("Status Card - Long Content") {
  TimbreStatusCard(
    status: .failed,
    message: "Timbre could not finish generating chapter three because the script contains a passage longer than the per-request limit. Split the passage into shorter paragraphs and generate the chapter again.",
    actionTitle: "Edit script"
  )
  .timbreCanvas()
  .environment(\.dynamicTypeSize, .accessibility2)
}

#Preview("Status Card - Dark") {
  TimbreStatusCard(
    status: .ready,
    message: "Your audio is ready in dark appearance."
  )
  .timbreCanvas()
  .preferredColorScheme(.dark)
}

#Preview("Status Card - Interactive") {
  InteractiveStatusCardPreview()
    .timbreCanvas()
}
