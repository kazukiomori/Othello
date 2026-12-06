//
//  OthelloTests.swift
//  OthelloTests
//
//  Created by Kazuki Omori on 2023/07/01.
//

import XCTest
@testable import Othello

final class OthelloTests: XCTestCase {

    private func emptyBoard() -> [[FieldStatus]] {
        Array(repeating: Array(repeating: .空, count: 8), count: 8)
    }

    private func pairs(_ positions: [Position]) -> Set<[Int]> {
        Set(positions.map { [$0.x, $0.y] })
    }

    func test_Positionのテスト() throws {
        XCTAssertNotNil(Position(x: 0, y: 0))
        XCTAssertNil(Position(x: 8, y: 0))
        XCTAssertNil(Position(x: 0, y: 8))
        XCTAssertNil(Position(x: -1, y: 0))
    }

    func test_マス目のテスト() throws {
        XCTAssertEqual(FieldViewController().getStatus(position: .init(x: 0, y: 0)!), .空)
        XCTAssertEqual(FieldViewController().getStatus(position: .init(x: 3, y: 3)!), .白)
        XCTAssertEqual(FieldViewController().getStatus(position: .init(x: 3, y: 4)!), .黒)
    }

    // MARK: - 1列の判定

    func test_列判定_挟めれば置ける() {
        XCTAssertTrue(([.空, .白, .黒] as [FieldStatus]).isSetOthello(color: .黒))
        XCTAssertTrue(([.空, .白, .白, .白, .黒] as [FieldStatus]).isSetOthello(color: .黒))
        XCTAssertTrue(([.置けるマス, .黒, .白, .空] as [FieldStatus]).isSetOthello(color: .白))
    }

    func test_列判定_挟めなければ置けない() {
        XCTAssertFalse(([.空, .黒, .黒] as [FieldStatus]).isSetOthello(color: .黒), "隣が自分の石")
        XCTAssertFalse(([.空, .白, .白] as [FieldStatus]).isSetOthello(color: .黒), "端まで相手の石")
        XCTAssertFalse(([.空, .白, .空, .黒] as [FieldStatus]).isSetOthello(color: .黒), "途中に空き")
        XCTAssertFalse(([.空, .空, .白, .黒] as [FieldStatus]).isSetOthello(color: .黒), "隣が空き")
        XCTAssertFalse(([.黒, .白, .黒] as [FieldStatus]).isSetOthello(color: .黒), "置き先が埋まっている")
        XCTAssertFalse(([.空] as [FieldStatus]).isSetOthello(color: .黒))
        XCTAssertFalse(([] as [FieldStatus]).isSetOthello(color: .黒))
    }

    func test_列判定_置けるマスを挟んだ石は取れない() {
        // 旧実装では連続値を圧縮していたため true になっていた
        XCTAssertFalse(([.置けるマス, .置けるマス, .白, .黒] as [FieldStatus]).isSetOthello(color: .黒))
    }

    // MARK: - 盤面

    func test_初期盤面で黒が置ける場所は4か所() {
        let vc = FieldViewController()
        XCTAssertEqual(pairs(vc.getFieldCanSet(color: .黒)), [[2, 3], [3, 2], [4, 5], [5, 4]])
        XCTAssertEqual(pairs(vc.getFieldCanSet(color: .白)), [[2, 4], [4, 2], [3, 5], [5, 3]])
    }

    func test_置けるマス表示中でも合法手を取得できる() {
        let vc = FieldViewController()
        vc.updateNextSetColor()
        XCTAssertEqual(vc.getFieldCanSet(color: .黒).count, 4)
        XCTAssertNotNil(vc.getRandomField(color: .黒))
    }

    func test_石を返す_挟んだ石だけ返る() {
        let vc = FieldViewController()
        vc.turnOthello(position: Position(x: 2, y: 3)!, color: .黒)
        vc.fieldStates[2][3] = .黒
        XCTAssertEqual(vc.fieldStates[3][3], .黒)
        XCTAssertEqual(vc.fieldStates[4][4], .白, "挟んでいない石は返らない")
    }

    func test_石を返す_複数方向() {
        let vc = FieldViewController()
        var b = emptyBoard()
        // (0,0)に黒を置くと右・下・右下の3方向で返る
        b[1][0] = .白; b[2][0] = .黒
        b[0][1] = .白; b[0][2] = .白; b[0][3] = .黒
        b[1][1] = .白; b[2][2] = .黒
        vc.fieldStates = b
        XCTAssertTrue(vc.isSetOthello(position: Position(x: 0, y: 0)!, color: .黒))
        vc.turnOthello(position: Position(x: 0, y: 0)!, color: .黒)
        XCTAssertEqual(vc.fieldStates[1][0], .黒)
        XCTAssertEqual(vc.fieldStates[0][1], .黒)
        XCTAssertEqual(vc.fieldStates[0][2], .黒)
        XCTAssertEqual(vc.fieldStates[1][1], .黒)
    }

    func test_石を返す_置けるマスを飛び越えて返さない() {
        let vc = FieldViewController()
        var b = emptyBoard()
        b[0][0] = .置けるマス; b[1][0] = .置けるマス; b[2][0] = .白; b[3][0] = .黒
        vc.fieldStates = b
        XCTAssertFalse(vc.isSetOthello(position: Position(x: 0, y: 0)!, color: .黒))
        XCTAssertTrue(vc.isSetOthello(position: Position(x: 1, y: 0)!, color: .黒))
    }

    func test_端の石は相手を挟めない() {
        let vc = FieldViewController()
        var b = emptyBoard()
        b[6][0] = .白; b[7][0] = .白
        vc.fieldStates = b
        XCTAssertFalse(vc.isSetOthello(position: Position(x: 5, y: 0)!, color: .黒))
    }

    func test_CPU用ランダム選択は置けるマスの座標を返す() {
        let vc = FieldViewController()
        var b = emptyBoard()
        b[0][1] = .置けるマス
        vc.fieldStates = b
        let p = vc.getCanSetRandomField()
        XCTAssertEqual(p?.x, 0)
        XCTAssertEqual(p?.y, 1)
    }

    func test_置ける場所がなければcanSetStoneはfalse() {
        let vc = FieldViewController()
        var b = emptyBoard()
        b[0][0] = .黒; b[7][7] = .白
        vc.fieldStates = b
        XCTAssertFalse(vc.canSetStone(color: .黒))
        XCTAssertFalse(vc.canSetStone(color: .白))
    }

    // MARK: - タイマー

    func test_タイマーなし設定ではタイマーを動かさない() {
        let vc = FieldViewController()
        vc.timeSetting = .none
        vc.startTurnTimer()
        XCTAssertNil(vc.turnTimer)
    }

    func test_10秒設定では手番側の持ち時間だけリセットされる() {
        let vc = FieldViewController()
        vc.timeSetting = .tenSeconds
        vc.blackSettingTime = 3
        vc.whiteSettingTime = 4
        vc.turn = .白
        vc.startTurnTimer()
        XCTAssertEqual(vc.whiteSettingTime, 10)
        XCTAssertEqual(vc.blackSettingTime, 3, "相手の持ち時間は触らない")
        XCTAssertNotNil(vc.turnTimer)
        vc.finishTimer()
        XCTAssertNil(vc.turnTimer)
    }

    func test_タイマーは手番側の持ち時間だけ減る() {
        let vc = FieldViewController()
        vc.timeSetting = .twoMinute
        vc.blackSettingTime = 120
        vc.whiteSettingTime = 120
        vc.turn = .黒
        vc.updateTimerForColor()
        XCTAssertEqual(vc.blackSettingTime, 119)
        XCTAssertEqual(vc.whiteSettingTime, 120)
    }

    // MARK: - CPU対戦

    func test_CPU対戦では白の手番のタップを無視する() {
        let vc = FieldViewController()
        vc.isOffline = false
        vc.turn = .白
        let before = vc.fieldStates
        let cv = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        // (2,4)は白の合法手
        vc.collectionView(cv, didSelectItemAt: IndexPath(row: 4 * 8 + 2, section: 0))
        XCTAssertEqual(vc.fieldStates, before)
        XCTAssertEqual(vc.turn, .白)
    }

    func test_CPU思考中は黒の手番でもタップを無視する() {
        let vc = FieldViewController()
        vc.isOffline = false
        vc.isCPUThinking = true
        let before = vc.fieldStates
        let cv = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        vc.collectionView(cv, didSelectItemAt: IndexPath(row: 3 * 8 + 2, section: 0))
        XCTAssertEqual(vc.fieldStates, before)
    }

    func test_新規対局後に予約済みのCPU手番は実行されない() {
        let vc = FieldViewController()
        vc.turn = .白
        vc.isCPUThinking = false // resetField 済みの状態
        let before = vc.fieldStates
        vc.playCPUTurn()
        XCTAssertEqual(vc.fieldStates, before)
    }
}
