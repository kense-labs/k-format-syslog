namespace format_syslog_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn find_space(s: const u8[:], start: i64) -> i64 {
    var i = start;
    while i < s.len {
        if s[i] == 32 {
            return i;
        }
        i += 1;
    }
    return -1;
}

inline fn append_u64_small(out: u8[..255]&, v: i64) {
    if v >= 100 {
        out.push((48 + (v / 100)) as u8);
        out.push((48 + ((v / 10) % 10)) as u8);
        out.push((48 + (v % 10)) as u8);
    } else if v >= 10 {
        out.push((48 + (v / 10)) as u8);
        out.push((48 + (v % 10)) as u8);
    } else {
        out.push((48 + v) as u8);
    }
}

inline fn parse_pri(s: const u8[:]) -> i64, i64, bool {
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
