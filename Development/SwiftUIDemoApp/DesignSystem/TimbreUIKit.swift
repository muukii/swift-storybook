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

#if canImport(UIKit)
import SwiftUI
import UIKit

// Timbre drawn with UIKit, to cover UIView and UIViewController previews and to
// show that UIKit resolves the same tokens under a light/dark switch.

/// A voice row built from UIKit views. It matches ``TimbreVoiceRow``.
final class TimbreVoiceRowView: UIView {

  init(voice: TimbreVoice) {
    super.init(frame: .zero)
    backgroundColor = TimbreColor.timbreSurface.uiColor
    layer.cornerRadius = Timbre.Radius.row
    layer.cornerCurve = .continuous

    let orb = TimbreOrbView(palette: voice.palette)
    let labels = UIStackView(arrangedSubviews: [
      UILabel.timbreLabel(voice.title, style: .body, weight: .medium, color: .timbreLabel),
      UILabel.timbreLabel(voice.details, style: .subheadline, color: .timbreSecondaryLabel),
    ])
    labels.axis = .vertical
    labels.spacing = Timbre.Spacing.xxs

    let row = UIStackView(arrangedSubviews: [orb, labels])
    row.alignment = .center
    row.spacing = Timbre.Spacing.m
    row.translatesAutoresizingMaskIntoConstraints = false
    addSubview(row)

    let inset = Timbre.Spacing.m
    NSLayoutConstraint.activate([
      orb.widthAnchor.constraint(equalToConstant: 48),
      orb.heightAnchor.constraint(equalToConstant: 48),
      row.topAnchor.constraint(equalTo: topAnchor, constant: inset),
      row.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -inset),
      row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: inset),
      row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -inset),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
}

/// Generation history as a UIKit list sized by its content.
@MainActor
private func historyView() -> UIView {
  let chapters = ["The Lighthouse", "Low Tide", "A Letter from Inland", "The Keeper’s Log", "Fog Signal"]

  let stack = UIStackView()
  stack.axis = .vertical
  stack.spacing = Timbre.Spacing.s

  let heading = UILabel.timbreLabel("History", style: .largeTitle, weight: .medium, color: .timbreLabel)
  stack.addArrangedSubview(heading)
  stack.setCustomSpacing(Timbre.Spacing.l, after: heading)

  for (index, chapter) in chapters.enumerated() {
    let voice = TimbreVoice.library[index % TimbreVoice.library.count]
    stack.addArrangedSubview(
      historyRow(
        title: "Chapter \(index + 1) — \(chapter)",
        subtitle: "\(voice.name) · \(3 + index % 4):\(String(format: "%02d", (index * 17) % 60))",
        palette: voice.palette
      )
    )
  }

  return paddedContainer(for: stack)
}

@MainActor
private func historyRow(title: String, subtitle: String, palette: TimbreOrbPalette) -> UIView {
  let orb = TimbreOrbView(palette: palette)
  let labels = UIStackView(arrangedSubviews: [
    UILabel.timbreLabel(title, style: .body, weight: .medium, color: .timbreLabel),
    UILabel.timbreLabel(subtitle, style: .subheadline, color: .timbreSecondaryLabel),
  ])
  labels.axis = .vertical
  labels.spacing = Timbre.Spacing.xxs

  let play = UIImageView(
    image: UIImage(systemName: "play.fill")?
      .withConfiguration(UIImage.SymbolConfiguration(textStyle: .subheadline))
  )
  play.tintColor = TimbreColor.timbreOnInverse.uiColor
  play.backgroundColor = TimbreColor.timbreInverse.uiColor
  play.contentMode = .center
  play.layer.cornerRadius = 18

  let row = UIStackView(arrangedSubviews: [orb, labels, play])
  row.alignment = .center
  row.spacing = Timbre.Spacing.m
  row.translatesAutoresizingMaskIntoConstraints = false

  let card = UIView()
  card.backgroundColor = TimbreColor.timbreSurface.uiColor
  card.layer.cornerRadius = Timbre.Radius.row
  card.layer.cornerCurve = .continuous
  card.addSubview(row)

  NSLayoutConstraint.activate([
    orb.widthAnchor.constraint(equalToConstant: 48),
    orb.heightAnchor.constraint(equalToConstant: 48),
    play.widthAnchor.constraint(equalToConstant: 36),
    play.heightAnchor.constraint(equalToConstant: 36),
    row.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
    row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),
    row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
    row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Timbre.Spacing.m),
  ])
  return card
}

/// Playback settings as a UIKit view controller.
private final class TimbreSettingsViewController: UIViewController {

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = TimbreColor.timbreBackground.uiColor

    let stack = UIStackView(arrangedSubviews: [
      UILabel.timbreLabel("Settings", style: .largeTitle, weight: .medium, color: .timbreLabel),
      settingRow(title: "Stream in high quality", subtitle: "Uses more data on cellular", isOn: true),
      settingRow(title: "Download for offline", subtitle: "Keep generated audio on this iPhone", isOn: false),
      settingRow(title: "Auto-play next chapter", subtitle: "Continue when a chapter ends", isOn: true),
    ])
    stack.axis = .vertical
    stack.spacing = Timbre.Spacing.s
    stack.setCustomSpacing(Timbre.Spacing.l, after: stack.arrangedSubviews[0])
    stack.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(stack)

    let margin = Timbre.Spacing.xl
    NSLayoutConstraint.activate([
      stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: margin),
      stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
      stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
    ])
  }

  private func settingRow(title: String, subtitle: String, isOn: Bool) -> UIView {
    let labels = UIStackView(arrangedSubviews: [
      UILabel.timbreLabel(title, style: .body, weight: .medium, color: .timbreLabel),
      UILabel.timbreLabel(subtitle, style: .subheadline, color: .timbreSecondaryLabel),
    ])
    labels.axis = .vertical
    labels.spacing = 2

    let toggle = UISwitch()
    toggle.isOn = isOn
    toggle.onTintColor = TimbreColor.timbreInverse.uiColor

    let row = UIStackView(arrangedSubviews: [labels, toggle])
    row.alignment = .center
    row.spacing = Timbre.Spacing.s
    row.translatesAutoresizingMaskIntoConstraints = false

    let card = UIView()
    card.backgroundColor = TimbreColor.timbreSurface.uiColor
    card.layer.cornerRadius = Timbre.Radius.row
    card.layer.cornerCurve = .continuous
    card.addSubview(row)

    NSLayoutConstraint.activate([
      row.topAnchor.constraint(equalTo: card.topAnchor, constant: Timbre.Spacing.m),
      row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -Timbre.Spacing.m),
      row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Timbre.Spacing.l),
      row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Timbre.Spacing.l),
    ])
    return card
  }
}

/// Wraps content with Timbre margins. The container takes its height from the
/// content, so Storybook can size the page without a fixed frame.
@MainActor
private func paddedContainer(for content: UIView) -> UIView {
  let root = UIView()
  root.backgroundColor = TimbreColor.timbreBackground.uiColor
  content.translatesAutoresizingMaskIntoConstraints = false
  root.addSubview(content)

  let margin = Timbre.Spacing.xl
  NSLayoutConstraint.activate([
    content.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: margin),
    content.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -margin),
    content.topAnchor.constraint(equalTo: root.topAnchor, constant: margin),
    content.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -margin),
  ])
  return root
}

private extension UILabel {

  static func timbreLabel(
    _ text: String,
    style: UIFont.TextStyle,
    weight: UIFont.Weight = .regular,
    color: TimbreColor
  ) -> UILabel {
    let label = UILabel()
    label.text = text
    let size = UIFont.preferredFont(forTextStyle: style).pointSize
    label.font = UIFontMetrics(forTextStyle: style)
      .scaledFont(for: .systemFont(ofSize: size, weight: weight))
    label.adjustsFontForContentSizeCategory = true
    label.textColor = color.uiColor
    label.numberOfLines = 0
    return label
  }
}

#Preview("UIKit - Voice Row") {
  let root = UIView()
  root.backgroundColor = TimbreColor.timbreBackground.uiColor
  let row = TimbreVoiceRowView(voice: .theo)
  row.translatesAutoresizingMaskIntoConstraints = false
  root.addSubview(row)
  NSLayoutConstraint.activate([
    row.topAnchor.constraint(equalTo: root.topAnchor, constant: Timbre.Spacing.xl),
    row.bottomAnchor.constraint(lessThanOrEqualTo: root.bottomAnchor, constant: -Timbre.Spacing.xl),
    row.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: Timbre.Spacing.xl),
    row.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -Timbre.Spacing.xl),
  ])
  return root
}

#Preview("UIKit - History") {
  historyView()
}

#Preview("UIKit - Settings Controller") {
  TimbreSettingsViewController()
}
#endif
