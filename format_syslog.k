namespace format_syslog;

import std;
import .internal.format_syslog_core;

struct SyslogEvent {
    facility: i64       = 0,
    severity: i64       = 0,
    version:  i64       = 0,
    host:     u8[..47]  = "",
    msg:      u8[..127] = "",
}

inline fn syslog_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_pri"; }
    if rc == 2 { return "unsupported_version"; }
    return "malformed_header";
}

inline fn parse_event(line: const u8[:], out: SyslogEvent&) -> i64 {
    out = SyslogEvent { .. };
    let pri, after_pri, ok_p = format_syslog_core::parse_pri(line);
    if !ok_p {
        return 1;
    }
    if pri < 0 || pri > 191 {
        return 1;
    }
    if after_pri + 2 > line.len || line[after_pri] != 49 || line[after_pri + 1] != 32 {
        return 2;
    }
    // RFC 5424: "<PRI>1 TIMESTAMP HOST APP MSG"
    let rest = format_syslog_core::_k_sub(line[..], after_pri + 2, line.len);
    let _ts, r1, ok1 = split_once(rest, ' ');
    if !ok1 { return 3; }
    let host, r2, ok2 = split_once(r1, ' ');
    if !ok2 || host.len == 0 || host.len > 47 { return 3; }
    let _app, msg, ok3 = split_once(r2, ' ');
    if !ok3 || msg.len > 127 { return 3; }
    out = SyslogEvent {
        facility: pri >> 3,
        severity: pri & 7,
        version:  1,
        host:     host,
        msg:      msg,
    };
    return 0;
}
