import OpenUSD

class MaterialLoader {
    func extractMaterialData(stage: pxr.UsdStage) -> [MaterialData] {
        var materialDataArray: [MaterialData] = []
        
        let primRange = stage.Traverse()
        
        for prim in primRange {
            if prim.IsA(SchemaType: pxr.UsdShadeMaterial.self) {
                let material = pxr.UsdShadeMaterial(prim)

                // surface output
                let surfaceOutput = material.GetSurfaceOutput()
                var sources = pxr.SdfPathVector()
                surfaceOutput.GetAttr().GetConnections(&sources) 

                // get shader data
                var diffuseColor: [Float]? = nil
                var roughness: Float? = nil
                var metallic: Float? = nil
                var emissiveColor: [Float]? = nil

                if !sources.isEmpty {
                    let shaderPath = sources[0].GetPrimPath()
                    print("Material \(prim.GetName()): Connected Shader Path = \(shaderPath.GetString().description)")
                    let shaderPrim = stage.GetPrimAtPath(shaderPath)
                    if shaderPrim.IsA(SchemaType: pxr.UsdShadeShader.self) {
                        let shader = pxr.UsdShadeShader(shaderPrim)
                        // diffuse color
                        let diffuseColorAttr = shader.GetInput(pxr.TfToken("diffuseColor"))
                        var diffuseColorValue = pxr.VtValue()

                        if diffuseColorAttr.Get(&diffuseColorValue) {
                            let vtDiffuseColor: pxr.GfVec3f = diffuseColorValue.Get()
                            diffuseColor = [vtDiffuseColor[0], vtDiffuseColor[1], vtDiffuseColor[2]]
                        }
                        // emissive colour
                        let emissiveColorAttr = shader.GetInput(pxr.TfToken("emissiveColor"))
                        var emissiveColorValue = pxr.VtValue()

                        if emissiveColorAttr.Get(&emissiveColorValue) {
                            let vtEmissiveColor: pxr.GfVec3f = emissiveColorValue.Get()
                            emissiveColor = [vtEmissiveColor[0], vtEmissiveColor[1], vtEmissiveColor[2]]
                        }
                        // roughness
                        let roughnessAttr = shader.GetInput(pxr.TfToken("roughness"))
                        var roughnessValue = pxr.VtValue()
                        if roughnessAttr.Get(&roughnessValue) {
                            roughness = roughnessValue.Get() as Float
                        }
                        // metallic
                        let metallicAttr = shader.GetInput(pxr.TfToken("metallic"))
                        var metallicValue = pxr.VtValue()
                        if metallicAttr.Get(&metallicValue) {
                            metallic = metallicValue.Get() as Float
                        }

                    }
                }
                
                let materialData = MaterialData(
                    name: prim.GetName().description,
                    surfaceConnect: sources.isEmpty ? nil : sources[0].description,
                    diffuseColor: diffuseColor,
                    emissiveColor: emissiveColor,
                    roughness: roughness,
                    metallic: metallic,
                )
                materialDataArray.append(materialData)
            }
        }
        
        return materialDataArray
    }
}

struct MaterialData {
    let name: String
    let surfaceConnect: String?
    let diffuseColor: [Float]?
    let emissiveColor: [Float]?
    let roughness: Float?
    let metallic: Float?
}