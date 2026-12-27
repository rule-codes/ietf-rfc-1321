public import Byte
public import Standard_Library_Extensions_Span

extension IETF.RFC.`1321`.MD5 {
    public struct Hasher: Sendable {
        var a: UInt32 = 0x6745_2301
        var b: UInt32 = 0xefcd_ab89
        var c: UInt32 = 0x98ba_dcfe
        var d: UInt32 = 0x1032_5476
        var block = InlineArray<64, UInt8>(repeating: 0)
        var pending = 0
        var length: UInt64 = 0

        public init() {}
    }
}

extension IETF.RFC.`1321`.MD5.Hasher {
    private static let sines: InlineArray<64, UInt32> = [
        0xd76a_a478, 0xe8c7_b756, 0x2420_70db, 0xc1bd_ceee, 0xf57c_0faf, 0x4787_c62a, 0xa830_4613, 0xfd46_9501,
        0x6980_98d8, 0x8b44_f7af, 0xffff_5bb1, 0x895c_d7be, 0x6b90_1122, 0xfd98_7193, 0xa679_438e, 0x49b4_0821,
        0xf61e_2562, 0xc040_b340, 0x265e_5a51, 0xe9b6_c7aa, 0xd62f_105d, 0x0244_1453, 0xd8a1_e681, 0xe7d3_fbc8,
        0x21e1_cde6, 0xc337_07d6, 0xf4d5_0d87, 0x455a_14ed, 0xa9e3_e905, 0xfcef_a3f8, 0x676f_02d9, 0x8d2a_4c8a,
        0xfffa_3942, 0x8771_f681, 0x6d9d_6122, 0xfde5_380c, 0xa4be_ea44, 0x4bde_cfa9, 0xf6bb_4b60, 0xbebf_bc70,
        0x289b_7ec6, 0xeaa1_27fa, 0xd4ef_3085, 0x0488_1d05, 0xd9d4_d039, 0xe6db_99e5, 0x1fa2_7cf8, 0xc4ac_5665,
        0xf429_2244, 0x432a_ff97, 0xab94_23a7, 0xfc93_a039, 0x655b_59c3, 0x8f0c_cc92, 0xffef_f47d, 0x8584_5dd1,
        0x6fa8_7e4f, 0xfe2c_e6e0, 0xa301_4314, 0x4e08_11a1, 0xf753_7e82, 0xbd3a_f235, 0x2ad7_d2bb, 0xeb86_d391,
    ]

    private static let rotations: InlineArray<16, UInt32> = [
        7, 12, 17, 22,
        5, 9, 14, 20,
        4, 11, 16, 23,
        6, 10, 15, 21,
    ]

    public mutating func update(_ bytes: borrowing Span.Raw) {
        let count = bytes.byteCount
        length &+= UInt64(truncatingIfNeeded: count)
        var offset = 0
        if pending > 0 {
            offset = min(64 &- pending, count)
            keep(bytes, from: 0, to: offset)
            guard pending == 64 else { return }
            compressBlock()
        }
        while count &- offset >= 64 {
            compress(bytes, at: offset)
            offset &+= 64
        }
        keep(bytes, from: offset, to: count)
    }

    public mutating func update(_ bytes: [Byte]) {
        unsafe update(bytes.span.bytes)
    }

    public func finalize() -> IETF.RFC.`1321`.Digest {
        var last = self
        last.pad()
        var bytes = InlineArray<16, Byte>(repeating: Byte(bitPattern: 0))
        for index in bytes.indices {
            let word =
                switch index / 4 {
                case 0: last.a
                case 1: last.b
                case 2: last.c
                default: last.d
                }
            bytes[index] = Byte(bitPattern: UInt8(truncatingIfNeeded: word >> (index % 4 &* 8)))
        }
        return IETF.RFC.`1321`.Digest(bytes: bytes)
    }

    private mutating func keep(_ bytes: borrowing Span.Raw, from start: Int, to end: Int) {
        var offset = start
        while offset < end {
            block[pending & 63] = unsafe bytes.unsafeLoad(fromByteOffset: offset, as: UInt8.self)
            pending &+= 1
            offset &+= 1
        }
    }

    private mutating func pad() {
        var index = pending & 63
        let fits = index < 56
        block[index] = 0x80
        while index < 63 {
            index += 1
            block[index] = 0
        }
        if !fits {
            compressBlock()
            block = InlineArray(repeating: 0)
        }
        let bits = length &* 8
        for index in 0..<8 {
            block[56 + index] = UInt8(truncatingIfNeeded: bits >> (index &* 8))
        }
        compressBlock()
    }

    private mutating func compressBlock() {
        let full = block
        compress(full.span.bytes, at: 0)
        pending = 0
    }

    private mutating func compress(_ bytes: borrowing Span.Raw, at start: Int) {
        let sines = Self.sines
        let rotations = Self.rotations
        var (w, x, y, z) = (a, b, c, d)
        for step in 0..<64 {
            let mixed: UInt32
            let word: Int
            switch step / 16 {
            case 0:
                mixed = (x & y) | (~x & z)
                word = step

            case 1:
                mixed = (x & z) | (y & ~z)
                word = (5 &* step &+ 1) & 15

            case 2:
                mixed = x ^ y ^ z
                word = (3 &* step &+ 5) & 15

            default:
                mixed = y ^ (x | ~z)
                word = (7 &* step) & 15
            }
            let input = unsafe bytes.unsafeLoadUnaligned(fromByteOffset: start &+ word &* 4, as: UInt32.self)
            let sum = w &+ mixed &+ input.littleEndian &+ sines[step]
            let rotation = rotations[step / 16 * 4 + step % 4]
            (w, x, y, z) = (z, x &+ ((sum << rotation) | (sum >> (32 &- rotation))), x, y)
        }
        a &+= w
        b &+= x
        c &+= y
        d &+= z
    }
}
