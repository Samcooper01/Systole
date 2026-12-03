// 2026-11-16: exact clock-scheduling bound. Input: edges.tsv lines "launch<TAB>capture<TAB>slack_ps" (worst setup slack at
// all-zero clock latency). With free per-node latencies L, the best achievable worst setup slack T* is the largest T with
// no negative loop under weights (slack - T): equal to the minimum mean slack over loops. Binary search on T with
// queue-based Bellman-Ford (a node relaxed through n edges means a negative loop). Prints T*, then the binding loop
// (each node and the edge slack into the next) found just above T*, then a schedule L (shortest distances) at T*.
// A loop with a negative total slack means no clock tree can meet setup on it; its mean slack is the best possible.
#include <cstdio>
#include <string>
#include <vector>
#include <unordered_map>
#include <deque>
#include <fstream>
#include <sstream>
#include <iostream>
#include <algorithm>
using namespace std;
struct E { int to; double s; };
vector<vector<E>> g; vector<string> names; unordered_map<string,int> id;
int nid(const string& s) { auto it = id.find(s); if (it != id.end()) return it->second; id[s] = names.size(); names.push_back(s); g.emplace_back(); return names.size() - 1; }
// returns a node on a negative loop or -1; fills dist/parent
int negloop(double T, vector<double>& d, vector<int>& par) {
  int n = names.size(); d.assign(n, 0.0); par.assign(n, -1); vector<int> len(n, 0); vector<char> inq(n, 1);
  deque<int> q; for (int i = 0; i < n; i++) q.push_back(i);
  while (!q.empty()) {
    int u = q.front(); q.pop_front(); inq[u] = 0;
    for (auto& e : g[u]) {
      double nd = d[u] + e.s - T;
      if (nd < d[e.to] - 1e-6) {
        d[e.to] = nd; par[e.to] = u; len[e.to] = len[u] + 1;
        if (len[e.to] >= n) { int v = e.to; for (int i = 0; i < n; i++) v = par[v]; return v; }
        if (!inq[e.to]) { inq[e.to] = 1; q.push_back(e.to); }
      }
    }
  }
  return -1;
}
int main(int argc, char** argv) {
  ifstream f(argv[1]); string line; long m = 0;
  while (getline(f, line)) {
    stringstream ss(line); string a, b, s; getline(ss, a, '\t'); getline(ss, b, '\t'); getline(ss, s, '\t');
    if (s.empty()) continue; int u = nid(a), v = nid(b); g[u].push_back({v, stod(s)}); m++;
  }
  printf("graph: %zu nodes, %ld edges\n", names.size(), m); fflush(stdout);
  vector<double> d; vector<int> par;
  double lo = -4000, hi = 1000;   // T* in [lo, hi]: at lo no negative loop must hold
  if (negloop(lo, d, par) >= 0) { printf("still a negative loop at T=%.0f\n", lo); return 1; }
  while (hi - lo > 0.5) { double mid = (lo + hi) / 2; if (negloop(mid, d, par) >= 0) hi = mid; else lo = mid; }
  printf("best achievable worst setup slack T* = %.1f ps\n", lo);
  int v = negloop(hi, d, par);
  if (v >= 0) {
    vector<int> cyc; int x = v; do { cyc.push_back(x); x = par[x]; } while (x != v); reverse(cyc.begin(), cyc.end());
    double tot = 0; printf("binding loop, %zu nodes (launch -> capture, slack at zero skew):\n", cyc.size());
    for (size_t i = 0; i < cyc.size(); i++) {
      int a = cyc[i], b = cyc[(i + 1) % cyc.size()]; double s = 1e9;
      for (auto& e : g[a]) if (e.to == b) s = min(s, e.s);
      tot += s; printf("  %9.1f  %s -> %s\n", s, names[a].c_str(), names[b].c_str());
    }
    printf("loop total slack %.1f ps over %zu edges, mean %.1f ps\n", tot, cyc.size(), tot / cyc.size());
  }
  negloop(lo, d, par);
  if (argc > 2) { FILE* o = fopen(argv[2], "w"); fprintf(o, "node\tlatency_ps\n"); for (size_t i = 0; i < names.size(); i++) fprintf(o, "%s\t%.1f\n", names[i].c_str(), d[i]); fclose(o); }
  return 0;
}
