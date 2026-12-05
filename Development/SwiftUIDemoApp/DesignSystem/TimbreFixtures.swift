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

/// A voice in the Timbre library. Fixture data for previews.
struct TimbreVoice: Identifiable, Hashable {

  let id: String
  let name: String
  let traits: [String]
  let language: String
  let extraLanguages: Int
  let useCase: String
  let palette: TimbreOrbPalette

  var title: String {
    "\(name) - \(traits.joined(separator: ", "))"
  }

  var details: String {
    let languages = extraLanguages > 0 ? "\(language) +\(extraLanguages)" : language
    return [languages, useCase, traits.last ?? ""].joined(separator: " · ")
  }

  static let mira = TimbreVoice(
    id: "mira",
    name: "Mira",
    traits: ["Professional", "Bright", "Warm"],
    language: "English",
    extraLanguages: 0,
    useCase: "Educational",
    palette: .ember
  )
  static let theo = TimbreVoice(
    id: "theo",
    name: "Theo",
    traits: ["Laid-Back", "Casual", "Resonant"],
    language: "English",
    extraLanguages: 4,
    useCase: "Conversational",
    palette: .lagoon
  )
  static let ines = TimbreVoice(
    id: "ines",
    name: "Ines",
    traits: ["Mature", "Reassuring", "Confident"],
    language: "English",
    extraLanguages: 5,
    useCase: "Entertainment",
    palette: .tide
  )
  static let kenji = TimbreVoice(
    id: "kenji",
    name: "Kenji",
    traits: ["Deep", "Measured", "Narrative"],
    language: "Japanese",
    extraLanguages: 2,
    useCase: "Audiobooks",
    palette: .amber
  )
  static let ada = TimbreVoice(
    id: "ada",
    name: "Ada",
    traits: ["Energetic", "Playful"],
    language: "English",
    extraLanguages: 1,
    useCase: "Social Media",
    palette: .moss
  )

  static let library: [TimbreVoice] = [.mira, .theo, .ines, .kenji, .ada]
}

/// A creation tool on the "New" screen.
struct TimbreTool: Identifiable, Hashable {

  let id: String
  let title: String
  let systemImage: String
  let artwork: [TimbreOrbPalette]
  var isNew = false

  static let all: [TimbreTool] = [
    TimbreTool(id: "speech", title: "Text to Speech", systemImage: "textformat", artwork: [.amber, .tide]),
    TimbreTool(id: "image", title: "Image", systemImage: "photo", artwork: [.ember, .moss, .tide]),
    TimbreTool(id: "video", title: "Video", systemImage: "play.rectangle", artwork: [.moss, .rose, .lagoon]),
    TimbreTool(id: "music", title: "Music", systemImage: "music.note", artwork: [.rose, .ember, .amber]),
    TimbreTool(id: "isolator", title: "Voice Isolator", systemImage: "person.wave.2", artwork: [.ember], isNew: true),
    TimbreTool(id: "changer", title: "Voice Changer", systemImage: "mic", artwork: [.tide, .amber], isNew: true),
  ]
}

/// A curated set of voices.
struct TimbreCollection: Identifiable, Hashable {

  let id: String
  let title: String
  let mark: String
  let palette: TimbreOrbPalette
  let tint: TimbreColor

  static func == (lhs: TimbreCollection, rhs: TimbreCollection) -> Bool {
    lhs.id == rhs.id
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(id)
  }

  static let all: [TimbreCollection] = [
    TimbreCollection(id: "studio", title: "Best voices for Studio v3", mark: "V3", palette: .amber, tint: .timbreSky),
    TimbreCollection(id: "stories", title: "Storytellers and narrators", mark: "Aa", palette: .ember, tint: .timbreBlush),
    TimbreCollection(id: "calm", title: "Calm voices for meditation", mark: "~", palette: .moss, tint: .timbreMint),
  ]
}
