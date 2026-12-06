//
//  ArrayExtension.swift
//  Othello
//
//  Created by Kazuki Omori on 2023/11/16.
//

import Foundation

extension Array where Element: Equatable {
    func removeSequence() -> [Element] {
        switch count {
        case 0:
            return []
        case 1:
            return self
        default:
            if self[0] == self[1] {
                return Array(self.dropFirst()).removeSequence()
            } else {
                return [self[0]] + Array(self.dropFirst()).removeSequence()
            }
        }
    }
}

extension Array where Element == FieldStatus {
    /// 先頭が空きマスで、直後に相手の石が1つ以上連続し、その直後に自分の石があれば置ける
    func isSetOthello(color: Color) -> Bool {
        guard let first = first, first == .空 || first == .置けるマス else { return false }
        var i = 1
        while i < count, self[i].color == color.reverseColor { i += 1 }
        return i > 1 && i < count && self[i].color == color
    }
}
