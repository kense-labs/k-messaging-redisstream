namespace messaging_redisstream;

import std;
import net;

inline fn bulk(b: u8[>..]&, s: const u8[:]) { format(b, "$", s.len, "\r\n", s, "\r\n"); }
inline fn receive_bulk(s: const u8[:], limit: i64, out: u8[>..]&) -> i64 {
    if !starts_with(s, "$") { return -1; }
    let size, data, found = split_once(s[1..], "\r\n"); if !found { return -1; }
    let n, ok = parse_int(size); if !ok || n < 0 || n > limit || data.len - 2 < n || data[n..n + 2] != "\r\n" { return -1; }
    out.append(data[..n]); return size.len + 5 + n;
}

inline fn parse_entry(s: const u8[:], stream: const u8[:], limit: i64, out: u8[>..]&) -> bool {
    var pre = str("*1\r\n*2\r\n"); bulk(pre, stream); pre.append("*1\r\n*2\r\n");
    if !starts_with(s, pre) { return false; }
    var id = str(""); var key = str(""); var value = str("");
    let a = receive_bulk(s[pre.len..], 64, id); if a < 0 || !starts_with(s[pre.len + a..], "*2\r\n") { return false; }
    let pos = pre.len + a + 4; let b = receive_bulk(s[pos..], 255, key); if b < 0 { return false; }
    let n = receive_bulk(s[pos + b..], limit, value); if n < 0 || pos + b + n != s.len { return false; }
    bulk(out, id); bulk(out, key); bulk(out, value); return true;
}
inline fn read_group(sock: i64, group: const u8[:], consumer: const u8[:], stream: const u8[:], limit: i64, out: u8[>..]&) -> bool {
    var b = str("*9\r\n"); for arg in ["XREADGROUP", "GROUP", group, consumer, "COUNT", "1", "STREAMS", stream, ">"] { bulk(b, arg); }
    if net::write(sock, b) != b.len { return false; }
    var data: u8[>..] = []; while data.len < 65536 { if net::read(sock, data, 1024) <= 0 { return false; }
        if parse_entry(data, stream, limit, out) { return true; } } return false;
}
