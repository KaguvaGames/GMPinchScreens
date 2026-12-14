// From pinches to a field: every device works it out by itself from the same records
#include "gps_core.h"
#include <algorithm>
#include <cmath>

namespace gps {
namespace {

struct Place { double x = 0, y = 0; int turn = 0; }; // where the screen's own left top corner lies

// The screen's own direction or point, turned against the clock (y goes down)
void turn(double& x, double& y, int quarters) {
    for (int i = 0; i < (quarters & 3); ++i) {
        const double t = x;
        x = y;
        y = -t;
    }
}
void edge_normal(int edge, double& x, double& y) {
    x = edge == Right ? 1 : edge == Left ? -1 : 0;
    y = edge == Bottom ? 1 : edge == Top ? -1 : 0;
}
void edge_point(const Record& r, int edge, double pos, double& x, double& y) {
    x = edge == Right ? r.w : edge == Left ? 0 : pos;
    y = edge == Bottom ? r.h : edge == Top ? 0 : pos;
}
struct Box { double x0, y0, x1, y1; };
Box box(const Record& r, const Place& p) {
    double x = r.w, y = r.h;
    turn(x, y, p.turn);
    return {std::min(p.x, p.x + x), std::min(p.y, p.y + y), std::max(p.x, p.x + x), std::max(p.y, p.y + y)};
}
bool covers(const Box& a, const Box& b) {
    const double w = std::min(a.x1, b.x1) - std::max(a.x0, b.x0), h = std::min(a.y1, b.y1) - std::max(a.y0, b.y0);
    if (w <= 0 || h <= 0) return false;
    const double small = std::min((a.x1 - a.x0) * (a.y1 - a.y0), (b.x1 - b.x0) * (b.y1 - b.y0));
    return w * h > small * 0.15; // thumbs are not exact
}
// Screen b beside screen a, so that the two fingers were at the same height
Place beside(const Record& a, const Place& pa, int ea, double posa, const Record& b, int eb, double posb) {
    Place p;
    p.turn = (pa.turn + ea - eb + 2) & 3;
    double ax, ay, nx, ny, bx, by;
    edge_point(a, ea, posa, ax, ay);
    turn(ax, ay, pa.turn);
    edge_normal(ea, nx, ny);
    turn(nx, ny, pa.turn);
    edge_point(b, eb, posb, bx, by);
    turn(bx, by, p.turn);
    const double gap = a.bezel + b.bezel;
    p.x = pa.x + ax + nx * gap - bx;
    p.y = pa.y + ay + ny * gap - by;
    return p;
}

} // namespace

Field make_field(const std::vector<const Record*>& all, uint32_t me) {
    std::map<uint32_t, const Record*> who;
    for (const Record* r : all) who[r->id] = r;
    Field f;
    if (!who.count(me)) return f;

    // links that both ends have, newest first
    std::vector<Link> links;
    for (const auto& [id, r] : who)
        for (const Link& l : r->links) {
            if (l.a != id) continue;
            const auto o = who.find(l.b);
            if (o == who.end() || r->epoch != l.a_epoch || o->second->epoch != l.b_epoch) continue;
            if (std::find(o->second->links.begin(), o->second->links.end(), l) != o->second->links.end()) links.push_back(l);
        }
    std::sort(links.begin(), links.end(), [](const Link& x, const Link& y) {
        if (x.stamp != y.stamp) return x.stamp > y.stamp;
        return x.a != y.a ? x.a < y.a : x.b < y.b;
    });

    // each device starts as a group of its own; a link joins two groups
    std::map<uint32_t, uint32_t> group;
    std::map<uint32_t, Place> at;
    for (const auto& [id, r] : who) { group[id] = id; at[id] = {}; }
    for (const Link& l : links) {
        const uint32_t ga = group[l.a], gb = group[l.b];
        if (ga == gb) continue; // they lie beside each other already
        const Place want = beside(*who[l.a], at[l.a], l.a_edge, l.a_pos, *who[l.b], l.b_edge, l.b_pos), is = at[l.b];
        std::map<uint32_t, Place> moved;
        for (const auto& [id, g] : group) {
            if (g != gb) continue;
            double x = at[id].x - is.x, y = at[id].y - is.y;
            turn(x, y, want.turn - is.turn);
            moved[id] = {want.x + x, want.y + y, (at[id].turn + want.turn - is.turn) & 3};
        }
        bool crash = false;
        for (const auto& [id, p] : moved)
            for (const auto& [other, g] : group)
                if (g == ga && covers(box(*who[id], p), box(*who[other], at[other]))) crash = true;
        if (crash) { f.dropped.push_back(l); continue; }
        for (const auto& [id, p] : moved) { at[id] = p; group[id] = ga; }
    }

    // the one that is in a field for the longest time is the host
    const uint32_t mine = group[me];
    const auto age = [&](uint32_t id) { const uint32_t s = who[id]->since; return s == 0 ? UINT32_MAX : s; };
    for (const auto& [id, g] : group)
        if (g == mine && (f.host == 0 || age(id) < age(f.host))) f.host = id;

    // up is up on the host's screen, and the left top corner is 0, 0
    const int back = -at[f.host].turn;
    double x0 = 1e30, y0 = 1e30, x1 = -1e30, y1 = -1e30;
    for (const auto& [id, g] : group) {
        if (g != mine) continue;
        Place p = at[id];
        turn(p.x, p.y, back);
        p.turn = (p.turn + back) & 3;
        const Box b = box(*who[id], p);
        Screen s;
        s.id = id;
        s.x = b.x0; s.y = b.y0; s.w = b.x1 - b.x0; s.h = b.y1 - b.y0;
        s.turn = p.turn;
        x0 = std::min(x0, b.x0); y0 = std::min(y0, b.y0); x1 = std::max(x1, b.x1); y1 = std::max(y1, b.y1);
        if (id == f.host) f.screens.insert(f.screens.begin(), s);
        else f.screens.push_back(s);
    }
    f.w = x1 - x0;
    f.h = y1 - y0;
    for (Screen& s : f.screens) { s.x -= x0; s.y -= y0; }
    for (Screen& s : f.screens)
        for (const Screen& o : f.screens) {
            if (s.id == o.id) continue;
            const double gap = who[s.id]->bezel + who[o.id]->bezel + 2;
            const double w = std::min(s.x + s.w, o.x + o.w) - std::max(s.x, o.x), h = std::min(s.y + s.h, o.y + o.h) - std::max(s.y, o.y);
            if ((w > 5 && h > -gap) || (h > 5 && w > -gap)) s.beside.push_back(o.id);
        }
    return f;
}

} // namespace gps
