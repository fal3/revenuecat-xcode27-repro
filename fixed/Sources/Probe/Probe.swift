import FluidAudio
import RevenueCat
import RevenueCatUI
import TelemetryClient

/// Touches each module so the linker and type checker exercise them.
public enum Probe {
    public static let revenueCatVersion = Purchases.frameworkVersion
}
