import CryptoKit
import Foundation

struct DualBPreflight {
  struct Image: Decodable {
    let installation_profile, architecture, kernel, target_board, layout_kind: String
    let installable, bootable, laboratory_only, audio_safety_validated: Bool
    let package_count: Int
  }

  /// Vérifie les artefacts scellés dans l’application contre son catalogue.
  /// `nil` si cette application n’en contient aucun. La signature du catalogue
  /// est vérifiée séparément par le moteur avant toute installation.
  static func sealedDelivery(_ resources: URL, profile: String = "kali-minimal") throws -> String? {
    struct Catalog: Decodable {
      struct Artifact: Decodable {
        let fileName: String
        let sizeBytes: UInt64
      }
      struct Model: Decodable {
        let status: String
        let metadataDigest: String?
        let payloadDigest: String?
        let metadataArtifact: Artifact?
        let payloadArtifact: Artifact?
      }
      let models: [Model]
    }
    let own = resources.appendingPathComponent("Release/Profiles/\(profile)/catalog.json")
    let shared = resources.appendingPathComponent("Release/catalog.json")
    let catalog =
      profile != "kali-minimal" || FileManager.default.fileExists(atPath: own.path) ? own : shared
    guard FileManager.default.fileExists(atPath: catalog.path) else { return nil }
    let document = try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: catalog))
    guard let model = document.models.first(where: { $0.status == "enabled" }),
      let metadata = model.metadataArtifact, let metadataDigest = model.metadataDigest,
      let payload = model.payloadArtifact, let payloadDigest = model.payloadDigest
    else { throw LabCheck.Invalid(name: "catalog.json") }
    for (artifact, digest) in [(metadata, metadataDigest), (payload, payloadDigest)] {
      let url = resources.appendingPathComponent("Artifacts")
        .appendingPathComponent(artifact.fileName)
      guard let handle = try? FileHandle(forReadingFrom: url) else {
        throw LabCheck.Invalid(name: artifact.fileName)
      }
      defer { try? handle.close() }
      var hash = SHA256()
      var size: UInt64 = 0
      while let chunk = try handle.read(upToCount: 4_194_304), !chunk.isEmpty {
        hash.update(data: chunk)
        size += UInt64(chunk.count)
      }
      let observed = "sha256:" + hash.finalize().map { String(format: "%02x", $0) }.joined()
      guard size == artifact.sizeBytes, observed == digest else {
        throw LabCheck.Invalid(name: artifact.fileName)
      }
    }
    return "The Kali image matches the built-in catalog."
  }

  static func inspect(_ root: URL) throws -> String {
    let files = root.appendingPathComponent("Analyse-Beta3/payload")
    try Native27Check.verify(root.appendingPathComponent("Natif27"))
    try LabCheck.run(files) { _ in }
    let image = try JSONDecoder().decode(Image.self, from: Data(contentsOf: files.appendingPathComponent("image-lab.json")))
    guard image.installation_profile == "kali-minimal", image.architecture == "arm64",
          image.target_board == "j813", image.kernel == "7.4.0-aurora27",
          image.layout_kind == "kali-btrfs-v1", image.laboratory_only,
          !image.installable, !image.bootable, !image.audio_safety_validated
    else { throw LabCheck.Invalid(name: "image-lab.json") }
    return "110 files checked · \(image.package_count) packages · AID42 calibration OK. This lab image can’t be installed."
  }

  static func storage() throws -> String {
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/sbin/diskutil")
    task.arguments = ["list", "-plist", "internal", "physical"]
    let pipe = Pipe()
    task.standardOutput = pipe
    task.standardError = FileHandle.nullDevice
    try task.run()
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    task.waitUntilExit()
    guard task.terminationStatus == 0 else { throw CocoaError(.fileReadUnknown) }
    return try storageSummary(data)
  }

  static func storageSummary(_ data: Data) throws -> String {
    struct DiskList: Decodable {
      struct Disk: Decodable {
        struct Partition: Decodable { let Content: String; let Size: UInt64 }
        let Partitions: [Partition]
      }
      let AllDisksAndPartitions: [Disk]
    }
    let disks = try PropertyListDecoder().decode(DiskList.self, from: data)
    let parts = disks.AllDisksAndPartitions.flatMap(\.Partitions)
    guard !parts.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
    let linux = parts.filter { $0.Content.lowercased().contains("linux") || $0.Content.uppercased() == "0FC63DAF-8483-4772-8E79-3D69D8477DE4" }
    guard !linux.isEmpty else { return "No Linux partition found. Available space is checked in the next step." }
    let sizes = linux.map { String(format: "%.1f GB", Double($0.Size) / 1e9) }.joined(separator: " and ")
    return "Linux partitions found (\(sizes)). Back up your personal files before erasing anything."
  }
}
