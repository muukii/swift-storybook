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

// Screens with navigation, input, and safe-area layout. The navigation screens
// use the stack Storybook pushes them onto: a NavigationStack nested inside
// another one is popped by SwiftUI.

/// The voice library. It pushes details onto the enclosing navigation stack.
struct TimbreVoiceLibraryScreen: View {

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Timbre.Spacing.l) {
        ForEach(TimbreVoice.library) { voice in
          NavigationLink {
            VoiceLibraryDetail(voice: voice)
          } label: {
            TimbreVoiceRow(voice: voice)
          }
          .buttonStyle(.plain)
        }
      }
      .padding(Timbre.Spacing.xl)
    }
    .background(.timbreBackground)
    .navigationTitle("Voice Library")
    .toolbar {
      Button("Add voice", systemImage: "plus") {}
    }
    .tint(TimbreColor.timbreLabel)
  }
}

/// A pushed voice detail whose actions present a sheet and an alert.
private struct VoiceLibraryDetail: View {

  let voice: TimbreVoice

  @State private var isSharing = false
  @State private var isConfirmingRemoval = false

  var body: some View {
    TimbreVoiceDetail(voice: voice) {
      VStack(spacing: Timbre.Spacing.s) {
        Button("Use this voice") {}
          .buttonStyle(.timbre(.primary))
        Button("Remove from library", systemImage: "trash") {
          isConfirmingRemoval = true
        }
        .buttonStyle(.timbre(.outline))
      }
      .controlSize(.large)
    }
    #if os(iOS)
    .navigationBarTitleDisplayMode(.inline)
    #endif
    .toolbar {
      Button("Share", systemImage: "square.and.arrow.up") {
        isSharing = true
      }
    }
    .sheet(isPresented: $isSharing) {
      ShareVoiceSheet(voice: voice)
    }
    .alert("Remove \(voice.name)?", isPresented: $isConfirmingRemoval) {
      Button("Remove", role: .destructive) {}
      Button("Cancel", role: .cancel) {}
    } message: {
      Text("Projects that use this voice keep their generated audio.")
    }
  }
}

/// A sheet that can present itself again, to check stacked presentations.
private struct ShareVoiceSheet: View {

  let voice: TimbreVoice

  @State private var isInviting = false

  var body: some View {
    VStack(alignment: .leading, spacing: Timbre.Spacing.l) {
      VStack(alignment: .leading, spacing: Timbre.Spacing.xxs) {
        Text("Share voice")
          .font(.timbreTitle)
          .foregroundStyle(.timbreLabel)
        Text("People you invite can use \(voice.name) in their projects.")
          .font(.timbreBody)
          .foregroundStyle(.timbreSecondaryLabel)
      }
      TimbreVoiceRow(voice: voice)
        .padding(Timbre.Spacing.m)
        .background(
          .timbreSurface,
          in: RoundedRectangle(cornerRadius: Timbre.Radius.row, style: .continuous)
        )
      Button("Invite another person", systemImage: "person.badge.plus") {
        isInviting = true
      }
      .buttonStyle(.timbre(.primary))
      .controlSize(.large)
      Spacer(minLength: 0)
    }
    .padding(Timbre.Spacing.xl)
    .background(.timbreBackground)
    .presentationDetents([.medium, .large])
    .sheet(isPresented: $isInviting) {
      ShareVoiceSheet(voice: voice)
    }
  }
}

/// A form with text input that also opens a sheet with its own input.
struct TimbreNewProjectScreen: View {

  @State private var name = ""
  @State private var note = ""
  @State private var isEditingNote = false

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Timbre.Spacing.xl) {
        VStack(alignment: .leading, spacing: Timbre.Spacing.xs) {
          Text("Project name")
            .font(.timbreSubheadline)
            .foregroundStyle(.timbreSecondaryLabel)
          TextField("Untitled project", text: $name)
            .textFieldStyle(.plain)
            .font(.timbreBody)
            .padding(.horizontal, Timbre.Spacing.l)
            .frame(height: 52)
            .background(.timbreSurface, in: Capsule())
            .accessibilityIdentifier("storybook.shake.input")
          Text("Entered: \(name)")
            .font(.timbreSubheadline)
            .foregroundStyle(.timbreSecondaryLabel)
            .padding(.horizontal, Timbre.Spacing.l)
            .accessibilityIdentifier("storybook.shake.enteredText")
        }

        VStack(alignment: .leading, spacing: Timbre.Spacing.s) {
          Text("Voice")
            .font(.timbreSubheadline)
            .foregroundStyle(.timbreSecondaryLabel)
          TimbreVoiceRow(voice: .mira)
            .padding(Timbre.Spacing.m)
            .background(
              .timbreSurface,
              in: RoundedRectangle(cornerRadius: Timbre.Radius.row, style: .continuous)
            )
        }

        Button("Add a script note", systemImage: "note.text.badge.plus") {
          isEditingNote = true
        }
        .buttonStyle(.timbre(.secondary))
        .accessibilityIdentifier("storybook.shake.openSheet")
      }
      .padding(Timbre.Spacing.xl)
    }
    .background(.timbreBackground)
    .navigationTitle("New Project")
    .toolbar {
      Button("Save") {}
    }
    .sheet(isPresented: $isEditingNote) {
      VStack(alignment: .leading, spacing: Timbre.Spacing.l) {
        Text("Script note")
          .font(.timbreTitle)
          .foregroundStyle(.timbreLabel)
        TextField("Pronounce “Timbre” as TAM-ber", text: $note, axis: .vertical)
          .textFieldStyle(.plain)
          .lineLimit(3...6)
          .font(.timbreBody)
          .padding(Timbre.Spacing.m)
          .background(
            .timbreSurface,
            in: RoundedRectangle(cornerRadius: Timbre.Radius.row, style: .continuous)
          )
          .accessibilityIdentifier("storybook.shake.sheetInput")
        Button("Close note") {
          isEditingNote = false
        }
        .buttonStyle(.timbre(.primary))
        .accessibilityIdentifier("storybook.shake.closeSheet")
        Spacer(minLength: 0)
      }
      .padding(Timbre.Spacing.xl)
      .background(.timbreBackground)
      .presentationDetents([.medium, .large])
    }
    .tint(TimbreColor.timbreLabel)
  }
}

/// A full-bleed player: the tint reaches every display edge while the header
/// and transport controls stay inside the safe area.
struct TimbreNowPlayingScreen: View {

  let voice: TimbreVoice

  @State private var isPlaying = true

  var body: some View {
    VStack(spacing: Timbre.Spacing.xl) {
      HStack {
        Button("Close", systemImage: "chevron.down") {}
          .buttonStyle(.timbreCircle(.elevated, diameter: 40))
        Spacer()
        Text("Now Playing")
          .font(.timbreHeadline)
          .foregroundStyle(.timbreLabel)
        Spacer()
        Button("More", systemImage: "ellipsis") {}
          .buttonStyle(.timbreCircle(.elevated, diameter: 40))
      }
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier("storybook.safeArea.top")

      Spacer(minLength: 0)

      TimbreOrb(palette: voice.palette)
        .frame(width: 240, height: 240)
        .shadow(color: voice.palette.colors[0].opacity(0.4), radius: 40, y: 20)

      VStack(spacing: Timbre.Spacing.xs) {
        Text("Chapter 1 — The Lighthouse")
          .font(.timbreTitle)
          .foregroundStyle(.timbreLabel)
        Text(voice.name)
          .font(.timbreSubheadline)
          .foregroundStyle(.timbreSecondaryLabel)
      }
      .multilineTextAlignment(.center)

      Spacer(minLength: 0)

      VStack(spacing: Timbre.Spacing.l) {
        TimbreWaveform(levels: TimbreWaveform.speech(count: 48), progress: 0.38)
          .frame(height: 40)
        HStack(spacing: Timbre.Spacing.xxl) {
          Button("Back 15 seconds", systemImage: "gobackward.15") {}
            .buttonStyle(.timbreCircle(.elevated, diameter: 52))
          Button(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill") {
            isPlaying.toggle()
          }
          .buttonStyle(.timbreCircle(.filled, diameter: 72))
          .contentTransition(.symbolEffect(.replace))
          Button("Forward 15 seconds", systemImage: "goforward.15") {}
            .buttonStyle(.timbreCircle(.elevated, diameter: 52))
        }
      }
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier("storybook.safeArea.bottom")
    }
    .padding(.horizontal, Timbre.Spacing.xl)
    .padding(.vertical, Timbre.Spacing.m)
    .frame(maxWidth: 520)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background {
      ZStack {
        Rectangle().fill(.timbreBackground)
        LinearGradient(
          colors: [voice.palette.colors[0].opacity(0.55), voice.palette.colors[2].opacity(0.25), .clear],
          startPoint: .top,
          endPoint: .bottom
        )
      }
      .ignoresSafeArea()
    }
  }
}

#Preview("Screen - Voice Library") {
  TimbreVoiceLibraryScreen()
}

#Preview("Screen - New Project") {
  TimbreNewProjectScreen()
}

#Preview("Screen - Now Playing") {
  TimbreNowPlayingScreen(voice: .kenji)
}
