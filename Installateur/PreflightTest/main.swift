import Foundation
do {
  let project = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).deletingLastPathComponent()
  print(try DualBPreflight.inspect(project))
  print(try DualBPreflight.storage())
  let empty = Data()
  precondition((try? DualBPreflight.storageSummary(empty)) == nil)
  let sample: [String:Any] = ["AllDisksAndPartitions":[["Partitions":[["Content":"Apple_APFS","Size":123]]]]]
  let mock = try PropertyListSerialization.data(fromPropertyList:sample,format:.xml,options:0)
  let message = try DualBPreflight.storageSummary(mock)
  precondition(message.hasPrefix("Aucune"))
  guard (try? DualBPreflight.inspect(project.appendingPathComponent("Installateur"))) == nil else { exit(2) }
  print("OK")
} catch { print(error); exit(1) }
