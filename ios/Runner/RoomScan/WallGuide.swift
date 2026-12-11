import UIKit

/// The live wall-colour count and the optional "look at these walls" step of
/// the RoomPlan scanners.
///
/// During the scan [coverageLabel] shows «Devor rangi: 3/7»: how many walls of
/// at least 0.8 m already have a photo ([WallCoverage]). When the user ends a
/// room while some walls have none, [run(_:)] does not end it at once: the
/// capture keeps going and a card asks to look at those walls for 2 seconds,
/// with an arrow toward the nearest one. The room ends when every wall has a
/// photo, when the user taps skip, or when they tap the end button again. The
/// user is never blocked.
///
/// Since 2026-12-11 the same card then asks for a floor photo and a ceiling
/// photo ([ScanGuideStep]): the floor/ceiling selector needs the phone 50°
/// down or up, which a user panning the walls almost never does, so scans
/// came back with no floor or ceiling finish.
@available(iOS 16.0, *)
final class WallGuide {
  let coverageLabel = PaddedLabel()
  private let card = UIView()
  private let titleLabel = UILabel()
  private let hintLabel = UILabel()
  private let countLabel = UILabel()
  private let skipButton = UIButton(type: .system)

  private let labels: RoomScanLabels
  private weak var recorder: WallFrameRecorder?
  private var refresh: Timer?
  private var pending: (() -> Void)?
  private(set) var isGuiding = false
  /// The guide has nothing left to ask and ends the room in a moment.
  private var finishing = false
  private var lastCoverage: WallCoverage?

  init(labels: RoomScanLabels) {
    self.labels = labels
  }

  /// Adds the count (below [below]) and the card (above [above]) to [view].
  func install(in view: UIView, below: UIView, above: UIView, recorder: WallFrameRecorder) {
    self.recorder = recorder
    recorder.onCoverage = { [weak self] in self?.coverageChanged($0) }

    coverageLabel.translatesAutoresizingMaskIntoConstraints = false
    coverageLabel.textColor = .white
    coverageLabel.font = .monospacedDigitSystemFont(ofSize: 14, weight: .semibold)
    coverageLabel.backgroundColor = UIColor.black.withAlphaComponent(0.45)
    coverageLabel.layer.cornerRadius = 13
    coverageLabel.layer.masksToBounds = true
    coverageLabel.isHidden = true
    view.addSubview(coverageLabel)

    card.translatesAutoresizingMaskIntoConstraints = false
    card.backgroundColor = UIColor.black.withAlphaComponent(0.75)
    card.layer.cornerRadius = 16
    card.isHidden = true
    view.addSubview(card)

    titleLabel.text = labels.guideTitle
    titleLabel.textColor = .white
    titleLabel.font = .systemFont(ofSize: 17, weight: .bold)
    titleLabel.numberOfLines = 2
    titleLabel.textAlignment = .center

    hintLabel.textColor = UIColor.systemYellow
    hintLabel.font = .systemFont(ofSize: 20, weight: .bold)
    hintLabel.numberOfLines = 2
    hintLabel.textAlignment = .center

    countLabel.textColor = UIColor.white.withAlphaComponent(0.85)
    countLabel.font = .monospacedDigitSystemFont(ofSize: 14, weight: .medium)
    countLabel.textAlignment = .center

    skipButton.setTitle(labels.guideSkip, for: .normal)
    skipButton.setTitleColor(.white, for: .normal)
    skipButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
    skipButton.layer.borderColor = UIColor.white.withAlphaComponent(0.6).cgColor
    skipButton.layer.borderWidth = 1
    skipButton.layer.cornerRadius = 20
    skipButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
    skipButton.addTarget(self, action: #selector(skipTapped), for: .touchUpInside)

    let stack = UIStackView(arrangedSubviews: [titleLabel, hintLabel, countLabel, skipButton])
    stack.axis = .vertical
    stack.alignment = .center
    stack.spacing = 10
    stack.translatesAutoresizingMaskIntoConstraints = false
    card.addSubview(stack)

    let guide = view.safeAreaLayoutGuide
    NSLayoutConstraint.activate([
      coverageLabel.centerXAnchor.constraint(equalTo: guide.centerXAnchor),
      coverageLabel.topAnchor.constraint(equalTo: below.bottomAnchor, constant: 6),
      coverageLabel.heightAnchor.constraint(equalToConstant: 26),

      card.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
      card.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20),
      card.bottomAnchor.constraint(equalTo: above.topAnchor, constant: -12),
      stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
      stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
      stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
      stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
      titleLabel.widthAnchor.constraint(equalTo: stack.widthAnchor),
      hintLabel.widthAnchor.constraint(equalTo: stack.widthAnchor),
      skipButton.heightAnchor.constraint(equalToConstant: 40),
    ])
  }

  /// Ends the room with [action], after the guide step when some walls still
  /// have no photo. Called again while guiding, runs [action] at once.
  func run(_ action: @escaping () -> Void) {
    if isGuiding {
      end()
      action()
      return
    }
    guard recorder?.guideStep != nil else {
      action()
      return
    }
    pending = action
    isGuiding = true
    card.isHidden = false
    updateCard()
    let t = Timer(timeInterval: 0.4, repeats: true) { [weak self] _ in self?.updateCard() }
    RunLoop.main.add(t, forMode: .common)
    refresh = t
  }

  /// Drops the guide step without running its action (cancel, background).
  func cancel() {
    end()
  }

  @objc private func skipTapped() {
    finishGuide()
  }

  private func finishGuide() {
    guard isGuiding else { return }
    let action = pending
    end()
    action?()
  }

  private func end() {
    isGuiding = false
    finishing = false
    pending = nil
    refresh?.invalidate()
    refresh = nil
    card.isHidden = true
  }

  private func coverageChanged(_ coverage: WallCoverage) {
    lastCoverage = coverage
    coverageLabel.isHidden = coverage.total == 0
    coverageLabel.text = format(coverage)
    guard isGuiding else { return }
    updateCard()
  }

  private func updateCard() {
    guard isGuiding, let recorder = recorder else { return }
    let coverage = lastCoverage ?? recorder.coverage
    countLabel.text = format(coverage)
    guard let step = recorder.guideStep else {
      hintLabel.text = "✓"
      if !finishing {
        // Let the user see the last photo counted, then end the room.
        finishing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in self?.finishGuide() }
      }
      return
    }
    switch step {
    case .floor:
      titleLabel.text = labels.guideFloorTitle
      hintLabel.text = labels.guideFloor
      countLabel.isHidden = true
      return
    case .ceiling:
      titleLabel.text = labels.guideCeilingTitle
      hintLabel.text = labels.guideCeiling
      countLabel.isHidden = true
      return
    case .walls:
      titleLabel.text = labels.guideTitle
      countLabel.isHidden = false
    }
    switch recorder.guide()?.hint ?? .ahead {
    case .left: hintLabel.text = labels.guideLeft
    case .right: hintLabel.text = labels.guideRight
    case .behind: hintLabel.text = labels.guideBehind
    case .ahead: hintLabel.text = labels.guideAhead
    }
  }

  private func format(_ c: WallCoverage) -> String {
    labels.coverage
      .replacingOccurrences(of: "{done}", with: "\(c.covered)")
      .replacingOccurrences(of: "{total}", with: "\(c.total)")
  }
}

/// A label with room around its text (the coverage pill).
final class PaddedLabel: UILabel {
  var insets = UIEdgeInsets(top: 4, left: 12, bottom: 4, right: 12)

  override func drawText(in rect: CGRect) {
    super.drawText(in: rect.inset(by: insets))
  }

  override var intrinsicContentSize: CGSize {
    let s = super.intrinsicContentSize
    return CGSize(width: s.width + insets.left + insets.right, height: s.height + insets.top + insets.bottom)
  }
}
