import OpenUSD
import Foundation
import CxxStdlib

class UsdLoader {
    private var usdStage: pxr.UsdStage?

    func loadUSDFile(filePath: String) throws -> pxr.UsdStage {
        let cppFilePath = std.string(filePath) // pxr.UsdStage.Open expects a std::string
        
        let stage = pxr.UsdStage.Open(cppFilePath)
        
        if stage == nil {
            throw NSError(domain: "UsdLoader", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to open stage at \(filePath)"])
        }
        
        self.usdStage = Overlay.Dereference(stage) // have to dereference to get actual usdStage obj
        return usdStage!
    }

    func getUSDStage() -> pxr.UsdStage {
        return usdStage!
    }
}