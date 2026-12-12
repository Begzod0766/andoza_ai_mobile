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
/// photo ([ScanGuideStep]): a user panning the walls almost never tilts the
/// phone that far, so scans came back with no floor or ceiling finish. A ring
/// fills while the phone is held toward the surface ([SurfaceHold]); at 2 s
/// the photo is taken and the card moves on, so the step always ends.
@available(iOS 16.0, *)
final class WallGuide {
  let coverageLabel = PaddedLabel()
  private let card = UIView()
  private let titleLabel = UILabel()
  private let hintLabel = UILabel()
  private let countLabel = UILabel()
  private let ring = ProgressRing()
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
    recorder.onSurfaceHold = { [weak self] in self?.ring.progress = CGFloat($0) }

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

    ring.isHidden = true
    let stack = UIStackView(arrangedSubviews: [titleLabel, hintLabel, ring, countLabel, skipButton])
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
      ring.widthAnchor.constraint(equalToConstant: 56),
      ring.heightAnchor.constraint(equalToConstant: 56),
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
    recorder?.guideActive = true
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
    recorder?.guideActive = false
    ring.isHidden = true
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
      ring.isHidden = true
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
      ring.isHidden = false
      return
    case .ceiling:
      titleLabel.text = labels.guideCeilingTitle
      hintLabel.text = labels.guideCeiling
      countLabel.isHidden = true
      ring.isHidden = false
      return
    case .walls:
      titleLabel.text = labels.guideTitle
      countLabel.isHidden = false
      ring.isHidden = true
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

/// The 2-second hold of the floor/ceiling step: a white track that fills in
/// yellow, like the hint above it.
final class ProgressRing: UIView {
  private let track = CAShapeLayer()
  private let fill = CAShapeLayer()

  var progress: CGFloat = 0 {
    didSet { fill.strokeEnd = max(0, min(1, progress)) }
  }

  override init(frame: CGRect) {
    super.init(frame: frame)
    for (layer, color) in [(track, UIColor.white.withAlphaComponent(0.25)), (fill, UIColor.systemYellow)] {
      layer.fillColor = UIColor.clear.cgColor
      layer.strokeColor = color.cgColor
      layer.lineWidth = 6
      layer.lineCap = .round
      self.layer.addSublayer(layer)
    }
    fill.strokeEnd = 0
    isAccessibilityElement = false
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

  override func layoutSubviews() {
    super.layoutSubviews()
    let inset = bounds.insetBy(dx: 3, dy: 3)
    let path = UIBezierPath(
      arcCenter: CGPoint(x: inset.midX, y: inset.midY), radius: min(inset.width, inset.height) / 2,
      startAngle: -.pi / 2, endAngle: 1.5 * .pi, clockwise: true)
    track.path = path.cgPath
    fill.path = path.cgPath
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

/// RoomPlan's `RoomCaptureView` writes its own coaching lines («Move closer to
/// the wall»…) in the iPhone's system language, which RoomPlan offers no way
/// to change or turn off; our hint label already says the same instruction in
/// the app's language. With a Russian iPhone and the app in Uzbek the owner saw
/// both languages at once (2026-12-11), so the scanners hide Apple's text:
/// every `UILabel` inside the capture view, and views whose class names it as
/// coaching or instruction text. Best effort — Apple's private views can
/// change; nothing else of the capture view is touched.
enum AppleCoachingText {
  /// Hides that text under [root]; returns how many views it hid.
  @discardableResult
  static func hide(in root: UIView) -> Int {
    var hidden = 0
    for v in root.subviews {
      let name = String(describing: type(of: v)).lowercased()
      if v is UILabel || v is UITextView || name.contains("coaching") || name.contains("instruction") {
        if !v.isHidden {
          v.isHidden = true
          hidden += 1
        }
      } else {
        hidden += hide(in: v)
      }
    }
    return hidden
  }
}
