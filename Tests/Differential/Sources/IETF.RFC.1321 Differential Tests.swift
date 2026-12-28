import Byte
import Foundation
import IETF_RFC_1321
import Test_Differential
import Testing

@Suite(.timeLimit(.minutes(120)))
struct `IETF.RFC.1321 Differential Tests` {
    static let count = ProcessInfo.processInfo.environment["DIFFERENTIAL_INPUTS"].flatMap(UInt.init) ?? 10_000

    static let seed =
        ProcessInfo.processInfo.environment["DIFFERENTIAL_SEED"].flatMap(UInt64.init)
        ?? .random(in: .min ... .max)

    static func bytes(_ digest: IETF.RFC.`1321`.Digest) -> [Byte] {
        digest.bytes.indices.map { digest.bytes[$0] }
    }

    @Test
    func `MD5 is libcrypto's`() throws {
        let reference = try Test::Test.Differential.Libcrypto(.md5)
        print("md5: \(Self.count) inputs, seed \(Self.seed)")
        try Test::Test.Differential.check(Test::Test.Property(count: Cardinal(Self.count), seed: Self.seed), block: 64) { input in
            var pieces = IETF.RFC.`1321`.MD5.Hasher()
            let split = input.first.map { Int($0.bitPattern) % input.count } ?? 0
            pieces.update(Array(input.prefix(split)))
            pieces.update(Array(input.dropFirst(split)))
            let digest = Self.bytes(IETF.RFC.`1321`.MD5.digest(input))
            let joined = Self.bytes(pieces.finalize())
            return joined == digest ? digest : joined
        } against: { (input: [Byte]) throws(Test::Test.Differential.Libcrypto.Error) in
            try reference(input)
        }
    }
}
