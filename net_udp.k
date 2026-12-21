namespace net_udp;
import std;
import net;
import .internal.udp_ip;

struct Endpoint { ip: u8[16] = [0; 16], size: i64 = 0, port: i32 = 0 }
struct Socket { handle: i64 = 0, local: i32 = 0, peer: Endpoint = Endpoint { .. }, sending: bool = false }
inline fn udp_diagnostic(code: i64) -> const u8[:] {
    if code == 0 { return "ok"; }
    if code == 1 { return "invalid endpoint or limits"; }
    if code == 2 { return "closed or unavailable direction"; }
    if code == 3 { return "timeout or would block"; }
    if code == 4 { return "datagram too large"; }
    return "socket error";
}
inline fn endpoint(host: const u8[:], port: i32, out: Endpoint&) -> bool {
    if host.len == 0 || host.len > 39 || port <= 0 || port > 65535 { return false; }
    var tmp = Endpoint { port: port, .. };
    tmp.size = udp_ip::parse(host, tmp.ip);
    if tmp.size == 0 { return false; }
    out = tmp;
    return true;
}
// Ownership transfers only on success. Caller supplies a connected UDP socket
// and the peer used to connect it. The runtime can inspect the local port only.
inline fn adopt(handle: i64, local: i32, host: const u8[:], port: i32, out: Socket&) -> i64 {
    if out.handle != 0 { return 2; }
    var peer = Endpoint { .. };
    if handle < 1 || handle > 2147483648 || local < 1 || local > 65535 || !endpoint(host, port, peer) { return 1; }
    if net::local_port(handle) != local { return 5; }
    out = Socket { handle, local, peer, true };
    return 0;
}
inline fn stop_sending(s: Socket&) -> i64 {
    if s.handle <= 0 || !s.sending { return 2; }
    if !net::shutdown_write(s.handle) { return 5; }
    s.sending = false;
    return 0;
}
inline fn disconnect(s: Socket&) -> bool {
    if s.handle <= 0 { return false; }
    net::close(s.handle);
    s = Socket { .. };
    return true;
}
inline fn max_payload(size: i64) -> i64 {
    return if size == 4 { 65507 } else if size == 16 { 65527 } else { 0 };
}
inline fn send_message(s: const Socket&, payload: const u8[:]) -> i64 {
    if s.handle <= 0 || !s.sending { return 2; }
    if payload.len == 0 { return 1; }
    if payload.len > max_payload(s.peer.size) { return 4; }
    let sent = net::write_some(s.handle, payload);
    if sent == 0 { return 3; }
    return if sent == payload.len { 0 } else { 5 };
}
inline fn deliver(payload: const u8[:], limit: i64, size: i64, out: u8[>..]&) -> i64 {
    if limit < 1 || limit > max_payload(size) { return 1; }
    if payload.len > limit { return 4; }
    out = str(payload);
    return 0;
}
inline fn recv_message(s: const Socket&, limit: i64, timeout: i32, out: u8[>..]&) -> i64 {
    if s.handle <= 0 { return 2; }
    if timeout < 0 || timeout > 60000 || limit < 1 || limit > max_payload(s.peer.size) { return 1; }
    let ready = net::poll_read(s.handle, timeout);
    if ready == 0 { return 3; }
    if ready != 1 { return 5; }
    var data = str("");
    let n = net::read_some(s.handle, data, limit + 1);
    if n == -2 { return 3; }
    if n < 0 { return 5; }
    return deliver(data, limit, s.peer.size, out);
}
