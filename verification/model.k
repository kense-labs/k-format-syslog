import std;
import format_syslog from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for pri_i in 4 {
        for ver_ok in 2 {
            for fields_ok in 2 {
                let pri_s = if pri_i == 0 { "0" } else if pri_i == 1 { "34" } else if pri_i == 2 { "191" } else { "200" };
                let pri_v = if pri_i == 0 { 0 } else if pri_i == 1 { 34 } else if pri_i == 2 { 191 } else { 200 };
                var s = str("<");
                s.append(pri_s);
                s.append(">");
                s.append(if ver_ok == 1 { "1 " } else { "2 " });
                s.append(if fields_ok == 1 { "2026Z srv1 daemon ok" } else { "incomplete" });
                let expected = pri_i < 3 && ver_ok == 1 && fields_ok == 1;
                var ev = format_syslog::SyslogEvent { .. };
                let rc = format_syslog::parse_event(s[..], ev);
                let actual = rc == 0;
                let post = if expected {
                    ev.facility == pri_v / 8 && ev.severity == pri_v % 8 && ev.host[..] == "srv1"
                } else {
                    ev.version == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
