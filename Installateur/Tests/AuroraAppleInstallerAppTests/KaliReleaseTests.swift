#if AURORA_KALI_RELEASE
  import AuroraAppleInstallerTrustCore
  import AppKit
  import AuroraInstallerUXCore
  import CryptoKit
  import XCTest
  @testable import AuroraAppleInstallerApp

  final class KaliReleaseTests: XCTestCase {
    func testSealedDeliveryMatchesItsCatalog() throws {
      let root = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)
      defer { try? FileManager.default.removeItem(at: root) }
      XCTAssertNil(try DualBPreflight.sealedDelivery(root))
      let artifacts = root.appendingPathComponent("Artifacts")
      let release = root.appendingPathComponent("Release")
      for folder in [artifacts, release] {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      }
      var model: [String: Any] = ["status": "enabled"]
      for role in ["metadata", "payload"] {
        let data = Data(role.utf8)
        try data.write(to: artifacts.appendingPathComponent(role))
        model[role + "Digest"] =
          "sha256:" + SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        model[role + "Artifact"] = ["fileName": role, "sizeBytes": data.count] as [String: Any]
      }
      let catalog: [String: Any] = ["models": [model]]
      try JSONSerialization.data(withJSONObject: catalog)
        .write(to: release.appendingPathComponent("catalog.json"))
      XCTAssertNotNil(try DualBPreflight.sealedDelivery(root))
      try Data("altéré".utf8).write(to: artifacts.appendingPathComponent("payload"))
      XCTAssertThrowsError(try DualBPreflight.sealedDelivery(root))
    }

    func testBrandAndPreviewImagesAreBundled() throws {
      let resources = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Resources")
      for name in [
        "DualB-Marque", "Dragon-Kali", "Apercu-kali-minimal", "Apercu-kali-xfce",
        "Apercu-kali-gnome",
      ] {
        XCTAssertNotNil(
          NSImage(contentsOf: resources.appendingPathComponent(name + ".png")), name)
      }
    }

    @MainActor
    func testNormalLaunchAndProfiles() throws {
      let flavour = InstallerFlavour.current
      XCTAssertEqual(flavour.productName, "DualB-Installer")
      XCTAssertFalse(flavour.allowsDeveloperMode)
      let offered = flavour.offered(from: DeveloperMode.distributions(isOn: false))
      XCTAssertEqual(offered.map(\.id), ["kali"])
      let target = try XCTUnwrap(offered.first)
      XCTAssertEqual(AuroraInstallationSelection(target).profileID, "kali-minimal")
      for id in ["kali-minimal", "kali-xfce", "kali-gnome", "kali-kde"] {
        let launch = try InstallerLaunchSelection(
          arguments: ["--profile", id], allowsSelection: true, offered: offered
        ) { _ in }
        let selected = try XCTUnwrap(launch.profile)
        XCTAssertEqual(selected.profileID, id)
        XCTAssertThrowsError(
          try LiveInstallerEnvironment.releaseConfiguration(for: selected, resources: nil))
      }
    }
  }
#endif
