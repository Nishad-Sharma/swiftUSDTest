import Foundation
import OpenUSD

public typealias pxr = pxrInternal_v0_25_8__pxrReserved__
@main
struct SwiftUsdLoader {
    static func main() {
        let currentDirectory = FileManager.default.currentDirectoryPath
        print("Current Directory: \(currentDirectory)")
        let filePath = currentDirectory + "/assets/scene.usda"
        
        let usdLoader = UsdLoader()
        
        do {
            print("Attempting to load: \(filePath)")
            let stage = try usdLoader.loadUSDFile(filePath: filePath)
            
            print("Stage loaded.")

            let meshLoader = MeshLoader()
            let meshData = meshLoader.extractMeshData(stage: stage)
            
            for (index, mesh) in meshData.enumerated() {
                print("--- Mesh \(index + 1): \(mesh.name) ---")
                print("Vertex Count: \(mesh.vertices.count / 3)")
                print("Index Count: \(mesh.indices.count)")
                let prefixVertices = mesh.vertices.prefix(9)
                print("First 3 points flattened: \(prefixVertices)")
                print("Is Double Sided: \(mesh.isDoubleSided)")
                print("Material Name: \(mesh.materialName ?? "None")")
                print("Extent: \(mesh.extent ?? [])")
                let prefixNormals = mesh.normals?.prefix(3) ?? []
                print("First 3 normals: \(prefixNormals)")
                print("Normals Interpolation: \(mesh.normalsInterpolation ?? "None")")
            }

            let materialLoader = MaterialLoader()
            let materialData = materialLoader.extractMaterialData(stage: stage)

            for (index, material) in materialData.enumerated() {
                print("--- Material \(index + 1): \(material.name) ---")
                print("Surface Connect: \(material.surfaceConnect ?? "None")")
                print("Diffuse Color: \(material.diffuseColor ?? [])")
                print("Emissive Color: \(material.emissiveColor ?? [])")
                print("Roughness: \(material.roughness ?? 0)")
                print("Metallic: \(material.metallic ?? 0)")
            }

            let instanceLoader = InstanceLoader()
            let instanceData = instanceLoader.extractInstanceData(stage: stage)

            
            
        } catch {
            print("Error loading USD file: \(error)")
        }
    }
}