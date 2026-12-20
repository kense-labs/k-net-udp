import std;
import net_udp from "..";
import net;
import os;
fn run_socket(role: const u8[:], addr: const u8[:]) {
    let left = role == "left";
    assert(left || role == "right");
    let local:  i32 = if left { 19081 } else { 19082 };
    let remote: i32 = if left { 19082 } else { 19081 };
    var sock = net_udp::Socket { .. };
    assert(net_udp::adopt(1, remote, addr, remote, sock) == 5 && sock.handle == 0);
    assert(net_udp::adopt(1, local, addr, remote, sock) == 0);
    assert(net_udp::adopt(1, local, addr, remote, sock) == 2);
    var msg = str("keep");
    if left {
        assert(net_udp::recv_message(sock, 32, 50, msg) == 3 && msg[..] == "keep");
        assert(net_udp::send_message(sock, "0123456789") == 0);
        assert(net_udp::send_message(sock, "K\x00UDP") == 0);
        assert(net_udp::stop_sending(sock) == 0);
        assert(net_udp::send_message(sock, "after") == 2);
        assert(net_udp::recv_message(sock, 16, 4000, msg) == 0 && msg[..] == "received");
    } else {
        assert(net_udp::recv_message(sock, 4, 4000, msg) == 4 && msg[..] == "keep");
        assert(net_udp::recv_message(sock, 5, 4000, msg) == 0 && msg[..] == "K\x00UDP");
        assert(net_udp::send_message(sock, "received") == 0);
    }
    assert(net_udp::disconnect(sock) && !net_udp::disconnect(sock));
    assert(net_udp::recv_message(sock, 32, 0, msg) == 2);
    write_stderr(str("PASS UDP ", role, " peer ", addr, "\n"));
}
fn main() {
    let av = args();
    if av.len == 4 && av[1] == "--activated" { run_socket(av[2], if av[3] == "v6" { "::1" } else { av[3] }); return; }
    var endpoint = net_udp::Endpoint { .. };
    assert(net_udp::endpoint("::1", 53, endpoint) && endpoint.size == 16 && endpoint.ip[15] == 1);
    assert(!net_udp::endpoint("1::2::3", 53, endpoint) && endpoint.size == 16);
    assert(!net_udp::endpoint("localhost", 53, endpoint));
    assert(!net_udp::endpoint("127.0.0.1", 0, endpoint));
    assert(net_udp::endpoint("127.0.0.1", 65535, endpoint) && endpoint.ip[0] == 127 && endpoint.ip[15] == 0);
    var socket = net_udp::Socket { .. };
    var first = str("old"); var second = str("separate");
    assert(net_udp::adopt(0, 80, "127.0.0.1", 80, socket) == 1);
    assert(net_udp::recv_message(socket, 10, 100, first) == 2 && first[..] == "old");
    assert(net_udp::deliver("abc", 2, 4, second) == 4 && second[..] == "separate");
    assert(net_udp::deliver("abc", 3, 4, first) == 0 && first[..] == "abc");
    assert(net_udp::deliver("", 3, 4, second) == 0 && second.len == 0);
    assert(net_udp::udp_diagnostic(4) == "datagram too large");
    assert(net_udp::udp_diagnostic(5) == "socket error");
    // Exercise adopt, send_message, recv_message, stop_sending, and disconnect on loopback sockets.
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l);
    let lp = net::local_port(l);
    let c = net::connect_tcp("127.0.0.1", lp, 1000); assert(c > 0);
    let peer = net::accept(l, 1000); assert(peer > 0);
    var s1 = net_udp::Socket { .. }; var s2 = net_udp::Socket { .. };
    assert(net_udp::adopt(c, net::local_port(c), "127.0.0.1", lp, s1) == 0);
    assert(net_udp::adopt(peer, lp, "127.0.0.1", net::local_port(c), s2) == 0);
    var m = str("");
    assert(net_udp::recv_message(s1, 32, 10, m) == 3);
    assert(net_udp::send_message(s1, "hello") == 0);
    assert(net_udp::recv_message(s2, 16, 1000, m) == 0 && m[..] == "hello");
    assert(net_udp::stop_sending(s1) == 0 && net_udp::send_message(s1, "after") == 2);
    assert(net_udp::disconnect(s1) && !net_udp::disconnect(s1) && net_udp::disconnect(s2));
    print("E2E OK");
}
