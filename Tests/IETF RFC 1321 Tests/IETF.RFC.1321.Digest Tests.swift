import Byte
import Foundation
import IETF_RFC_1321
import Testing

@Suite
struct `IETF.RFC.1321.Digest Tests` {
    static let digest = IETF.RFC.`1321`.MD5.digest("abc".utf8.span.bytes)

    @Test
    func `A digest read from its hex is the same digest`() {
        #expect(IETF.RFC.`1321`.Digest(hex: "900150983cd24fb0d6963f7d28e17f72") == Self.digest)
        #expect(IETF.RFC.`1321`.Digest(hex: Self.digest.hex)?.hashValue == Self.digest.hashValue)
    }

    @Test(arguments: [
        "", "900150983CD24FB0D6963F7D28E17F72", "900150983cd24fb0d6963f7d28e17f7", "900150983cd24fb0d6963f7d28e17f7200",
        "g00150983cd24fb0d6963f7d28e17f72",
    ])
    func `Text that is not 32 lowercase hex digits is no digest`(_ text: String) {
        #expect(IETF.RFC.`1321`.Digest(hex: text) == nil)
    }

    @Test
    func `A digest that differs in any one byte is another digest`() {
        #expect(IETF.RFC.`1321`.Digest(bytes: Self.digest.bytes) == Self.digest)
        for position in Self.digest.bytes.indices {
            var bytes = Self.digest.bytes
            bytes[position] = Byte(bitPattern: bytes[position].bitPattern ^ 0x01)
            #expect(IETF.RFC.`1321`.Digest(bytes: bytes) != Self.digest)
        }
    }

    @Test
    func `The span of a digest holds its bytes in order`() {
        #expect(Self.digest.span.count == 16)
        #expect(Self.digest.span[0] == Byte(bitPattern: 0x90))
        #expect(Self.digest.span[15] == Byte(bitPattern: 0x72))
    }

    @Test
    func `A digest is coded as its hex, and text that is no digest is refused`() throws {
        let coded = try JSONEncoder().encode([Self.digest])
        #expect(String(decoding: coded, as: UTF8.self) == "[\"900150983cd24fb0d6963f7d28e17f72\"]")
        #expect(try JSONDecoder().decode([IETF.RFC.`1321`.Digest].self, from: coded) == [Self.digest])
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([IETF.RFC.`1321`.Digest].self, from: Data("[\"abc\"]".utf8))
        }
    }
}
