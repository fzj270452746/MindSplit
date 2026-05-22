import Foundation

final class Chrono {
    private var emitter: Timer?
    private var remaining: TimeInterval = 0
    private var duration: TimeInterval = 0

    var onExpire: (() -> Void)?

    var fraction: Float {
        guard duration > 0 else { return 0 }
        return Float(max(0, remaining) / duration)
    }

    func rouse(duration: TimeInterval) {
        douse()
        self.duration = duration
        remaining = duration
        emitter = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.remaining -= 0.05
            if self.remaining <= 0 {
                self.douse()
                self.onExpire?()
            }
        }
    }

    func douse() {
        emitter?.invalidate()
        emitter = nil
    }
}
