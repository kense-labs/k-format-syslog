import std;
import format_syslog from "..";

fn main() {
    var ev = format_syslog::SyslogEvent { .. };
    assert(format_syslog::parse_event("<165>1 2026-12-20T00:00:00Z node1 app1 started ok", ev) == 0);
    assert(ev.facility == 20 && ev.severity == 5 && ev.version == 1 && ev.host[..] == "node1" && ev.msg[..] == "started ok");

    // PRI > 191 rejected
    let rc_p = format_syslog::parse_event("<192>1 2026-12-20T00:00:00Z node1 app1 bad", ev);
    assert(rc_p == 1 && format_syslog::syslog_diagnostic(rc_p) == "invalid_pri");

    // Malformed PRI, bad version & diagnostics
    assert(format_syslog::parse_event("bad", ev) == 1);
    assert(format_syslog::parse_event("<12a>1 ts host app msg", ev) == 1);
    assert(format_syslog::parse_event("<165>2 ts host app msg", ev) == 2);
    assert(format_syslog::syslog_diagnostic(2) == "unsupported_version");
    assert(format_syslog::syslog_diagnostic(3) == "malformed_header");

    // encode_pri, severity_name, format_event round-trip
    assert(format_syslog::encode_pri(20, 5) == 165);
    assert(format_syslog::encode_pri(24, 0) == -1);
    assert(format_syslog::severity_name(5) == "notice");
    assert(format_syslog::severity_name(9) == "unknown");
    let ev_out = format_syslog::SyslogEvent { facility: 20, severity: 5, version: 1, host: "node1", msg: "started ok" };
    var wire: u8[..255] = "";
    assert(format_syslog::format_event(ev_out, "2026Z", "app1", wire) == 0);
    var rt = format_syslog::SyslogEvent { .. };
    assert(format_syslog::parse_event(wire[..], rt) == 0 && rt.facility == 20 && rt.severity == 5 && rt.host[..] == "node1" && rt.msg[..] == "started ok");

    print("E2E OK");
}
