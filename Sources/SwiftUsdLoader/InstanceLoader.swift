import OpenUSD

class InstanceLoader {
    func extractInstanceData(stage: pxr.UsdStage) -> [InstanceData] {
        var instanceDataArray: [InstanceData] = []
        
        let primRange = stage.Traverse()
        print("---------INSTANCING--------")
        for prim in primRange {
            if prim.IsA(SchemaType: pxr.UsdGeomPointInstancer.self) {
                let pointInstancer = pxr.UsdGeomPointInstancer(prim)

                // prototype paths
                var prototypePaths: [String] = []
                let prototypeRel = pointInstancer.GetPrototypesRel()
                var targetPaths = pxr.SdfPathVector()
                prototypeRel.GetTargets(&targetPaths)

                for targetPath in targetPaths {
                    prototypePaths.append(targetPath.GetString().description)
                }
                print("Point Instancer \(prim.GetName()): Prototype Paths = \(prototypePaths)")

                // positions
                let positionsAttr = pointInstancer.GetPositionsAttr()
                var positionsValue = pxr.VtValue()
                positionsAttr.Get(&positionsValue)
                let vtPositions: pxr.VtVec3fArray = positionsValue.Get()
                var positions: [[Float]] = []
                for i in 0..<vtPositions.size() {
                    let pos = vtPositions[i]
                    positions.append([pos[0], pos[1], pos[2]])
                }

                print("Point Instancer \(prim.GetName()): Positions = \(positions))")
                
                // orientation
                let orientationsAttr = pointInstancer.GetOrientationsAttr()
                var orientationsValue = pxr.VtValue()
                orientationsAttr.Get(&orientationsValue)
                let vtOrientations: pxr.VtQuathArray = orientationsValue.Get()
                var orientations: [[Float]] = []
                for i in 0..<vtOrientations.size() {
                    let quat = vtOrientations[i]
                    let imag = quat.GetImaginary()
                    let real = quat.GetReal()
                    orientations.append([Float(imag[0]), Float(imag[1]), Float(imag[2]), Float(real)])
                }
                print("Point Instancer \(prim.GetName()): Orientations = \(orientations))")

                print("---------END INSTANCING--------")

                // primvar:pscale & scale seem to be duplicates/ different ways to represent the same data. likely for compatibility with different renderers/dccs.

                let instanceData = InstanceData(
                    prototypes: prototypePaths,
                    positions: positions,
                    orientations: orientations

                )
                instanceDataArray.append(instanceData)
            }
        
        }
        return instanceDataArray
    }
}

struct InstanceData {
    let prototypes: [String]
    let positions: [[Float]]?
    let orientations: [[Float]]?
}