//
//  FurnitureObjectEditSheet.swift
//  MyRaum
//
//  Created by Yune Cho on 12/22/26.
//

import SwiftUI

//오브젝트 탭에서 가구의 이름과 크기(가로, 높이, 깊이)를 수정하는 시트
//저장하면 FurnitureCustomizationStore에 기록되고, 이후 공간에 추가하는 가구부터 적용됨
struct FurnitureObjectEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    let object: FurnitureObject

    @State private var name: String = ""
    //센티미터 단위
    @State private var width: Int
    @State private var height: Int
    @State private var depth: Int
    @FocusState private var isNameFocused: Bool

    //목록의 셀과 상단 타이틀에서 너무 많이 잘리지 않는 길이 - 기본 이름(영어 포함 최대 18자)보다 길어야 함
    private static let maxNameLength: Int = 20

    init(object: FurnitureObject) {
        self.object = object
        _width = State(initialValue: object.size.x.centimeters)
        _height = State(initialValue: object.size.y.centimeters)
        _depth = State(initialValue: object.size.z.centimeters)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    FurnitureObjectThumbnail(object: object.resized(to: size), size: 160)
                        .frame(maxWidth: .infinity)

                    nameField

                    sizePickers

                    resetButton
                }
                //스크롤된 내용이 상단 툴바 아래로 지나가도록 여백을 스크롤 영역 안쪽에 둠
                .padding(20)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.immediately)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                toolbarContent
            }
        }
        .presentationDetents([.large])
        //수정하던 내용이 실수로 사라지지 않도록 취소 버튼으로만 닫음
        .interactiveDismissDisabled(hasChanges)
        .onAppear {
            name = object.customName ?? defaultName
        }
    }
}

private extension FurnitureObjectEditSheet {
    @ToolbarContentBuilder
    var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                HapticManager.tap()
                dismiss()
            } label: {
                Text("취소")
            }
        }

        ToolbarItem(placement: .principal) {
            Text("오브젝트 수정")
                .bold()
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                save()
            } label: {
                Text("저장")
                    .bold()
            }
        }
    }

    var nameField: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionTitle("이름")

                Spacer()

                Text("\(name.count)/\(Self.maxNameLength)")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Color.gray)
            }

            //이름을 모두 지우고 저장하면 기본 이름을 사용하므로 기본 이름을 안내 문구로 보여줌
            TextField(text: $name, prompt: Text(verbatim: defaultName)) {
                Text("이름")
            }
            .submitLabel(.done)
            .focused($isNameFocused)
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.gray.opacity(0.12)))
            .onChange(of: name) { _, newValue in
                if newValue.count > Self.maxNameLength {
                    name = String(newValue.prefix(Self.maxNameLength))
                }
            }
        }
    }

    var sizePickers: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("크기")

            HStack(spacing: 0) {
                sizePicker("가로", value: $width, range: object.sizeLimits.width)
                sizePicker("높이", value: $height, range: object.sizeLimits.height)
                sizePicker("깊이", value: $depth, range: object.sizeLimits.depth)
            }
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.gray.opacity(0.12)))

            Text("수정한 크기는 앞으로 추가하는 가구에 적용되며, 이미 공간에 추가한 가구는 바뀌지 않습니다.")
                .font(.caption)
                .foregroundStyle(Color.gray)
        }
    }

    //1cm 단위로 고르는 피커 - 아래에 고를 수 있는 범위를 표시
    func sizePicker(_ title: LocalizedStringKey, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.semibold))

            Picker(selection: value) {
                ForEach(range, id: \.self) { centimeters in
                    Text(verbatim: "\(centimeters) cm")
                        .font(.body)
                        .monospacedDigit()
                        .tag(centimeters)
                }
            } label: {
                Text(title)
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .accessibilityLabel(Text(title))
            .frame(height: 140)
            .clipped()

            Text(verbatim: "\(range.lowerBound)–\(range.upperBound) cm")
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(Color.gray)
        }
        .frame(maxWidth: .infinity)
    }

    //이름과 크기를 기본값으로 채움 - 저장해야 적용됨
    var resetButton: some View {
        Button {
            HapticManager.tap()
            isNameFocused = false
            withAnimation {
                name = defaultName
                width = object.defaultSize.x.centimeters
                height = object.defaultSize.y.centimeters
                depth = object.defaultSize.z.centimeters
            }
        } label: {
            Label("기본값으로 되돌리기", systemImage: "arrow.counterclockwise")
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
        .disabled(customization.isEmpty)
    }

    func sectionTitle(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(Color.gray)
    }
}

private extension FurnitureObjectEditSheet {
    //앱에서 고른 언어로 불러온 기본 이름
    var defaultName: String {
        var resource = object.defaultName
        resource.locale = locale
        return String(localized: resource)
    }

    //피커에서 고른 크기 - 미터 단위
    var size: SIMD3<Float> {
        SIMD3(Float(width), Float(height), Float(depth)) / 100
    }

    //입력한 값 중 기본값과 다른 것만 담음
    //기본 이름을 그대로 두면 저장하지 않으므로 앱 언어를 바꿔도 번역된 이름이 보임
    var customization: FurnitureCustomization {
        //한글 조합 중에는 입력 제한이 늦게 걸릴 수 있어 저장할 때 한 번 더 자름
        let trimmed = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(Self.maxNameLength))
        let isDefaultSize = width == object.defaultSize.x.centimeters
            && height == object.defaultSize.y.centimeters
            && depth == object.defaultSize.z.centimeters
        return FurnitureCustomization(
            name: trimmed.isEmpty || trimmed == defaultName ? nil : trimmed,
            size: isDefaultSize ? nil : [size.x, size.y, size.z]
        )
    }

    var hasChanges: Bool {
        customization.name != object.customName
            || width != object.size.x.centimeters
            || height != object.size.y.centimeters
            || depth != object.size.z.centimeters
    }

    func save() {
        FurnitureCustomizationStore.shared.save(customization, for: object.source)
        HapticManager.notify(.success)
        dismiss()
    }
}

#Preview {
    if let object = FurnitureLibrary.object(for: .catalog("sofa.lShaped")) {
        FurnitureObjectEditSheet(object: object)
    }
}
