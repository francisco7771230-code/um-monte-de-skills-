// Uso: node analisar.mjs jogo.rbxl [outro.rbxl ...] [--extract pasta] [--list N]
// Le .rbxl (binario do Roblox) sem dependencias: zstd pelo Node 22.15+ e LZ4 em JS.
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';

// ---------- leitura do .rbxl ----------
function lz4Block(src, outSize) {
	const dst = Buffer.alloc(outSize);
	let s = 0, d = 0;
	while (s < src.length && d < outSize) {
		const token = src[s++];
		let lit = token >> 4;
		if (lit === 15) { let b; do { b = src[s++]; lit += b; } while (b === 255); }
		src.copy(dst, d, s, s + lit); s += lit; d += lit;
		if (s >= src.length) break;
		const off = src[s] | (src[s + 1] << 8); s += 2;
		let ml = token & 15;
		if (ml === 15) { let b; do { b = src[s++]; ml += b; } while (b === 255); }
		ml += 4;
		let m = d - off;
		for (let i = 0; i < ml; i++) dst[d++] = dst[m++];
	}
	return dst;
}

function decompress(raw, ul) {
	if (raw[0] === 0x28 && raw[1] === 0xb5 && raw[2] === 0x2f && raw[3] === 0xfd) {
		return zlib.zstdDecompressSync(raw, { maxOutputLength: Math.max(ul, 1) });
	}
	return lz4Block(raw, ul);
}

// valores intercalados: w planos de n bytes, lidos como inteiro big-endian por coluna
function inter(b, n) {
	const out = new Uint32Array(n);
	for (let i = 0; i < n; i++) {
		out[i] = ((b[i] << 24) | (b[n + i] << 16) | (b[2 * n + i] << 8) | b[3 * n + i]) >>> 0;
	}
	return out;
}
const zz = (u) => ((u >>> 1) ^ -(u & 1));
const fb = Buffer.alloc(4);
function floats(b, n) {
	const u = inter(b, n), out = new Float32Array(n);
	for (let i = 0; i < n; i++) {
		fb.writeUInt32BE(((u[i] >>> 1) | (u[i] << 31)) >>> 0, 0);
		out[i] = fb.readFloatBE(0);
	}
	return out;
}
function readStr(b, o) {
	const n = b.readUInt32LE(o);
	return { val: b.toString('utf8', o + 4, o + 4 + n), p: o + 4 + n };
}
function cumsum(a) { let s = 0; const out = new Array(a.length); for (let i = 0; i < a.length; i++) out[i] = (s += a[i]); return out; }

function load(fn) {
	const d = fs.readFileSync(fn);
	let o = 32;
	const classes = new Map(), objs = new Map(), shared = [];
	const unknown = new Map();
	while (o < d.length) {
		const tag = d.toString('latin1', o, o + 4);
		const cl = d.readUInt32LE(o + 4), ul = d.readUInt32LE(o + 8);
		o += 16;
		if (tag === 'END\0') break;
		let b;
		if (cl === 0) { b = d.subarray(o, o + ul); o += ul; }
		else { const raw = d.subarray(o, o + cl); o += cl; b = decompress(raw, ul); }
		if (tag === 'SSTR') {
			const n = b.readUInt32LE(4); let p = 8;
			for (let i = 0; i < n; i++) { const s = readStr(b, p + 16); shared.push(s.val); p = s.p; }
		} else if (tag === 'INST') {
			const cid = b.readUInt32LE(0);
			const s = readStr(b, 4); let p = s.p + 1;
			const n = b.readUInt32LE(p); p += 4;
			const refs = cumsum(zz2(inter(b.subarray(p), n)));
			classes.set(cid, { name: s.val, refs });
			for (const r of refs) objs.set(r, { cls: s.val, name: '', props: {}, parent: null, children: [] });
		} else if (tag === 'PROP') {
			const cid = b.readUInt32LE(0);
			const s = readStr(b, 4); const name = s.val; let p = s.p;
			const t = b[p]; p += 1;
			const c = classes.get(cid); if (!c) continue;
			const refs = c.refs, n = refs.length, v = new Array(n);
			if (t === 1) { for (let i = 0; i < n; i++) { const r = readStr(b, p); v[i] = r.val; p = r.p; } }
			else if (t === 2) { for (let i = 0; i < n; i++) v[i] = !!b[p + i]; }
			else if (t === 3) { const a = zz2(inter(b.subarray(p), n)); for (let i = 0; i < n; i++) v[i] = a[i]; }
			else if (t === 4) { const a = floats(b.subarray(p), n); for (let i = 0; i < n; i++) v[i] = a[i]; }
			else if (t === 5) { for (let i = 0; i < n; i++) v[i] = b.readDoubleLE(p + i * 8); }
			else if (t === 0x0e) {
				const x = floats(b.subarray(p), n), y = floats(b.subarray(p + 4 * n), n), z = floats(b.subarray(p + 8 * n), n);
				for (let i = 0; i < n; i++) v[i] = [x[i], y[i], z[i]];
			} else if (t === 0x10) {
				for (let i = 0; i < n; i++) { const rid = b[p++]; if (rid === 0) p += 36; }
				const x = floats(b.subarray(p), n), y = floats(b.subarray(p + 4 * n), n), z = floats(b.subarray(p + 8 * n), n);
				for (let i = 0; i < n; i++) v[i] = { pos: [x[i], y[i], z[i]] };
			} else if (t === 0x12) { const a = inter(b.subarray(p), n); for (let i = 0; i < n; i++) v[i] = a[i]; }
			else if (t === 0x13) { const a = cumsum(zz2(inter(b.subarray(p), n))); for (let i = 0; i < n; i++) v[i] = a[i]; }
			else if (t === 0x1c) { const a = inter(b.subarray(p), n); for (let i = 0; i < n; i++) v[i] = shared[a[i]] ?? ''; }
			else { unknown.set(`${c.name}.${name}:${t}`, (unknown.get(`${c.name}.${name}:${t}`) || 0) + 1); continue; }
			for (let i = 0; i < n; i++) { const ob = objs.get(refs[i]); if (ob) ob.props[name] = v[i]; }
		} else if (tag === 'PRNT') {
			const n = b.readUInt32LE(1); let p = 5;
			const ch = cumsum(zz2(inter(b.subarray(p), n)));
			const pa = cumsum(zz2(inter(b.subarray(p + 4 * n), n)));
			for (let i = 0; i < n; i++) {
				if (pa[i] >= 0 && objs.has(ch[i]) && objs.has(pa[i])) {
					const c = objs.get(ch[i]), q = objs.get(pa[i]);
					c.parent = q; q.children.push(c);
				}
			}
		}
	}
	for (const ob of objs.values()) ob.name = typeof ob.props.Name === 'string' ? ob.props.Name : ob.cls;
	return { objs, unknown };
}
function zz2(u) { const out = new Array(u.length); for (let i = 0; i < u.length; i++) out[i] = zz(u[i]); return out; }

// ---------- caminhos e descida ----------
function* walk(ob) { yield ob; for (const c of ob.children) yield* walk(c); }
function fullPath(ob) {
	const parts = [];
	for (let c = ob; c; c = c.parent) parts.push(c.name || c.cls);
	return parts.reverse().join('.');
}

// ---------- analise ----------
function pct(sorted, p) { return sorted[Math.min(sorted.length - 1, Math.max(0, Math.floor(sorted.length * p)))]; }

function analyze(fn, opts) {
	const t0 = Date.now();
	const { objs } = load(fn);
	const list = [...objs.values()];
	const counter = (pred) => list.reduce((n, o) => n + (pred(o) ? 1 : 0), 0);
	const byCls = {};
	for (const o of list) byCls[o.cls] = (byCls[o.cls] || 0) + 1;

	console.log(`\n===== ${path.basename(fn)} (${list.length} instancias, ${Date.now() - t0} ms)`);

	// animacao gravada no arquivo
	const kfs = list.filter((o) => o.cls === 'KeyframeSequence');
	const curves = counter((o) => o.cls === 'CurveAnimation');
	console.log(`KeyframeSequence: ${kfs.length} | CurveAnimation: ${curves} | Keyframe: ${byCls.Keyframe || 0} | Pose: ${byCls.Pose || 0}`);
	const animIds = new Set(list.filter((o) => o.cls === 'Animation' && typeof o.props.AnimationId === 'string').map((o) => o.props.AnimationId));
	console.log(`Animation no arquivo: ${byCls.Animation || 0} | IDs distintos: ${animIds.size}`);
	for (const ks of kfs.slice(0, opts.maxKfs)) {
		const kf = ks.children.filter((c) => c.cls === 'Keyframe').sort((a, b) => (a.props.Time || 0) - (b.props.Time || 0));
		console.log(`- ${fullPath(ks)}: ${kf.length} keyframes (Time*60 = quadro)`);
		for (const k of kf.slice(0, opts.maxKeys)) {
			const poses = [];
			for (const kk of walk(k)) if (kk.cls === 'Pose') poses.push(kk);
			const t = (k.props.Time || 0) * 60;
			console.log(`   q=${t.toFixed(1)}  ` + poses.map((p) => p.props.Name || p.name).join(', '));
		}
	}

	// scripts
	const scripts = list.filter((o) => (o.cls === 'Script' || o.cls === 'LocalScript' || o.cls === 'ModuleScript') && typeof o.props.Source === 'string');
	const totalSrc = scripts.reduce((n, o) => n + o.props.Source.length, 0);
	console.log(`Scripts: ${scripts.length} (${(totalSrc / 1024).toFixed(0)} KB de codigo)`);
	if (opts.list > 0) {
		for (const s of [...scripts].sort((a, b) => b.props.Source.length - a.props.Source.length).slice(0, opts.list)) {
			console.log(`   ${(s.props.Source.length / 1024).toFixed(1).padStart(6)} KB  ${fullPath(s)}`);
		}
	}

	// tweens e curvas
	const skip = /react|promise|PlayerModule|CameraModule|ControlModule|RbxCharacterSounds|TopbarPlus|Packages/i;
	const durs = [], styles = {}, dirs = {}, cancels = [];
	let noise = 0, renderStep = 0, bindRender = 0, tweenCreate = 0, cameraScriptable = 0, emitCalls = 0;
	for (const s of scripts) {
		const src = s.props.Source;
		if (!skip.test(fullPath(s))) {
			for (const m of src.matchAll(/TweenInfo\.new\(\s*([\d.]+)(?:\s*,\s*Enum\.EasingStyle\.(\w+))?(?:\s*,\s*Enum\.EasingDirection\.(\w+))?/g)) {
				durs.push(parseFloat(m[1]));
				styles[(m[2] || 'Quad') + ' ' + (m[3] || 'Out')] = (styles[(m[2] || 'Quad') + ' ' + (m[3] || 'Out')] || 0) + 1;
				if (m[2]) dirs[m[2]] = (dirs[m[2]] || 0) + 1;
			}
		}
		tweenCreate += (src.match(/TweenService:Create\(/g) || []).length;
		noise += (src.match(/math\.noise\(/g) || []).length;
		renderStep += (src.match(/RenderStepped/g) || []).length;
		bindRender += (src.match(/BindToRenderStep/g) || []).length;
		cameraScriptable += (src.match(/CameraType\.Scriptable/g) || []).length;
		emitCalls += (src.match(/[:.]Emit\(/g) || []).length;
	}
	durs.sort((a, b) => a - b);
	if (durs.length) {
		const top = Object.entries(styles).sort((a, b) => b[1] - a[1]).slice(0, 6).map(([k, n]) => `${k} ${n}`).join(', ');
		console.log(`Tweens (TweenInfo.new fora de libs): ${durs.length} | duracao min ${durs[0]} / p25 ${pct(durs, .25)} / mediana ${pct(durs, .5)} / p75 ${pct(durs, .75)} / max ${durs[durs.length - 1]}`);
		console.log(`   curvas: ${top}`);
	}
	console.log(`Uso: TweenService:Create ${tweenCreate} | math.noise ${noise} | RenderStepped ${renderStep} | BindToRenderStep ${bindRender} | CameraType.Scriptable ${cameraScriptable} | :Emit() ${emitCalls}`);

	// inventario de VFX
	const vfx = ['ParticleEmitter', 'Beam', 'Trail', 'Highlight', 'PointLight', 'SpotLight', 'SurfaceLight', 'BloomEffect', 'ColorCorrectionEffect', 'DepthOfFieldEffect', 'SunRaysEffect', 'BlurEffect', 'Atmosphere', 'Sky', 'Sound', 'Motor6D', 'Humanoid', 'Animator', 'ScreenGui', 'BillboardGui', 'SurfaceGui', 'ImageLabel', 'ViewportFrame'];
	const inv = vfx.filter((c) => byCls[c]).map((c) => `${c} ${byCls[c]}`).join(' | ');
	console.log('VFX: ' + (inv || 'nenhum'));

	// extrair scripts
	if (opts.extract) {
		const dir = path.resolve(opts.extract);
		fs.mkdirSync(dir, { recursive: true });
		const idx = [];
		const safe = (s) => s.replace(/[<>:"/\\|?*]/g, '_').slice(0, 120);
		for (const s of scripts) {
			const rel = fullPath(s).split('.').map(safe).join('/');
			const file = path.join(dir, rel + '.lua');
			fs.mkdirSync(path.dirname(file), { recursive: true });
			fs.writeFileSync(file, s.props.Source);
			idx.push(`${s.cls}\t${s.props.Source.length}\t${fullPath(s)}`);
		}
		fs.writeFileSync(path.join(dir, '_index.txt'), idx.join('\n'));
		console.log(`Scripts extraidos para: ${dir}`);
	}
}

// ---------- CLI ----------
const args = process.argv.slice(2);
const opts = { extract: '', list: 12, maxKfs: 6, maxKeys: 16 };
const files = [];
for (let i = 0; i < args.length; i++) {
	const a = args[i];
	if (a === '--extract') opts.extract = args[++i];
	else if (a === '--list') opts.list = parseInt(args[++i] || '12', 10);
	else files.push(a);
}
if (!files.length) {
	console.log('Uso: node analisar.mjs jogo.rbxl [outro.rbxl ...] [--extract pasta] [--list N]');
	process.exit(1);
}
for (const f of files) {
	try { analyze(f, opts); } catch (e) { console.log(`\n===== ${f}\nERRO: ${e.message}`); }
}
