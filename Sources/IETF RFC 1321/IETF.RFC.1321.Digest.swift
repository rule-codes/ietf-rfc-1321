public import Byte

extension IETF.RFC.`1321` {

    public struct Digest: Sendable {
        public let bytes: InlineArray<16, Byte>

        public init(bytes: InlineArray<16, Byte>) {
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`1321`.Digest {

    public var span: Span<Byte> {
        @_lifetime(borrow self)
        borrowing get {
            bytes.span
        }
    }
}

extension IETF.RFC.`1321`.Digest: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        var difference: UInt8 = 0
        for index in 0..<16 {
            difference |= lhs.bytes[index].bitPattern ^ rhs.bytes[index].bitPattern
        }
        return difference == 0
    }
}

extension IETF.RFC.`1321`.Digest: Hashable {
    public func hash(into hasher: inout Swift.Hasher) {
        for index in bytes.indices {
            hasher.combine(bytes[index].bitPattern)
        }
    }
}

extension IETF.RFC.`1321`.Digest {

    public var hex: String {
        var digits = InlineArray<32, UInt8>(repeating: 0)
        for index in 0..<16 {
            let byte = bytes[index].bitPattern
            digits[index * 2] = Self.digit(byte >> 4)
            digits[index * 2 + 1] = Self.digit(byte & 0x0f)
        }
        return String(copying: unsafe UTF8Span(unchecked: digits.span, isKnownASCII: true))
    }

    public init?(hex: String) {
        var digits = hex.utf8.makeIterator()
        var bytes = InlineArray<16, Byte>(repeating: Byte(bitPattern: 0))
        for index in bytes.indices {
            guard let high = digits.next().flatMap(Self.value), let low = digits.next().flatMap(Self.value) else { return nil }
            bytes[index] = Byte(bitPattern: high << 4 | low)
        }
        guard digits.next() == nil else { return nil }
        self.init(bytes: bytes)
    }

    private static func digit(_ value: UInt8) -> UInt8 {
        value < 10 ? 0x30 &+ value : 0x61 &+ (value &- 10)
    }

    private static func value(_ digit: UInt8) -> UInt8? {
        switch digit {
        case 0x30...0x39: digit &- 0x30
        case 0x61...0x66: digit &- 0x61 &+ 10
        default: nil
        }
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`1321`.Digest: Codable {

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let text = try container.decode(String.self)
            guard let digest = Self(hex: text) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "not an MD5 digest: \(text)")
            }
            self = digest
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(hex)
        }
    }
#endif
