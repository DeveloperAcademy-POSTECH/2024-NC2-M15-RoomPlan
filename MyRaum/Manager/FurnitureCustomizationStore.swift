//
//  FurnitureCustomizationStore.swift
//  MyRaum
//
//  Created by Yune Cho on 12/22/26.
//

import Foundation
import simd

//오브젝트 탭에서 사용자가 수정한 가구의 이름과 크기 - 바꾸지 않은 값은 nil
//UserDefaults에 JSON으로 저장하므로 필드를 추가할 때는 optional로 추가
struct FurnitureCustomization: Codable, Equatable {
    var name: String?
    //가로, 높이, 깊이 - 미터 단위의 3개의 값
    var size: [Float]?

    var isEmpty: Bool {
        name == nil && size == nil
    }

    //저장된 크기 - 값이 3개가 아니거나 0 이하이면 nil
    var dimensions: SIMD3<Float>? {
        guard let size, size.count == 3 else { return nil }
        let dimensions = SIMD3(size[0], size[1], size[2])
        return dimensions.min() > 0 ? dimensions : nil
    }
}

//수정한 가구 정보를 보관하는 클래스
//FurnitureLibrary가 가구 목록을 만들 때 읽으므로, 저장하면 오브젝트 탭과 가구 추가 시트에 바로 반영됨
//공간에 이미 추가한 가구는 FurnitureArrangement.Addition에 크기를 따로 저장하므로 바뀌지 않음
@MainActor
@Observable
final class FurnitureCustomizationStore {
    static let shared = FurnitureCustomizationStore()

    private static let defaultsKey = "furnitureCustomizations"

    //FurnitureSource.storageKey → 수정한 정보
    private var customizations: [String: FurnitureCustomization]
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        customizations = defaults.data(forKey: Self.defaultsKey)
            .flatMap { try? JSONDecoder().decode([String: FurnitureCustomization].self, from: $0) } ?? [:]
    }

    func customization(for source: FurnitureSource) -> FurnitureCustomization? {
        customizations[source.storageKey]
    }

    //모든 값이 기본값이면 저장된 정보를 지움
    func save(_ customization: FurnitureCustomization, for source: FurnitureSource) {
        customizations[source.storageKey] = customization.isEmpty ? nil : customization
        if let data = try? JSONEncoder().encode(customizations) {
            defaults.set(data, forKey: Self.defaultsKey)
        }
    }
}

private extension FurnitureSource {
    //저장용 키로 사용되므로 변경하면 안 됨
    var storageKey: String {
        switch self {
        case .catalog(let id): "catalog:\(id)"
        }
    }
}
