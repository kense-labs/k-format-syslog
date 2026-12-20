namespace format_syslog_core;

import std;

fn parse_pri(s: const u8[:]) -> i64, i64, bool {
    if s.len < 4 || s[0] != 60 {
        return 0, 0, false;
    }
    var i:      i64 = 1;
    var acc:    i64 = 0;
    var digits: i64 = 0;
    while i < s.len && s[i] >= 48 && s[i] <= 57 && digits < 4 {
        acc = acc * 10 + (s[i] as i64 - 48);
        digits += 1;
        i += 1;
    }
    if digits == 0 || i >= s.len || s[i] != 62 {
        return 0, 0, false;
    }
    return acc, i + 1, true;
}
