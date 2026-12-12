import std;
import net_udp from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var index = 0;
    let hosts = ["127.0.0.1", "192.0.2.1", "::1", "2001:db8::9", "010.0.0.1", "1::2::3", "256.1.1.1", ""];
    let ports = [-1, 0, 1, 53, 1024, 65534, 65535, 65536];
    let first = [127, 192, 0, 32];
    for i in 0..8 {
        for p in ports {
            var ep = net_udp::Endpoint { port: 42, .. };
            ep.ip[0] = 88;
            let ok = net_udp::endpoint(hosts[i], p as i32, ep);
            let valid = i < 4 && p > 0 && p < 65536;
            let size = if i < 2 { 4 } else { 16 };
            let post = if valid { ep.port == p && ep.size == size && ep.ip[0] == first[i] && ep.ip[size - 1] == (if i == 3 { 9 } else { 1 }) } else { ep.port == 42 && ep.size == 0 && ep.ip[0] == 88 };
            law(index, valid, ok, post);
            index += 1;
        }
    }
    var data = str("");
    for j in 0..65528 { data.push((j % 251) as u8); }
    for size in [4, 16] {
        let top = if size == 4 { 65507 } else { 65527 };
        for limit in [-1, 0, 1, 2, 5, top - 1, top, top + 1] {
            for n in [0, 1, 2, 5, 6, top - 1, top, top + 1] {
                var out = str("keep");
                let rc = net_udp::deliver(data[..n], limit, size, out);
                let expected = if limit < 1 || limit > top { 1 } else if n > limit { 4 } else { 0 };
                law(index, expected == 0, rc == 0, rc == expected && (if expected == 0 { out[..] == data[..n] } else { out[..] == "keep" }));
                index += 1;
            }
        }
    }
}
