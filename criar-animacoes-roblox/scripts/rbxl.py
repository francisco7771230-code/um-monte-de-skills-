import struct, lz4.block, zstandard, collections, numpy as np

def _inter(b, n, w=4):
    a = np.frombuffer(b[:n*w], np.uint8).reshape(w, n).T
    return a.copy().view('>u4').ravel() if w == 4 else a
def _zz(u):
    u = u.astype(np.int64); return (u >> 1) ^ -(u & 1)
def _floats(b, n):
    u = _inter(b, n).astype(np.uint32)
    return ((u >> 1) | (u << 31)).astype(np.uint32).view(np.float32)
def _str(b, o):
    n = struct.unpack_from('<I', b, o)[0]; return b[o+4:o+4+n], o+4+n

class Inst:
    def __init__(s, c): s.cls=c; s.props={}; s.children=[]; s.parent=None
    @property
    def name(s): return s.props.get('Name','')
    def path(s): return (s.parent.path()+'.' if s.parent else '')+s.name
    def walk(s):
        yield s
        for c in s.children: yield from c.walk()

def load(fn):
    d = open(fn,'rb').read(); o = 32
    classes, objs, shared, unknown = {}, {}, [], collections.Counter()
    while o < len(d):
        tag = d[o:o+4]; cl, ul = struct.unpack_from('<II', d, o+4); o += 16
        if cl == 0: b = d[o:o+ul]; o += ul
        else:
            raw = d[o:o+cl]; o += cl
            b = zstandard.ZstdDecompressor().decompress(raw, max_output_size=ul) if raw[:4]==b'\x28\xb5\x2f\xfd' else lz4.block.decompress(raw, uncompressed_size=ul)
        if tag == b'END\0': break
        if tag == b'SSTR':
            n = struct.unpack_from('<I', b, 4)[0]; p = 8
            for _ in range(n):
                s, p = _str(b, p+16); shared.append(s)
        elif tag == b'INST':
            cid = struct.unpack_from('<I', b)[0]; name, p = _str(b, 4); p += 1
            n = struct.unpack_from('<I', b, p)[0]; p += 4
            refs = np.cumsum(_zz(_inter(b[p:], n))).tolist()
            classes[cid] = (name.decode(), refs)
            for r in refs: objs[r] = Inst(name.decode())
        elif tag == b'PROP':
            cid = struct.unpack_from('<I', b)[0]; name, p = _str(b, 4); name = name.decode()
            t = b[p]; p += 1; cname, refs = classes[cid]; n = len(refs); v = None
            if t == 1:
                v = []
                for _ in range(n):
                    s, p = _str(b, p)
                    v.append(s.decode('utf-8','replace') if name not in ('ValuesAndTimes','AttributesSerialize') else s)
            elif t == 2: v = [bool(x) for x in b[p:p+n]]
            elif t == 3: v = _zz(_inter(b[p:], n)).tolist()
            elif t == 4: v = _floats(b[p:], n).tolist()
            elif t == 5: v = list(struct.unpack_from('<%dd'%n, b, p))
            elif t == 0x0E:
                v = np.stack([_floats(b[p+i*4*n:], n) for i in range(3)],1).tolist()
            elif t == 0x10:
                rots = []
                for _ in range(n):
                    rid = b[p]; p += 1
                    if rid == 0:
                        rots.append(np.array(struct.unpack_from('<9f', b, p)).reshape(3,3)); p += 36
                    else:
                        ax = [np.array(a, float) for a in ((1,0,0),(0,1,0),(0,0,1),(-1,0,0),(0,-1,0),(0,0,-1))]
                        x = ax[(rid-1)//6]; y = ax[(rid-1)%6]; z = np.cross(x,y)
                        rots.append(np.stack([x,y,z]).T)
                pos = np.stack([_floats(b[p+i*4*n:], n) for i in range(3)],1)
                v = [(pos[i].astype(float), rots[i]) for i in range(n)]
            elif t == 0x12: v = _inter(b[p:], n).tolist()
            elif t == 0x13:
                v = np.cumsum(_zz(_inter(b[p:], n))).tolist()
            elif t == 0x1C: v = [shared[i] for i in _inter(b[p:], n).tolist()]
            else: unknown[(cname,name,t)] += 1
            if v is not None:
                for r, x in zip(refs, v): objs[r].props[name] = x
        elif tag == b'PRNT':
            n = struct.unpack_from('<I', b, 1)[0]; p = 5
            ch = np.cumsum(_zz(_inter(b[p:], n))).tolist(); pa = np.cumsum(_zz(_inter(b[p+4*n:], n))).tolist()
            for c, q in zip(ch, pa):
                if q >= 0: objs[c].parent = objs[q]; objs[q].children.append(objs[c])
    roots = [x for x in objs.values() if x.parent is None]
    return objs, roots
