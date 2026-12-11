//
//  LocalizationTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import Foundation
import Testing

@Suite("문자열 카탈로그 — 영어 번역")
struct LocalizationTests {

    /// 샌드박스 안에서는 소스의 `.xcstrings` 를 못 읽으므로 앱 번들에 컴파일된 표를 비교한다.
    /// 번역이 빠진 키는 en 표에서 빠지거나 한국어 그대로 남는다.
    @Test("카탈로그의 모든 키에 en 번역이 있다", arguments: ["Localizable", "InfoPlist"])
    func everyKeyHasEnglish(table: String) throws {
        let korean = try strings(table, language: "ko")
        let english = try strings(table, language: "en")
        #expect(!korean.isEmpty)
        #expect(Set(korean.keys) == Set(english.keys))
        let untranslated = english.filter { $0.value.contains(/[가-힣]/) }
        #expect(untranslated.isEmpty, "영어 번역에 한글이 남았다: \(untranslated.keys)")
    }

    private func strings(_ table: String, language: String) throws -> [String: String] {
        let url = try #require(Bundle.main.url(
            forResource: table,
            withExtension: "strings",
            subdirectory: nil,
            localization: language
        ))
        return try #require(NSDictionary(contentsOf: url) as? [String: String])
    }
}
