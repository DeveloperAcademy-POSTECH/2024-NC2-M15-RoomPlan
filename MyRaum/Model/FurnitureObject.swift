//
//  FurnitureObject.swift
//  MyRaum
//
//  Created by Yune Cho on 11/15/26.
//

import SwiftUI
import simd

//오브젝트 탭과 가구 추가 시트에 보여주는 가구 하나
//가구 목록의 기본 가구와 (이후 버전의) Object Capture로 스캔한 내 가구를 같은 화면에서 같은 방식으로 다루기 위한 타입
//화면은 source로 가구를 구분하고, 공간에 추가할 때도 source와 size만 넘김
struct FurnitureObject: Identifiable {
    let source: FurnitureSource
    //기본 가구는 번역할 키, 사용자가 이름을 정한 가구는 "\(name)"처럼 문자열을 그대로 보여주는 키를 사용
    let name: LocalizedStringKey
    //가구 개수, 겹침 판단에 사용하는 종류 - 스캔한 가구는 사용자가 고른 종류
    let category: FurnitureCategory?
    //미리보기 이미지를 만들기 전이나 만들지 못했을 때 보여줄 SF Symbol
    let symbol: String
    //공간에 추가할 때의 크기 (가로, 높이, 깊이) - 미터 단위, 사용자가 수정했으면 수정한 크기
    let size: SIMD3<Float>
    //사용자가 정한 이름 - 바꾸지 않았으면 nil
    let customName: String?
    //수정하기 전의 이름과 크기
    let defaultName: LocalizedStringResource
    let defaultSize: SIMD3<Float>
    //사용자가 수정할 수 있는 크기 범위
    let sizeLimits: FurnitureSizeLimits

    var id: FurnitureSource { source }
}

extension FurnitureObject {
    //customization: 오브젝트 탭에서 수정한 이름과 크기
    init(_ item: FurnitureCatalogItem, customization: FurnitureCustomization?) {
        self.init(
            source: .catalog(item.id),
            name: customization?.name.map { "\($0)" } ?? LocalizedStringKey(item.name.key),
            category: item.category,
            symbol: item.symbol,
            size: customization?.dimensions.map(item.limits.clamped) ?? item.size,
            customName: customization?.name,
            defaultName: item.name,
            defaultSize: item.size,
            sizeLimits: item.limits
        )
    }

    //이름만 그대로 두고 크기를 바꾼 가구 - 수정 화면의 미리보기에 사용
    func resized(to size: SIMD3<Float>) -> FurnitureObject {
        FurnitureObject(
            source: source,
            name: name,
            category: category,
            symbol: symbol,
            size: size,
            customName: customName,
            defaultName: defaultName,
            defaultSize: defaultSize,
            sizeLimits: sizeLimits
        )
    }
}

//오브젝트 탭과 가구 추가 시트가 함께 사용하는 가구 목록 - 사용자가 수정한 이름과 크기를 적용해서 돌려줌
//지금은 기본 가구만 있음 - Object Capture로 스캔한 가구를 추가하면 "내 가구" 섹션을 맨 앞에 붙이고
//object(for:)에서 FurnitureSource의 새 case를 찾도록 확장
@MainActor
enum FurnitureLibrary {
    struct Section: Identifiable {
        let id: String
        let title: LocalizedStringKey
        let objects: [FurnitureObject]
    }

    static var catalogSections: [Section] {
        FurnitureCatalog.sections.map { section in
            Section(id: "catalog.\(section.id)", title: section.title, objects: section.items.map(object(_:)))
        }
    }

    static var sections: [Section] {
        catalogSections
    }

    static func object(for source: FurnitureSource) -> FurnitureObject? {
        switch source {
        case .catalog(let id): FurnitureCatalog.item(id).map(object(_:))
        }
    }

    private static func object(_ item: FurnitureCatalogItem) -> FurnitureObject {
        FurnitureObject(item, customization: FurnitureCustomizationStore.shared.customization(for: .catalog(item.id)))
    }
}
