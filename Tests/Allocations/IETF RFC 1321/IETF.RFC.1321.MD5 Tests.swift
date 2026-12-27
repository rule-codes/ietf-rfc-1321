#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_1321
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.1321.MD5.digest(_:)`() {
            let text = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            Self.record("IETF.RFC.`1321`.MD5.digest(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`1321`.MD5.digest(text))
            }
        }

        @Test
        func `IETF.RFC.1321.MD5.Hasher.update(_:)`() {
            let text = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            var hasher = IETF.RFC.`1321`.MD5.Hasher()
            Self.record("IETF.RFC.`1321`.MD5.Hasher.update(_:)", expected: 0) {
                hasher.update(text)
            }
            Benchmark.consume(hasher.finalize())
        }

        @Test
        func `IETF.RFC.1321.MD5.digest(_:) of a span`() {
            let text = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            Self.record("IETF.RFC.`1321`.MD5.digest(_: Span.Raw)", expected: 0) {
                Benchmark.consume(unsafe IETF.RFC.`1321`.MD5.digest(text.span.bytes))
            }
        }

        @Test
        func `IETF.RFC.1321.MD5.Hasher.update(_:) of a span`() {
            let text = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            var hasher = IETF.RFC.`1321`.MD5.Hasher()
            Self.record("IETF.RFC.`1321`.MD5.Hasher.update(_: Span.Raw)", expected: 0) {
                unsafe hasher.update(text.span.bytes)
            }
            Benchmark.consume(hasher.finalize())
        }

        @Test
        func `IETF.RFC.1321.Digest.span`() {
            let digest = IETF.RFC.`1321`.MD5.digest([])
            Self.record("IETF.RFC.`1321`.Digest.span", expected: 0) {
                Benchmark.consume(digest.span.count)
            }
        }
    }
#endif
