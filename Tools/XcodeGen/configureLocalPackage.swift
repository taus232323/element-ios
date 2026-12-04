import Foundation

enum PackageBindingError: Error {
    case invalidArguments
    case invalidProject
    case missingLocalPackage(String)
    case missingProduct(String)
    case unexpectedProductReference(String)
}

let arguments = Array(CommandLine.arguments.dropFirst())
guard arguments.count == 3 else { throw PackageBindingError.invalidArguments }
let project = URL(fileURLWithPath: arguments[0])
let packagePath = arguments[1]
let productName = arguments[2]

let original = try String(contentsOf: project, encoding: .utf8)
guard let plist = try PropertyListSerialization.propertyList(from: Data(original.utf8), format: nil) as? [String: Any],
      let objects = plist["objects"] as? [String: [String: Any]] else { throw PackageBindingError.invalidProject }

let packages = objects.filter { $0.value["isa"] as? String == "XCLocalSwiftPackageReference" && $0.value["relativePath"] as? String == packagePath }
guard packages.count == 1, let packageID = packages.first?.key else { throw PackageBindingError.missingLocalPackage(packagePath) }

let products = objects.filter { $0.value["isa"] as? String == "XCSwiftPackageProductDependency" && $0.value["productName"] as? String == productName }
guard !products.isEmpty else { throw PackageBindingError.missingProduct(productName) }

// Xcode can't open the same directory as both a folder and a Swift package dependency.
let folders = objects.filter {
    $0.value["isa"] as? String == "PBXFileReference" &&
        $0.value["lastKnownFileType"] as? String == "folder" &&
        $0.value["sourceTree"] as? String == "SOURCE_ROOT" &&
        $0.value["path"] as? String == packagePath
}

let folderIDs = Set(folders.keys)
var source = original.split(separator: "\n", omittingEmptySubsequences: false).filter { line in
    guard let id = line.split(whereSeparator: \.isWhitespace).first else { return true }
    return !folderIDs.contains(String(id))
}.joined(separator: "\n")

for (id, object) in products {
    if let currentPackage = object["package"] as? String {
        guard currentPackage == packageID else { throw PackageBindingError.unexpectedProductReference(id) }
        continue
    }
    
    let prefix = "\t\t\(id) /* \(productName) */ = {\n\t\t\tisa = XCSwiftPackageProductDependency;\n"
    guard let range = source.range(of: prefix) else { throw PackageBindingError.unexpectedProductReference(id) }
    source.insert(contentsOf: "\t\t\tpackage = \(packageID);\n", at: range.upperBound)
}

if source != original {
    try source.write(to: project, atomically: true, encoding: .utf8)
}
