// the ship's light, traced: every texel of its light maps takes the lights it sees (each light's share worked out exactly, how much of it is
// in the way by rays) and what the walls round it send on (some bounces, each reading the light found so far off the maps).
//   bake <scene.bin> <out.bin>      or, to look at it: rays in, what they see out (scene.bin's rays)
// g++ -O3 -march=native -fopenmp bake.cpp -o bake -lembree4
#include <embree4/rtcore.h>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <unordered_map>
#include <algorithm>
#include <omp.h>
struct V3 { float x, y, z; };
static inline V3 operator+(V3 a, V3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
static inline V3 operator-(V3 a, V3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
static inline V3 operator*(V3 a, float s) { return {a.x * s, a.y * s, a.z * s}; }
static inline V3 mul(V3 a, V3 b) { return {a.x * b.x, a.y * b.y, a.z * b.z}; }
static inline float dot(V3 a, V3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static inline V3 cross(V3 a, V3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
static inline V3 norm(V3 a) { float l = std::sqrt(dot(a, a)); return l > 0 ? a * (1.0f / l) : a; }
static inline float lum(V3 c) { return 0.3f * c.x + 0.59f * c.y + 0.11f * c.z; }
struct Rng { uint64_t s; uint32_t next() { s = s * 6364136223846793005ULL + 1442695040888963407ULL; uint32_t x = (uint32_t)(((s >> 18) ^ s) >> 27); uint32_t r = s >> 59; return (x >> r) | (x << ((-r) & 31)); } float f() { return (next() >> 8) * (1.0f / 16777216.0f); } };
struct Texel { int32_t atlas, x, y; V3 P, N, du, dv; };
struct Light { V3 c, a, b, n, L; float reach; };   // (reach: 0, or how far it is felt: fading out to there)
struct Atlas { int w, h; std::vector<V3> E; std::vector<uint8_t> ok; };
static std::vector<V3> VP; static std::vector<float> UV; static std::vector<uint32_t> TI; static std::vector<int32_t> TA; static std::vector<V3> ALB, EMI, SELF; static std::vector<Atlas> AT; static std::vector<Light> LG;
static RTCScene scene;
template <class T> static void rd(FILE* f, std::vector<T>& v, size_t n) { v.resize(n); if (n && fread(v.data(), sizeof(T), n, f) != n) { fprintf(stderr, "short file\n"); exit(1); } }

static V3 sample(const Atlas& A, float u, float v) {   // the light at a place on a map (between its four texels, those that have any)
	u -= 0.5f; v -= 0.5f; int x = (int)std::floor(u), y = (int)std::floor(v); float fx = u - x, fy = v - y; V3 c{0, 0, 0}; float w = 0;
	for (int j = 0; j < 2; j++) for (int i = 0; i < 2; i++) {
		int X = std::min(std::max(x + i, 0), A.w - 1), Y = std::min(std::max(y + j, 0), A.h - 1); size_t k = (size_t)Y * A.w + X; if (!A.ok[k]) continue;
		float q = (i ? fx : 1 - fx) * (j ? fy : 1 - fy) + 1e-4f; c = c + A.E[k] * q; w += q;
	}
	return w > 0 ? c * (1 / w) : c;
}
// a rectangle's light on a point facing n, nothing in the way, over pi (Lambert's formula, the part below its horizon cut off)
static float rect_E(V3 p, V3 n, const Light& l) {
	V3 d = p - l.c; if (dot(d, l.n) <= 1e-5f) return 0;
	V3 q[4] = {l.c - l.a - l.b - p, l.c + l.a - l.b - p, l.c + l.a + l.b - p, l.c - l.a + l.b - p}; float h[4]; int up = 0; for (int i = 0; i < 4; i++) { h[i] = dot(q[i], n); up += h[i] > 0; }
	if (!up) return 0;
	float r2 = dot(d, d), s2 = std::max(dot(l.a, l.a), dot(l.b, l.b));
	if (up == 4 && r2 > 100 * s2) { float r = std::sqrt(r2); return -dot(d, n) / r * dot(d, l.n) / r / r2 * 4 * std::sqrt(dot(l.a, l.a) * dot(l.b, l.b)) / 3.14159265f; }
	V3 c[8]; int m = 0;
	for (int i = 0; i < 4; i++) { int j = (i + 1) & 3; if (h[i] > 0) c[m++] = q[i]; if ((h[i] > 0) != (h[j] > 0)) c[m++] = q[i] + (q[j] - q[i]) * (h[i] / (h[i] - h[j])); }
	float s = 0; for (int i = 0; i < m; i++) c[i] = norm(c[i]);
	for (int i = 0; i < m; i++) { V3 a = c[i], b = c[(i + 1) % m]; V3 g = cross(a, b); float gl = std::sqrt(dot(g, g)); if (gl < 1e-7f) continue; s += std::atan2(gl, dot(a, b)) * dot(g, n) / gl; }
	return std::fabs(s) / (2 * 3.14159265f);
}
static float felt(V3 p, const Light& l) {   // how much of a light that reaches only so far is left here
	V3 v = p - l.c; float ta = std::min(1.0f, std::max(-1.0f, dot(v, l.a) / dot(l.a, l.a))), tb = std::min(1.0f, std::max(-1.0f, dot(v, l.b) / dot(l.b, l.b))); V3 d = v - l.a * ta - l.b * tb; float k = 1 - dot(d, d) / (l.reach * l.reach); return k > 0 ? k * k : 0;
}
static bool blocked(V3 o, V3 d, float t) { RTCRay r; r.org_x = o.x; r.org_y = o.y; r.org_z = o.z; r.tnear = 0; r.dir_x = d.x; r.dir_y = d.y; r.dir_z = d.z; r.time = 0; r.tfar = t; r.mask = 1; r.id = 0; r.flags = 0; rtcOccluded1(scene, &r); return r.tfar < 0; }
struct Hit { bool hit, back; V3 L, self; float t; int prim; };
static Hit look(V3 o, V3 d) {
	RTCRayHit r; r.ray.org_x = o.x; r.ray.org_y = o.y; r.ray.org_z = o.z; r.ray.tnear = 0; r.ray.dir_x = d.x; r.ray.dir_y = d.y; r.ray.dir_z = d.z; r.ray.time = 0; r.ray.tfar = 1e9f; r.ray.mask = 3; r.ray.id = 0; r.ray.flags = 0; r.hit.geomID = RTC_INVALID_GEOMETRY_ID; r.hit.instID[0] = RTC_INVALID_GEOMETRY_ID;
	rtcIntersect1(scene, &r); Hit h{false, false, {0, 0, 0}, {0, 0, 0}, 0, -1}; if (r.hit.geomID == RTC_INVALID_GEOMETRY_ID) return h;
	h.hit = true; h.t = r.ray.tfar; static thread_local int base; base = r.hit.geomID == 0 ? 0 : 0; (void)base;
	uint32_t p = r.hit.primID; extern std::vector<uint32_t> G2; if (r.hit.geomID == 1) p = G2[p];
	h.prim = p; V3 a = VP[TI[3 * p]], b = VP[TI[3 * p + 1]], c = VP[TI[3 * p + 2]]; V3 g = cross(b - a, c - a); h.back = dot(g, d) > 0; if (h.back) return h;
	float u = r.hit.u, v = r.hit.v, w = 1 - u - v; float U = 0, V = 0; for (int k = 0; k < 3; k++) { float q = k == 0 ? w : (k == 1 ? u : v); U += q * UV[2 * TI[3 * p + k]]; V += q * UV[2 * TI[3 * p + k] + 1]; }
	if (TA[p] >= 0) h.L = mul(ALB[p], sample(AT[TA[p]], U, V)); h.L = h.L + EMI[p]; h.self = SELF[p]; return h;
}
std::vector<uint32_t> G2;   // (the triangles that let light through: seen, but no shadow)
int main(int argc, char** argv) {
	FILE* f = fopen(argv[1], "rb"); int32_t H[16]; if (!f || fread(H, 4, 16, f) != 16) return 1;
	int nV = H[0], nT = H[1], nA = H[2], nX = H[3], nL = H[4], nS = H[5], nG = H[6], nB = H[7], nR = H[8], keep = H[9], G1 = H[10]; std::vector<int32_t> wh; std::vector<uint8_t> see;
	rd(f, VP, nV); rd(f, UV, 2 * (size_t)nV); rd(f, TI, 3 * (size_t)nT); rd(f, TA, nT); rd(f, ALB, nT); rd(f, EMI, nT); rd(f, SELF, nT); rd(f, see, nT); rd(f, wh, 2 * nA);
	AT.resize(nA); for (int i = 0; i < nA; i++) { Atlas& A = AT[i]; A.w = wh[2 * i]; A.h = wh[2 * i + 1]; rd(f, A.E, (size_t)A.w * A.h); rd(f, A.ok, (size_t)A.w * A.h); }
	std::vector<Texel> X; rd(f, X, nX); rd(f, LG, nL); std::vector<V3> R; rd(f, R, 2 * (size_t)nR); fclose(f);
	RTCDevice dev = rtcNewDevice(nullptr); scene = rtcNewScene(dev); rtcSetSceneBuildQuality(scene, RTC_BUILD_QUALITY_HIGH); rtcSetSceneFlags(scene, RTC_SCENE_FLAG_ROBUST);
	std::vector<uint32_t> i1, i2; for (int t = 0; t < nT; t++) { if (see[t]) { i2.insert(i2.end(), &TI[3 * t], &TI[3 * t] + 3); G2.push_back(t); } else { i1.insert(i1.end(), &TI[3 * t], &TI[3 * t] + 3); } }
	// (what casts no shadow goes in a mesh of its own, masked off the shadow rays; the rest keeps its numbers through G1)
	static std::vector<uint32_t> G1v; for (int t = 0; t < nT; t++) if (!see[t]) G1v.push_back(t);
	auto mesh = [&](std::vector<uint32_t>& idx, unsigned mask) { if (idx.empty()) return; RTCGeometry g = rtcNewGeometry(dev, RTC_GEOMETRY_TYPE_TRIANGLE); { memcpy(rtcSetNewGeometryBuffer(g, RTC_BUFFER_TYPE_VERTEX, 0, RTC_FORMAT_FLOAT3, 12, nV), VP.data(), 12 * (size_t)nV); memcpy(rtcSetNewGeometryBuffer(g, RTC_BUFFER_TYPE_INDEX, 0, RTC_FORMAT_UINT3, 12, idx.size() / 3), idx.data(), idx.size() * 4); } rtcSetGeometryMask(g, mask); rtcCommitGeometry(g); rtcAttachGeometry(scene, g); rtcReleaseGeometry(g); };
	// both meshes keep the order of the whole list only through these tables, so look() is given the whole list's number
	std::vector<uint32_t> all(TI); (void)all; mesh(i1, 1); mesh(i2, 2); rtcCommitScene(scene);
	{   // renumber: the shadow casters first, then the rest, in every list
		std::vector<uint32_t> ord(G1v); ord.insert(ord.end(), G2.begin(), G2.end()); auto re = [&](auto& v, int k) { auto o = v; for (int t = 0; t < nT; t++) for (int j = 0; j < k; j++) v[k * t + j] = o[k * (size_t)ord[t] + j]; };
		re(TI, 3); re(TA, 1); re(ALB, 1); re(EMI, 1); re(SELF, 1); for (size_t i = 0; i < G2.size(); i++) G2[i] = (uint32_t)(G1v.size() + i);
	}
	fprintf(stderr, "%d triangles, %d texels, %d lights, %d rays, %d threads\n", nT, nX, nL, nR, omp_get_max_threads()); double t0 = omp_get_wtime();
	std::vector<V3> D(nX, V3{0, 0, 0}), S(nX, V3{0, 0, 0}); std::vector<float> bad(nX, 0.0f);
	const float eps = 1.5e-3f;
	// the lights felt everywhere, and by the 5 m cell those that reach only so far
	std::vector<int> wide; std::unordered_map<int64_t, std::vector<int>> cell; auto key = [](int x, int y, int z) { return ((int64_t)(x + 4096) << 32) | ((int64_t)(y + 4096) << 16) | (int64_t)(z + 4096); }; auto fl = [](float v) { return (int)std::floor(v / 5.0f); };
	for (int l = 0; l < nL; l++) {
		const Light& g = LG[l]; if (g.reach <= 0) { wide.push_back(l); continue; }
		V3 h{std::fabs(g.a.x) + std::fabs(g.b.x) + g.reach, std::fabs(g.a.y) + std::fabs(g.b.y) + g.reach, std::fabs(g.a.z) + std::fabs(g.b.z) + g.reach};
		for (int x = fl(g.c.x - h.x); x <= fl(g.c.x + h.x); x++) for (int y = fl(g.c.y - h.y); y <= fl(g.c.y + h.y); y++) for (int z = fl(g.c.z - h.z); z <= fl(g.c.z + h.z); z++) cell[key(x, y, z)].push_back(l);
	}
	if (nX && nL) {
#pragma omp parallel
		{
			std::vector<float> w(nL), cdf(nL + 1); std::vector<int> mine(nL);
#pragma omp for schedule(dynamic, 512)
			for (int i = 0; i < nX; i++) {
				const Texel& x = X[i]; Rng r{(uint64_t)i * 0x9E3779B97F4A7C15ULL + 12345}; r.next(); r.next(); cdf[0] = 0;
				int n = 0; auto take = [&](int g) { V3 d = x.P - LG[g].c; float k = LG[g].reach > 0 ? felt(x.P, LG[g]) : 1; if (k <= 0 || dot(d, d) > 120 * 120) return; float e = rect_E(x.P + x.N * eps, x.N, LG[g]) * k; if (e <= 0) return; mine[n] = g; w[n] = e; cdf[n + 1] = cdf[n] + e * lum(LG[g].L); n++; };
				for (int g : wide) take(g);
				if (!cell.empty()) { auto it = cell.find(key(fl(x.P.x), fl(x.P.y), fl(x.P.z))); if (it != cell.end()) for (int g : it->second) take(g); }
				if (n == 0) continue; float W = cdf[n]; if (W <= 0) continue; int l = 0; V3 sum{0, 0, 0};
				for (int s = 0; s < nS; s++) {
					float u = (s + r.f()) / nS * W; while (l < n - 1 && cdf[l + 1] <= u) l++; const Light& g = LG[mine[l]]; float ql = w[l] * lum(g.L); if (ql <= 0) continue;
					V3 o = x.P + x.N * eps + x.du * (r.f() - 0.5f) + x.dv * (r.f() - 0.5f); V3 q = g.c + g.a * (2 * r.f() - 1) + g.b * (2 * r.f() - 1); V3 d = q - o; float t = std::sqrt(dot(d, d)); d = d * (1 / t); if (dot(d, x.N) <= 0) { continue; }
					if (!blocked(o, d, t - 4e-3f)) sum = sum + g.L * (w[l] * W / ql);
				}
				D[i] = sum * (1.0f / nS);
			}
		}
	}
	fprintf(stderr, "straight from the lights: %.1f s\n", omp_get_wtime() - t0);
	auto put = [&](std::vector<V3>& E) { for (int i = 0; i < nX; i++) { Atlas& A = AT[X[i].atlas]; size_t k = (size_t)X[i].y * A.w + X[i].x; A.E[k] = E[i]; A.ok[k] = bad[i] < 0.35f; } };
	std::vector<V3> E(D); put(E);
	for (int b = 0; b < nB; b++) {
		int g = b == nB - 1 ? nG : std::max(16, G1);
#pragma omp parallel for schedule(dynamic, 256)
		for (int i = 0; i < nX; i++) {
			const Texel& x = X[i]; Rng r{(uint64_t)i * 0x9E3779B97F4A7C15ULL + 777 + b * 1000003ULL}; r.next(); r.next(); V3 n = x.N, t = norm(std::fabs(n.y) < 0.9f ? cross(n, V3{0, 1, 0}) : cross(n, V3{1, 0, 0})), q = cross(n, t); V3 sum{0, 0, 0}; int back = 0; int m = (int)std::sqrt((float)g); int m2 = g / m;
			for (int s = 0; s < m * m2; s++) {
				float u1 = (s % m + r.f()) / m, u2 = (s / m + r.f()) / m2; float ra = std::sqrt(u1), ph = 6.2831853f * u2; V3 d = t * (ra * std::cos(ph)) + q * (ra * std::sin(ph)) + n * std::sqrt(std::max(0.0f, 1 - u1));
				V3 o = x.P + n * eps + x.du * (r.f() - 0.5f) + x.dv * (r.f() - 0.5f); Hit h = look(o, d); if (h.back) back++; else if (h.hit) sum = sum + h.L;
			}
			S[i] = sum * (1.0f / (m * m2)); bad[i] = back / (float)(m * m2);
		}
		for (int i = 0; i < nX; i++) E[i] = D[i] + S[i]; put(E); fprintf(stderr, "bounce %d (%d rays): %.1f s\n", b + 1, g, omp_get_wtime() - t0);
	}
	std::vector<V3> C(nR);
#pragma omp parallel for schedule(dynamic, 256)
	for (int i = 0; i < nR; i++) { Hit h = look(R[2 * i], R[2 * i + 1]); C[i] = h.hit && !h.back ? h.L + h.self : V3{0, 0, 0}; }
	f = fopen(argv[2], "wb"); fwrite(D.data(), 12, nX, f); fwrite(E.data(), 12, nX, f); fwrite(bad.data(), 4, nX, f); fwrite(C.data(), 12, nR, f); fclose(f); (void)keep; fprintf(stderr, "done: %.1f s\n", omp_get_wtime() - t0); return 0;
}
