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

/// The floating tab bar: a pill of destinations beside a separate create button.
struct TimbreTabBar: View {

  enum Tab: String, CaseIterable, Identifiable {
    case home = "Home"
    case creator = "Creator"
    case explore = "Explore"
    case templates = "Templates"

    var id: Self { self }

    var systemImage: String {
      switch self {
      case .home:
        return "house.fill"
      case .creator:
        return "sparkles"
      case .explore:
        return "square.grid.2x2.fill"
      case .templates:
        return "rectangle.stack.fill"
      }
    }
  }

  @Binding var selection: Tab
  let onCreate: () -> Void

  var body: some View {
    HStack(spacing: Timbre.Spacing.s) {
      HStack(spacing: 0) {
        ForEach(Tab.allCases) { tab in
          Button {
            selection = tab
          } label: {
            VStack(spacing: Timbre.Spacing.xxs) {
              Image(systemName: tab.systemImage)
                .font(.title3)
                .frame(height: 24)
              Text(tab.rawValue)
                .font(.timbreCaption)
            }
            .foregroundStyle(selection == tab ? TimbreColor.timbreLabel : .timbreSecondaryLabel)
            .frame(maxWidth: .infinity, minHeight: 60)
            .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .accessibilityAddTraits(selection == tab ? .isSelected : [])
        }
      }
      .padding(.horizontal, Timbre.Spacing.xs)
      .background(.timbreElevated, in: Capsule())
      .timbreShadow()

      Button("Create", systemImage: "plus", action: onCreate)
        .buttonStyle(.timbreCircle(.elevated, diameter: 60))
    }
  }
}

/// A floating search pill.
struct TimbreSearchField: View {

  @Binding var text: String
  var prompt = "Search"

  var body: some View {
    HStack(spacing: Timbre.Spacing.s) {
      Image(systemName: "magnifyingglass")
        .foregroundStyle(.timbreSecondaryLabel)
      TextField(prompt, text: $text)
        .textFieldStyle(.plain)
        .foregroundStyle(.timbreLabel)
      if !text.isEmpty {
        Button("Clear", systemImage: "xmark.circle.fill") {
          text = ""
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.plain)
        .foregroundStyle(.timbreSecondaryLabel)
      }
    }
    .font(.timbreBody)
    .padding(.horizontal, Timbre.Spacing.l)
    .frame(height: 52)
    .background(.timbreElevated, in: Capsule())
    .timbreShadow()
  }
}

private struct TabBarPreview: View {

  @State private var selection = TimbreTabBar.Tab.home

  var body: some View {
    VStack(spacing: Timbre.Spacing.xl) {
      Text("Selected: \(selection.rawValue)")
        .font(.timbreSubheadline)
        .foregroundStyle(.timbreSecondaryLabel)
      TimbreTabBar(selection: $selection) {}
    }
  }
}

private struct SearchFieldPreview: View {

  @State private var empty = ""
  @State private var filled = "Warm narrator"

  var body: some View {
    VStack(spacing: Timbre.Spacing.l) {
      TimbreSearchField(text: $empty)
      TimbreSearchField(text: $filled)
    }
  }
}

#Preview("Tab Bar") {
  TabBarPreview()
    .padding(.top, Timbre.Spacing.xxl)
    .timbreCanvas()
}

#Preview("Search Field") {
  SearchFieldPreview()
    .padding(.vertical, Timbre.Spacing.m)
    .timbreCanvas()
}
