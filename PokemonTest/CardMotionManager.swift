import Combine
import CoreMotion
import SwiftUI

/// Converts device attitude into a gently smoothed card tilt.
@MainActor
final class CardMotionManager: ObservableObject {
    @Published private(set) var pitchDegrees: Double = 0
    @Published private(set) var rollDegrees: Double = 0

    private let motionManager = CMMotionManager()
    private var neutralPitch: Double?
    private var neutralRoll: Double?

    private let maximumTilt: Double = 18
    private let smoothing: Double = 0.16

    var isMoving: Bool {
        abs(pitchDegrees) > 0.25 || abs(rollDegrees) > 0.25
    }

    var pointer: CGPoint {
        CGPoint(
            x: min(max(0.5 + rollDegrees / (maximumTilt * 2), 0), 1),
            y: min(max(0.5 + pitchDegrees / (maximumTilt * 2), 0), 1)
        )
    }

    func start() {
        guard !motionManager.isDeviceMotionActive,
              motionManager.isDeviceMotionAvailable else { return }

        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let self, let attitude = data?.attitude else { return }

            if self.neutralPitch == nil || self.neutralRoll == nil {
                self.neutralPitch = attitude.pitch
                self.neutralRoll = attitude.roll
            }

            let rawPitch = (attitude.pitch - (self.neutralPitch ?? 0)) * 180 / .pi
            let rawRoll = (attitude.roll - (self.neutralRoll ?? 0)) * 180 / .pi

            let targetPitch = min(max(rawPitch * 1.35, -self.maximumTilt), self.maximumTilt)
            let targetRoll = min(max(rawRoll * 1.35, -self.maximumTilt), self.maximumTilt)

            self.pitchDegrees += (targetPitch - self.pitchDegrees) * self.smoothing
            self.rollDegrees += (targetRoll - self.rollDegrees) * self.smoothing
        }
    }

    func stop() {
        motionManager.stopDeviceMotionUpdates()
    }
}
