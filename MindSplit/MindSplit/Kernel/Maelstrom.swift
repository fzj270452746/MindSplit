import Foundation

final class Maelstrom {
    weak var delegate: MaelstromDelegate?

    private(set) var rune: Decree = .term
    private(set) var nextRune: Decree = .pigment
    private(set) var riddle: Enigma = Phantom.fabricate()
    private(set) var pattern: Pattern = .single
    private(set) var tally: Int = 0
    private(set) var chain: Int = 0
    private(set) var apexChain: Int = 0
    private(set) var embers: Int = 3
    private(set) var mode: Cadence = .classic
    private(set) var errors = ErrorLedger()

    private var round: Int = 0
    private var doubleProgress: Int = 0
    private let chrono = Chrono()

    var residueFraction: Float { chrono.fraction }

    func kindle(mode: Cadence) {
        self.mode = mode
        tally = 0; chain = 0; apexChain = 0; embers = 3; round = 0
        errors = ErrorLedger()
        rune = Decree.allCases.randomElement()!
        nextRune = differentRune(from: rune)
        if mode == .splitBrain {
            rune = .term
            nextRune = .pigment
        }
        riddle = Phantom.fabricate()
        pattern = nextPattern()
        doubleProgress = 0

        chrono.onExpire = { [weak self] in self?.timedOut() }
        chrono.rouse(duration: span())

        delegate?.riddleDidMorph(riddle)
        delegate?.runeDidAlter(rune)
        delegate?.nextRuneDidAlter(nextRune)
        delegate?.patternDidAlter(pattern, progress: doubleProgress, multiplier: Cipher.conflictMultiplier(for: riddle))
        delegate?.tallyDidChange(tally)
        delegate?.chainDidChange(chain)
        delegate?.embersDidChange(embers)
    }

    func invoke(choice: Tincture) {
        guard embers > 0 else { return }

        let activeRune = currentRuneForChoice()
        if Cipher.adjudicate(riddle: riddle, rune: activeRune, selection: choice) {
            if pattern.needsMultipleChoices && doubleProgress == 0 {
                doubleProgress = 1
                delegate?.patternDidAlter(pattern, progress: doubleProgress, multiplier: Cipher.conflictMultiplier(for: riddle))
                Nexus.tick()
                return
            }

            chain += 1
            apexChain = max(apexChain, chain)
            tally += 10 * chain * Cipher.conflictMultiplier(for: riddle)
            round += 1

            if round % switchSpan == 0 {
                if mode == .splitBrain {
                    rotateSplitRules()
                } else {
                    rune = nextRune
                    nextRune = differentRune(from: rune)
                }
                delegate?.runeDidAlter(rune)
                delegate?.nextRuneDidAlter(nextRune)
            }

            riddle = Phantom.fabricate()
            pattern = nextPattern()
            doubleProgress = 0
            chrono.douse()
            chrono.rouse(duration: span())

            delegate?.riddleDidMorph(riddle)
            delegate?.patternDidAlter(pattern, progress: doubleProgress, multiplier: Cipher.conflictMultiplier(for: riddle))
            delegate?.tallyDidChange(tally)
            delegate?.chainDidChange(chain)
            Nexus.tick()
        } else {
            errors.mark(activeRune)
            chain = 0
            embers -= 1
            doubleProgress = 0
            delegate?.chainDidChange(chain)
            delegate?.embersDidChange(embers)
            Nexus.zap()

            if embers <= 0 {
                sunder()
            } else {
                riddle = Phantom.fabricate()
                pattern = nextPattern()
                delegate?.riddleDidMorph(riddle)
                delegate?.patternDidAlter(pattern, progress: doubleProgress, multiplier: Cipher.conflictMultiplier(for: riddle))
            }
        }
    }

    func timedOut() {
        errors.mark(currentRuneForChoice())
        sunder()
    }

    private func sunder() {
        chrono.douse()
        delegate?.boutDidConclude(tally: tally, apexChain: apexChain, errors: errors)
    }

    private func currentRuneForChoice() -> Decree {
        switch pattern {
        case .single:
            return rune
        case .double(let first, let second):
            return doubleProgress == 0 ? first : second
        case .split(let left, let right, let side):
            return side == .left ? left : right
        }
    }

    private func nextPattern() -> Pattern {
        if mode == .splitBrain {
            return .split(left: rune, right: nextRune, side: Bool.random() ? .left : .right)
        }

        if round > 0 && round % 7 == 0 {
            return .double(first: rune, second: nextRune)
        }

        return .single
    }

    private func rotateSplitRules() {
        let pairings: [(Decree, Decree)] = [
            (.term, .pigment),
            (.backdrop, .sigilBond),
            (.term, .backdrop),
            (.pigment, .inversion)
        ]
        let current = "\(rune)-\(nextRune)"
        let options = pairings.filter { "\($0.0)-\($0.1)" != current }
        let next = options.randomElement() ?? (.term, .pigment)
        rune = next.0
        nextRune = next.1
    }

    private func differentRune(from current: Decree) -> Decree {
        var next: Decree
        repeat { next = Decree.allCases.randomElement()! } while next == current
        return next
    }

    private var switchSpan: Int {
        mode == .frenzy ? Int.random(in: 1...2) : Int.random(in: 3...5)
    }

    private func span() -> TimeInterval {
        let base: TimeInterval = mode == .frenzy ? 2.5 : 4.5
        let trim = Double(chain / 5) * 0.35
        return max(1.2, base - trim)
    }
}
