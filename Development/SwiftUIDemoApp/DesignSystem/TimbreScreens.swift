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

// Screens composed only from Timbre components. They show the system at work;
// each component's own states live in its file.

/// The sign-in screen.
struct TimbreWelcomeScreen: View {

  var body: some View {
    VStack(spacing: Timbre.Spacing.xl) {
      Spacer(minLength: Timbre.Spacing.xxl)

      Image(systemName: "waveform")
        .font(.system(size: 56, weight: .medium))
        .foregroundStyle(.timbreLabel)
        .frame(width: 128, height: 128)
        .background(
          .timbreElevated,
          in: RoundedRectangle(cornerRadius: 32, style: .continuous)
        )
        .timbreShadow()

      VStack(spacing: Timbre.Spacing.s) {
        Text("Timbre")
          .font(.timbreDisplay)
          .foregroundStyle(.timbreLabel)
        Text("Every voice, by design.")
          .font(.timbreTitle)
          .foregroundStyle(.timbreLabel)
        Text("Turn scripts into speech that sounds natural, expressive, and unmistakably yours.")
          .font(.timbreBody)
          .foregroundStyle(.timbreSecondaryLabel)
          .multilineTextAlignment(.center)
      }

      Spacer(minLength: Timbre.Spacing.xl)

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

      Button("New here? Create an account") {}
        .font(.timbreHeadline)
        .foregroundStyle(.timbreLabel)
        .buttonStyle(.plain)
        .padding(.vertical, Timbre.Spacing.xs)
    }
    .padding(.horizontal, Timbre.Spacing.xl)
    .padding(.bottom, Timbre.Spacing.m)
    .frame(maxWidth: 480)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.timbreBackground)
  }
}

/// The "New" screen that starts a project from a tool.
struct TimbreCreateScreen: View {

  @State private var tab = TimbreTabBar.Tab.home

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Timbre.Spacing.xl) {
        HStack(alignment: .center) {
          Text("New")
            .font(.timbreDisplay)
            .foregroundStyle(.timbreLabel)
          Spacer()
          TimbreAvatar(initial: "J")
        }

        VStack(alignment: .leading, spacing: Timbre.Spacing.s) {
          Text("Start from scratch")
            .font(.timbreSubheadline)
            .foregroundStyle(.timbreSecondaryLabel)
            .padding(.bottom, Timbre.Spacing.xxs)
          ForEach(TimbreTool.all) { tool in
            TimbreToolRow(tool: tool)
          }
        }
      }
      .padding(.horizontal, Timbre.Spacing.xl)
      .padding(.top, Timbre.Spacing.m)
      .frame(maxWidth: 560)
      .frame(maxWidth: .infinity)
    }
    .safeAreaInset(edge: .bottom) {
      TimbreTabBar(selection: $tab) {}
        .padding(.horizontal, Timbre.Spacing.xl)
        .padding(.bottom, Timbre.Spacing.xs)
        .frame(maxWidth: 560)
    }
    .background(.timbreBackground)
  }
}

/// The voice library.
struct TimbreVoicesScreen: View {

  @State private var query = ""

  private var voices: [TimbreVoice] {
    guard !query.isEmpty else {
      return TimbreVoice.library
    }
    return TimbreVoice.library.filter { $0.title.localizedCaseInsensitiveContains(query) }
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Timbre.Spacing.xxl) {
        VStack(alignment: .leading, spacing: Timbre.Spacing.m) {
          Button("Close", systemImage: "xmark") {}
            .buttonStyle(.timbreCircle(.elevated, diameter: 40))
          Text("Voices")
            .font(.timbreDisplay)
            .foregroundStyle(.timbreLabel)
          TimbreActionRow(title: "Add a new voice", subtitle: "Create or clone a voice in seconds") {}
        }
        .padding(.horizontal, Timbre.Spacing.xl)

        VStack(alignment: .leading, spacing: Timbre.Spacing.m) {
          TimbreSectionHeader(title: "Voice collections", subtitle: "Hand-picked for your projects")
            .padding(.horizontal, Timbre.Spacing.xl)
          ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Timbre.Spacing.s) {
              ForEach(TimbreCollection.all) { collection in
                TimbreCollectionCard(collection: collection)
                  .frame(width: 300)
              }
            }
            .padding(.horizontal, Timbre.Spacing.xl)
          }
        }

        VStack(alignment: .leading, spacing: Timbre.Spacing.l) {
          TimbreSectionHeader(title: "Default voices", subtitle: "Ready to use in every project")
          ForEach(voices) { voice in
            TimbreVoiceRow(voice: voice)
          }
        }
        .padding(.horizontal, Timbre.Spacing.xl)
      }
      .padding(.top, Timbre.Spacing.m)
    }
    .safeAreaInset(edge: .bottom) {
      TimbreSearchField(text: $query)
        .padding(.horizontal, Timbre.Spacing.xl)
        .padding(.bottom, Timbre.Spacing.xs)
    }
    .background(.timbreBackground)
  }
}

/// A single voice with its player and actions supplied by the host.
struct TimbreVoiceDetail<Actions: View>: View {

  let voice: TimbreVoice
  let actions: Actions

  @State private var isPlaying = false

  init(voice: TimbreVoice, @ViewBuilder actions: () -> Actions) {
    self.voice = voice
    self.actions = actions()
  }

  var body: some View {
    ScrollView {
      VStack(spacing: Timbre.Spacing.xl) {
        TimbreOrb(palette: voice.palette)
          .frame(width: 160, height: 160)
          .padding(.top, Timbre.Spacing.l)

        VStack(spacing: Timbre.Spacing.xs) {
          Text(voice.name)
            .font(.timbreDisplay)
            .foregroundStyle(.timbreLabel)
          Text(voice.details)
            .font(.timbreSubheadline)
            .foregroundStyle(.timbreSecondaryLabel)
            .multilineTextAlignment(.center)
        }

        HStack(spacing: Timbre.Spacing.xs) {
          ForEach(voice.traits, id: \.self) { trait in
            Text(trait)
              .font(.timbreSubheadline)
              .foregroundStyle(.timbreLabel)
              .padding(.horizontal, Timbre.Spacing.s)
              .padding(.vertical, Timbre.Spacing.xs)
              .background(.timbreSurface, in: Capsule())
          }
        }

        TimbreMiniPlayer(
          voice: voice,
          title: "Sample — Welcome",
          isPlaying: $isPlaying,
          progress: 0.25
        )

        actions
      }
      .padding(.horizontal, Timbre.Spacing.xl)
      .padding(.bottom, Timbre.Spacing.xl)
      .frame(maxWidth: 520)
      .frame(maxWidth: .infinity)
    }
    .background {
      ZStack(alignment: .top) {
        Rectangle().fill(.timbreBackground)
        LinearGradient(
          colors: [voice.palette.colors[0].opacity(0.35), .clear],
          startPoint: .top,
          endPoint: .bottom
        )
        .frame(height: 360)
      }
      .ignoresSafeArea()
    }
  }
}

extension TimbreVoiceDetail where Actions == EmptyView {

  init(voice: TimbreVoice) {
    self.init(voice: voice) { EmptyView() }
  }
}

#Preview("Screen - Welcome") {
  TimbreWelcomeScreen()
}

#Preview("Screen - Create") {
  TimbreCreateScreen()
}

#Preview("Screen - Voices") {
  TimbreVoicesScreen()
}

#Preview("Screen - Voice Detail") {
  TimbreVoiceDetail(voice: .kenji) {
    Button("Use this voice") {}
      .buttonStyle(.timbre(.primary))
      .controlSize(.large)
  }
}
