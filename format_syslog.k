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
    let pri, after_pri, ok_p = format_syslog_core::parse_pri(line);
    if !ok_p || pri < 0 || pri > 191 {
        out.facility = 0; out.severity = 0; out.version = 0; out.host = ""; out.msg = "";
        return 1;
    }
    if after_pri + 2 > line.len || line[after_pri] != 49 || line[after_pri + 1] != 32 {
        out.facility = 0; out.severity = 0; out.version = 0; out.host = ""; out.msg = "";
        return 2;
    }
    // RFC 5424: "<PRI>1 TIMESTAMP HOST APP MSG"
    let sp1 = format_syslog_core::find_space(line, after_pri + 2);
    if sp1 < 0 {
        out.facility = 0; out.severity = 0; out.version = 0; out.host = ""; out.msg = "";
        return 3;
    }
    let host_s = sp1 + 1;
    let sp2 = format_syslog_core::find_space(line, host_s);
    if sp2 < 0 || sp2 <= host_s || sp2 - host_s > 47 {
        out.facility = 0; out.severity = 0; out.version = 0; out.host = ""; out.msg = "";
        return 3;
    }
    let sp3 = format_syslog_core::find_space(line, sp2 + 1);
    if sp3 < 0 || line.len - (sp3 + 1) > 127 {
        out.facility = 0; out.severity = 0; out.version = 0; out.host = ""; out.msg = "";
        return 3;
    }
    out.facility = pri >> 3;
    out.severity = pri & 7;
    out.version = 1;
    out.host = line[host_s..sp2];
    out.msg = line[sp3 + 1..line.len];
    return 0;
}

inline fn encode_pri(facility: i64, severity: i64) -> i64 {
    if facility < 0 || facility > 23 || severity < 0 || severity > 7 {
        return -1;
    }
    return (facility << 3) | severity;
}

inline fn severity_name(severity: i64) -> const u8[:] {
    if severity == 0 { return "emerg"; }
    if severity == 1 { return "alert"; }
    if severity == 2 { return "crit"; }
    if severity == 3 { return "err"; }
    if severity == 4 { return "warning"; }
    if severity == 5 { return "notice"; }
    if severity == 6 { return "info"; }
    if severity == 7 { return "debug"; }
    return "unknown";
}

inline fn format_event(ev: SyslogEvent, ts: const u8[:], app: const u8[:], out: u8[..255]&) -> i64 {
    let pri = encode_pri(ev.facility, ev.severity);
    if pri < 0 {
        out = "";
        return 1;
    }
    if ev.host.len == 0 {
        out = "";
        return 3;
    }
    let pri_digits = if pri >= 100 { 3 } else if pri >= 10 { 2 } else { 1 };
    let total = 1 + pri_digits + 3 + ts.len + 1 + ev.host.len + 1 + app.len + 1 + ev.msg.len;
    if total > 255 {
        out = "";
        return 3;
    }
    out = "";
    out.push(60);
    format_syslog_core::append_u64_small(out, pri);
    out.append(">1 ");
    out.append(ts);
    out.push(32);
    out.append(ev.host[..]);
    out.push(32);
    out.append(app);
    out.push(32);
    out.append(ev.msg[..]);
    return 0;
}
