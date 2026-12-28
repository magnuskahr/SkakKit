import XCTest
@testable import SkakKit

final class ReviewFixTests: XCTestCase {

    private func position(_ file: File, _ rank: Rank) -> Position {
        Position(file: file, rank: rank)
    }

    private func bitboard(_ positions: Position...) -> Bitboard {
        var board = Bitboard()
        for position in positions {
            board.mark(position)
        }
        return board
    }

    private struct QueenPromoter: Promoter {
        func choose(between promotions: [Piece]) -> Piece {
            promotions.first { $0.identifier == .queen } ?? promotions[0]
        }
    }

    private struct WrongColorPromoter: Promoter {
        func choose(between promotions: [Piece]) -> Piece {
            Piece(color: .black, identifier: .queen)
        }
    }

    // MARK: - Piece wiring

    func testPieceCatalogWiresCorrectMechanics() {
        let d4 = position(.D, .four)
        let origin = bitboard(d4)

        XCTAssertEqual(Piece.whiteRook.reachingSquares(from: origin, occupiers: 0).pieceCount, 14)
        XCTAssertEqual(Piece.whiteBishop.reachingSquares(from: origin, occupiers: 0).pieceCount, 13)
        XCTAssertEqual(Piece.whiteQueen.reachingSquares(from: origin, occupiers: 0).pieceCount, 27)
        XCTAssertEqual(Piece.whiteKnight.reachingSquares(from: origin, occupiers: 0).pieceCount, 8)
        XCTAssertEqual(Piece.whiteKing.reachingSquares(from: origin, occupiers: 0).pieceCount, 8)
        XCTAssertEqual(Piece.whitePawn.reachingSquares(from: origin, occupiers: 0).pieceCount, 2)
    }

    func testBishopMovesOnDiagonalsOnly() {
        let origin = bitboard(position(.D, .four))
        let squares = Piece.whiteBishop.reachingSquares(from: origin, occupiers: 0)

        XCTAssertTrue(squares.occupied(at: position(.E, .five)))
        XCTAssertTrue(squares.occupied(at: position(.A, .one)))
        XCTAssertFalse(squares.occupied(at: position(.E, .four)))
        XCTAssertFalse(squares.occupied(at: position(.D, .five)))
    }

    func testDiagonalAttacksStopAtFirstBlocker() {
        let origin = bitboard(position(.D, .four))
        let blockers = bitboard(position(.F, .six))
        let squares = DiagonalMechanics().reachingSquares(from: origin, occupiers: blockers, color: .white)

        XCTAssertTrue(squares.occupied(at: position(.E, .five)))
        XCTAssertTrue(squares.occupied(at: position(.F, .six)))
        XCTAssertFalse(squares.occupied(at: position(.G, .seven)))
        XCTAssertFalse(squares.occupied(at: position(.H, .eight)))
    }

    // MARK: - Sliding attacks with multiple attackers

    func testTwoRooksOnSameRankDoNotCorruptEachOther() {
        let attackers = bitboard(position(.B, .one), position(.C, .one))
        let squares = CrossMechanics().reachingSquares(from: attackers, occupiers: 0, color: .white)

        XCTAssertEqual(squares, Bitboard(rawValue: 0x06060606060606FF))
        XCTAssertTrue(squares.occupied(at: position(.A, .one)))
        XCTAssertTrue(squares.occupied(at: position(.D, .one)))
        XCTAssertTrue(squares.occupied(at: position(.H, .one)))
        XCTAssertTrue(squares.occupied(at: position(.B, .eight)))
        XCTAssertTrue(squares.occupied(at: position(.C, .eight)))
    }

    func testTwoRooksOnEighthRankDoNotOverflowOrCrash() {
        let attackers = bitboard(position(.F, .eight), position(.G, .eight))
        let squares = CrossMechanics().reachingSquares(from: attackers, occupiers: 0, color: .white)

        XCTAssertEqual(squares, Bitboard(rawValue: 0xFF60606060606060))
        XCTAssertTrue(squares.occupied(at: position(.A, .eight)))
        XCTAssertTrue(squares.occupied(at: position(.H, .eight)))
        XCTAssertTrue(squares.occupied(at: position(.F, .one)))
        XCTAssertTrue(squares.occupied(at: position(.G, .seven)))
    }

    // MARK: - Game rules

    func testLegalPawnPushMovesPieceAndSwitchesTurn() {
        var game = Game()
        let result = game.perform(move: Move(from: position(.A, .two), to: position(.A, .three)))

        guard case .success = result else {
            return XCTFail("Expected legal pawn push to succeed")
        }
        XCTAssertNil(game.board.piece(at: position(.A, .two)))
        XCTAssertEqual(game.board.piece(at: position(.A, .three)), .whitePawn)
        XCTAssertEqual(game.playerInTurn, .black)
    }

    func testPawnCannotMoveDiagonallyToEmptySquare() {
        var game = Game()
        let before = game.board.bitboards
        let result = game.perform(move: Move(from: position(.A, .two), to: position(.B, .three)))

        guard case .failure(.illegal) = result else {
            return XCTFail("Expected illegal pawn diagonal move")
        }
        XCTAssertEqual(game.board.bitboards, before)
        XCTAssertEqual(game.playerInTurn, .white)
    }

    func testPawnCanCaptureEnemyPiece() {
        let board = Board(bitboards: [
            .whitePawn: bitboard(position(.D, .four)),
            .blackPawn: bitboard(position(.E, .five))
        ])
        var game = Game(board: board)
        let result = game.perform(move: Move(from: position(.D, .four), to: position(.E, .five)))

        guard case .success = result else {
            return XCTFail("Expected pawn capture to succeed")
        }
        XCTAssertEqual(game.board.piece(at: position(.E, .five)), .whitePawn)
        XCTAssertNil(game.board.piece(at: position(.D, .four)))
        XCTAssertEqual(game.playerInTurn, .black)
    }

    func testPawnDoublePushAndBlockedDoublePush() {
        var game = Game()
        let doublePush = game.perform(move: Move(from: position(.A, .two), to: position(.A, .four)))
        guard case .success = doublePush else {
            return XCTFail("Expected double pawn push to succeed")
        }
        XCTAssertEqual(game.board.piece(at: position(.A, .four)), .whitePawn)
        XCTAssertNil(game.board.piece(at: position(.A, .three)))

        let blockedBoard = Board(bitboards: [
            .whitePawn: bitboard(position(.A, .two)),
            .blackKnight: bitboard(position(.A, .three))
        ])
        var blockedGame = Game(board: blockedBoard)
        let blockedBefore = blockedGame.board.bitboards
        let blockedPush = blockedGame.perform(move: Move(from: position(.A, .two), to: position(.A, .four)))

        guard case .failure(.illegal) = blockedPush else {
            return XCTFail("Expected blocked double pawn push to be illegal")
        }
        XCTAssertEqual(blockedGame.board.bitboards, blockedBefore)
        XCTAssertEqual(blockedGame.playerInTurn, .white)
    }

    func testPromotionRequiresPromoterAndPromotesPawn() {
        let board = Board(bitboards: [
            .whitePawn: bitboard(position(.A, .seven))
        ])
        var game = Game(board: board)
        let move = Move(from: position(.A, .seven), to: position(.A, .eight))

        let withoutPromoter = game.perform(move: move)
        guard case .failure(.promotionRequired) = withoutPromoter else {
            return XCTFail("Expected promotionRequired")
        }
        XCTAssertEqual(game.board.piece(at: position(.A, .seven)), .whitePawn)
        XCTAssertEqual(game.playerInTurn, .white)

        let withPromoter = game.perform(move: move, promoter: QueenPromoter())
        guard case .success = withPromoter else {
            return XCTFail("Expected promotion to succeed")
        }
        XCTAssertEqual(game.board.piece(at: position(.A, .eight)), .whiteQueen)
        XCTAssertNil(game.board.piece(at: position(.A, .seven)))
        XCTAssertEqual(game.playerInTurn, .black)
    }

    func testPromoterReturningInvalidChoiceDoesNotMutateGame() {
        let board = Board(bitboards: [
            .whitePawn: bitboard(position(.A, .seven))
        ])
        var game = Game(board: board)
        let before = game.board.bitboards
        let result = game.perform(
            move: Move(from: position(.A, .seven), to: position(.A, .eight)),
            promoter: WrongColorPromoter()
        )

        guard case .failure(.illegal) = result else {
            return XCTFail("Expected invalid promotion choice to be illegal")
        }
        XCTAssertEqual(game.board.bitboards, before)
        XCTAssertEqual(game.playerInTurn, .white)
    }
}
