import OpenUSD

class MeshLoader {
    func extractMeshData(stage: pxr.UsdStage) -> [MeshData] {
        var meshDataArray: [MeshData] = []
        
        let primRange = stage.Traverse()
        
        for prim in primRange {
            if prim.IsA(SchemaType: pxr.UsdGeomMesh.self) {
                let geomMesh = pxr.UsdGeomMesh(prim)
                
                // Get points
                let pointsAttr = geomMesh.GetPointsAttr()
                var pointsValue = pxr.VtValue()
                pointsAttr.Get(&pointsValue)
                
                var vertices: [Float] = []
                let vtPoints: pxr.VtVec3fArray = pointsValue.Get()
                for i in 0..<vtPoints.size() {
                    let point = vtPoints[i]
                    vertices.append(point[0])
                    vertices.append(point[1])
                    vertices.append(point[2])
                }
                
                // Get face vertex indices
                let indicesAttr = geomMesh.GetFaceVertexIndicesAttr()
                var indicesValue = pxr.VtValue()
                indicesAttr.Get(&indicesValue)
                
                let vtIndices: pxr.VtIntArray = indicesValue.Get()
                var indices: [Int] = []
                for i in 0..<vtIndices.size() {
                    indices.append(Int(vtIndices[i]))
                }

                // doubleSided bool
                let doubleSidedAttr = geomMesh.GetDoubleSidedAttr()
                var doubleSidedValue = pxr.VtValue()
                doubleSidedAttr.Get(&doubleSidedValue)
                let isDoubleSided = doubleSidedValue.Get() as Bool
                // print("Mesh \(prim.GetName()): Double Sided = \(isDoubleSided)")

                // material:binding
                var materialName: String? = nil
                
                // create the API object for binding
                let bindingAPI = pxr.UsdShadeMaterialBindingAPI(prim)
                let directBinding = bindingAPI.GetDirectBinding()
                let materialPath = directBinding.GetMaterialPath()
                
                if !materialPath.IsEmpty() {
                    materialName = materialPath.GetString().description
                    // print("Mesh \(prim.GetName()): Material Binding Path = \(materialName!)")
                }

                // extent
                let extentAttr = geomMesh.GetExtentAttr()
                var extentValue = pxr.VtValue()
                extentAttr.Get(&extentValue)
                var extent: [[Float]] = []
                let vtExtent: pxr.VtVec3fArray = extentValue.Get()
                for i in 0..<vtExtent.size() {
                    let ext = vtExtent[i]
                    extent.append([ext[0], ext[1], ext[2]])
                }
                
                // normals
                let normalsAttr = geomMesh.GetNormalsAttr()
                var normalsValue = pxr.VtValue()
                normalsAttr.Get(&normalsValue)
                let vtNormals: pxr.VtVec3fArray = normalsValue.Get()
                var normals: [[Float]] = []
                for i in 0..<vtNormals.size() {
                    let normal = vtNormals[i]
                    normals.append([normal[0], normal[1], normal[2]])
                }

                // normals interp
                let normalsInterpolation = geomMesh.GetNormalsInterpolation().GetString().description

                let meshData = MeshData(
                    name: prim.GetName().description,
                    vertices: vertices,
                    indices: indices,
                    isDoubleSided: isDoubleSided,
                    materialName: materialName,
                    extent: extent,
                    normals: normals,
                    normalsInterpolation: normalsInterpolation
                )
                meshDataArray.append(meshData)
            }
        }
        
        return meshDataArray
    }
}

struct MeshData {
    let name: String
    let vertices: [Float]
    let indices: [Int]
    let isDoubleSided: Bool
    let materialName: String?
    let extent: [[Float]]? // bounding box defining spacial limits of prim
    let normals: [[Float]]?
    let normalsInterpolation: String?
}