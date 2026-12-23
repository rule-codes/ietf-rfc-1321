public import Byte
public import Standard_Library_Extensions_Span

extension IETF.RFC.`1321` {

    // SAFETY: MD5 is broken and unfit for security (RFC 6151): two texts with one digest are made in seconds.
    // It is here for old formats that are defined over it, such as UUID version 3. Use SHA-256 for anything new.
    public enum MD5 {}
}

extension IETF.RFC.`1321`.MD5 {

    public static let digestLength = 16

    public static func digest(_ bytes: borrowing Span.Raw) -> IETF.RFC.`1321`.Digest {
        var hasher = Hasher()
        hasher.update(bytes)
        return hasher.finalize()
    }

    public static func digest(_ bytes: [Byte]) -> IETF.RFC.`1321`.Digest {
        unsafe digest(bytes.span.bytes)
    }
}
