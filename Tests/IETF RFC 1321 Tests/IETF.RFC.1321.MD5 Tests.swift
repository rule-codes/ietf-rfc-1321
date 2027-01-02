import Byte
import IETF_RFC_1321
import Testing

@Suite
struct `IETF.RFC.1321.MD5 Tests` {
    static let suite: [(String, String)] = [
        ("", "d41d8cd98f00b204e9800998ecf8427e"),
        ("a", "0cc175b9c0f1b6a831c399e269772661"),
        ("abc", "900150983cd24fb0d6963f7d28e17f72"),
        ("message digest", "f96b697d7cb7938d525a2f31aaf161d0"),
        ("abcdefghijklmnopqrstuvwxyz", "c3fcd3d76192e4007dfb496cca67e13b"),
        ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789", "d174ab98d277d9f5a5611c2c9f419d9f"),
        (
            "12345678901234567890123456789012345678901234567890123456789012345678901234567890",
            "57edf4a22be3c955ac49da2e2107b67a"
        ),
    ]

    static let lengths: [(Int, String)] = [
        (55, "ef1772b6dff9a122358552954ad0df65"),
        (56, "3b0c8ac703f828b04c6c197006d17218"),
        (57, "652b906d60af96844ebd21b674f35e93"),
        (63, "b06521f39153d618550606be297466d5"),
        (64, "014842d480b571495a4a0363793f7367"),
        (65, "c743a45e0d2e6a95cb859adae0248435"),
        (119, "8a7bd0732ed6a28ce75f6dabc90e1613"),
        (120, "5f61c0ccad4cac44c75ff505e1f1e537"),
        (128, "e510683b3f5ffe4093d021808bc6ff70"),
        (1000, "cabe45dcc9ae5b66ba86600cca6b8ba8"),
    ]

    static let message = (0..<150).map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0 &* 31)) }

    @Test(arguments: suite)
    func `The seven texts of appendix A.5 have the digests the RFC states`(_ vector: (String, String)) {
        #expect(IETF.RFC.`1321`.MD5.digest([Byte](bitPatterns: vector.0.utf8)).hex == vector.1)
        #expect(IETF.RFC.`1321`.MD5.digest(vector.0.utf8.span.bytes).hex == vector.1)
    }

    @Test(arguments: lengths)
    func `The digest of repeated a is right at each padding boundary`(_ vector: (Int, String)) {
        let text = [Byte](repeating: Byte(bitPattern: 0x61), count: vector.0)
        #expect(IETF.RFC.`1321`.MD5.digest(text).hex == vector.1)
    }

    @Test
    func `Every split of a text in two gives the digest of the whole text`() {
        let whole = IETF.RFC.`1321`.MD5.digest(Self.message)
        #expect(whole.hex == "5e3a07935efe45d1ea6f7e85899c4ddd")
        for split in 0...Self.message.count {
            var hasher = IETF.RFC.`1321`.MD5.Hasher()
            hasher.update(Array(Self.message[..<split]))
            hasher.update(Array(Self.message[split...]))
            #expect(hasher.finalize() == whole)
        }
    }

    @Test
    func `Pieces of any one size give the digest of the whole text`() {
        let whole = IETF.RFC.`1321`.MD5.digest(Self.message)
        for size in 1...Self.message.count {
            var hasher = IETF.RFC.`1321`.MD5.Hasher()
            for start in stride(from: 0, to: Self.message.count, by: size) {
                hasher.update(Array(Self.message[start..<min(start + size, Self.message.count)]))
            }
            #expect(hasher.finalize() == whole)
        }
    }

    @Test
    func `A hasher goes on after a digest was taken from it`() {
        var hasher = IETF.RFC.`1321`.MD5.Hasher()
        #expect(hasher.finalize().hex == "d41d8cd98f00b204e9800998ecf8427e")
        hasher.update("a".utf8.span.bytes)
        #expect(hasher.finalize().hex == "0cc175b9c0f1b6a831c399e269772661")
        hasher.update("bc".utf8.span.bytes)
        #expect(hasher.finalize().hex == "900150983cd24fb0d6963f7d28e17f72")
    }

    @Test
    func `A digest has the length the type states`() {
        #expect(IETF.RFC.`1321`.MD5.digest([]).span.count == IETF.RFC.`1321`.MD5.digestLength)
    }
}
