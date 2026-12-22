//
//  FurnitureSizeLimits.swift
//  MyRaum
//
//  Created by Yune Cho on 12/22/26.
//

import simd

//가구를 수정할 때 고를 수 있는 가로, 높이, 깊이의 범위 - 센티미터 단위
struct FurnitureSizeLimits {
    let width: ClosedRange<Int>
    let height: ClosedRange<Int>
    let depth: ClosedRange<Int>

    //size: 가로, 높이, 깊이 (미터 단위)
    func clamped(_ size: SIMD3<Float>) -> SIMD3<Float> {
        SIMD3(
            Self.clamp(size.x, to: width),
            Self.clamp(size.y, to: height),
            Self.clamp(size.z, to: depth)
        )
    }

    private static func clamp(_ value: Float, to range: ClosedRange<Int>) -> Float {
        min(max(value, Float(range.lowerBound) / 100), Float(range.upperBound) / 100)
    }
}

extension FurnitureCategory {
    //종류별 크기 범위 - 실제로 쓰이는 크기이면서 FurnitureModelBuilder가 만든 모양이 깨지지 않는 범위
    //스툴, 커피 테이블처럼 같은 종류의 다른 가구와 크기가 많이 다르면 FurnitureCatalog에서 따로 정함
    var sizeLimits: FurnitureSizeLimits {
        switch self {
        case .chair: FurnitureSizeLimits(width: 35...90, height: 70...130, depth: 35...90)
        case .sofa: FurnitureSizeLimits(width: 120...350, height: 60...110, depth: 70...130)
        case .table: FurnitureSizeLimits(width: 50...300, height: 50...120, depth: 40...200)
        case .bed: FurnitureSizeLimits(width: 80...220, height: 40...150, depth: 170...230)
        case .storage: FurnitureSizeLimits(width: 30...300, height: 40...150, depth: 25...80)
        case .refrigerator: FurnitureSizeLimits(width: 45...120, height: 100...210, depth: 50...100)
        case .stove: FurnitureSizeLimits(width: 45...100, height: 70...110, depth: 45...80)
        case .oven: FurnitureSizeLimits(width: 40...90, height: 35...90, depth: 35...80)
        case .dishwasher: FurnitureSizeLimits(width: 40...70, height: 45...100, depth: 45...75)
        case .sink: FurnitureSizeLimits(width: 40...300, height: 70...110, depth: 35...80)
        case .toilet: FurnitureSizeLimits(width: 30...55, height: 55...110, depth: 50...85)
        case .bathtub: FurnitureSizeLimits(width: 100...220, height: 40...80, depth: 55...140)
        case .washerDryer: FurnitureSizeLimits(width: 45...90, height: 70...120, depth: 40...90)
        case .fireplace: FurnitureSizeLimits(width: 60...250, height: 60...200, depth: 15...80)
        case .television: FurnitureSizeLimits(width: 50...250, height: 35...150, depth: 5...45)
        case .stairs: FurnitureSizeLimits(width: 60...250, height: 40...400, depth: 80...600)
        }
    }
}

extension Float {
    //미터 단위의 길이를 화면에 보여줄 센티미터로 변환
    var centimeters: Int {
        Int((self * 100).rounded())
    }
}
