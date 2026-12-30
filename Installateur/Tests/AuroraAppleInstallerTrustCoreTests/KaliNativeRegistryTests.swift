import XCTest

@testable import AuroraAppleInstallerTrustCore

final class KaliNativeRegistryTests: XCTestCase {
  func testKaliRegistryMatchesBuild() {
    let kali = AuroraDistribution(id: "kali")

    #if AURORA_KALI_RELEASE
      XCTAssertEqual(kali.descriptor?.availability, .everyone)
      XCTAssertEqual(kali.descriptor?.profileIDs, ["kali-minimal", "kali-xfce", "kali-gnome", "kali-kde"])
    #elseif DEBUG && AURORA_KALI_NATIVE_TEST && AURORA_LOCAL_PAYLOAD_TEST_BUILD
      let descriptor = DistributionRegistry.descriptor(for: kali)

      XCTAssertEqual(descriptor?.availability, .developerOnly)
      XCTAssertEqual(
        Set(descriptor?.profileIDs ?? []),
        Set(["kali-minimal", "kali-xfce", "kali-gnome", "kali-kde"]))

      XCTAssertTrue(
        AuroraInstallationSelection.allProfileIDs.contains("kali-xfce"))
      XCTAssertEqual(
        DistributionRegistry.payloadLayout("kali-btrfs-v1")?.filesystem,
        "btrfs")
    #else
      XCTAssertNil(DistributionRegistry.descriptor(for: kali))
      XCTAssertFalse(
        AuroraInstallationSelection.allProfileIDs.contains("kali-xfce"))
    #endif
  }
}
