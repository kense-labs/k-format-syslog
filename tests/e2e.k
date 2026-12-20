import std;
import format_syslog from "..";

fn main() {
    var ev = format_syslog::SyslogEvent { .. };
    assert(format_syslog::parse_event("<165>1 2026-12-20T00:00:00Z node1 app1 started ok", ev) == 0);
    assert(ev.facility == 20 && ev.severity == 5 && ev.version == 1 && ev.host[..] == "node1" && ev.msg[..] == "started ok");

    // PRI > 191 rejected
    let rc_p = format_syslog::parse_event("<192>1 2026-12-20T00:00:00Z node1 app1 bad", ev);
    assert(rc_p == 1 && format_syslog::syslog_diagnostic(rc_p) == "invalid_pri");
    print("E2E OK");
}
