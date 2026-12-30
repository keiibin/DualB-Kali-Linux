import Foundation
import CryptoKit
import IOKit

enum Native27Check {
  static func verify(_ folder: URL) throws {
    func checked(_ name: String, _ digest: String) throws -> Data {
      let url = folder.appendingPathComponent(name)
      guard url.resolvingSymlinksInPath().path == folder.resolvingSymlinksInPath().appendingPathComponent(name).path,
        let data = try? Data(contentsOf: url, options: .mappedIfSafe),
        SHA256.hash(data: data).map({String(format:"%02x",$0)}).joined() == digest
      else { throw LabCheck.Invalid(name: url.lastPathComponent) }
      return data
    }
    let root = IORegistryEntryFromPath(kIOMainPortDefault, "IODeviceTree:/")
    guard root != 0 else { throw LabCheck.Invalid(name: "IODeviceTree") }
    defer { IOObjectRelease(root) }
    guard let board = IORegistryEntryCreateCFProperty(root, "compatible" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Data,
      board.split(separator: 0).contains(where: { String(decoding: $0, as: UTF8.self).lowercased()=="j813ap" })
    else { throw LabCheck.Invalid(name: "J813AP") }
    _ = try checked("DualB-J813-Aurora27-RAM.efi","aac52f263697254ef0ff0dd79986095de084a44a6529b97c456812b8f9e90b8a")
    let list = try checked("Profil/inventaire.json","e1509410773e1eef34d19d4bae597a1c23da48cb8f6a50c856dad50ef3ccc4c4")
    let entries = try JSONDecoder().decode([String:String].self, from:list)
    guard entries.count == 39 else { throw LabCheck.Invalid(name:"Profil AID42") }
    for (name, digest) in entries {
      let data = try checked("Profil/"+name,digest)
      if name.hasSuffix("/speaker-thiele-small.bin") {
        guard let calibration = IORegistryEntrySearchCFProperty(root, "IODeviceTree", "speaker-thiele-small" as CFString, kCFAllocatorDefault, IOOptionBits(kIORegistryIterateRecursively)) as? Data,
          data == calibration else { throw LabCheck.Invalid(name:"Calibration J813") }
      }
    }
  }
}
