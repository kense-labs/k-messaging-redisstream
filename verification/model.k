import std;
import messaging_redisstream from "..";
import net;

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 64 { var b = str("*1\r\n*2\r\n$1\r\ns\r\n*1\r\n*2\r\n$3\r\n1-0\r\n*2\r\n$1\r\nk\r\n");
        let v = "abcdefg"[..i % 8]; messaging_redisstream::bulk(b, v); var out: u8[>..] = []; let ok = messaging_redisstream::parse_entry(b, "s", i / 8, out);
        let tail = str(v, "\r\n"); law(i, i % 8 <= i / 8, ok, if ok { ends_with(out, tail) } else { out.len == 0 }); }
}
