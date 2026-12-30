import Foundation
import CryptoKit

enum LabCheck {
  struct Invalid: LocalizedError {
    let name: String
    var errorDescription: String? { "Missing or invalid file: " + name }
  }
  static func run(_ folder: URL, progress: @Sendable (Int) -> Void) throws {
    func hash(_ data: Data) -> String {
      SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
    func file(_ name: String) throws -> URL {
      let url = folder.appendingPathComponent(name)
      guard url.resolvingSymlinksInPath().path == folder.resolvingSymlinksInPath().appendingPathComponent(name).path,
        (try? url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true
      else { throw Invalid(name: name) }
      return url
    }
    let manifest = try file("SHA256SUMS")
    let data = try Data(contentsOf: manifest, options: .mappedIfSafe)
    guard data.count == 9925, hash(data) == "acc61648807aef71cb8d6e002bdcea1a95f3ce1f5b383e633623a1f4e6551f2b"
    else { throw Invalid(name: "SHA256SUMS") }
    for (index,line) in String(decoding: data, as: UTF8.self).split(separator: "\n").enumerated() {
      let name = String(line.dropFirst(66))
      let handle = try FileHandle(forReadingFrom: file(name))
      defer { try? handle.close() }
      var h = SHA256()
      while let chunk = try handle.read(upToCount: 4194304), !chunk.isEmpty {
        h.update(data: chunk)
      }
      guard h.finalize().map({ String(format: "%02x", $0) }).joined() == line.prefix(64)
      else { throw Invalid(name: name) }
      progress(index + 1)
    }
  }
}
