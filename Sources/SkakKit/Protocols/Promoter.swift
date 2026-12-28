import Foundation

public protocol Promoter {
    func choose(between promotions: [Piece]) -> Piece
}
