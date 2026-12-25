"""Uso: python analisar.py jogo.rbxl [outro.rbxl ...]"""
import sys, re, collections, rbxl
for fn in sys.argv[1:]:
    objs, _ = rbxl.load(fn)
    c = collections.Counter(o.cls for o in objs.values())
    print('=====', fn)
    print('dados locais:', {k: c[k] for k in ('KeyframeSequence','Keyframe','Pose','CurveAnimation')})
    print('IDs de animação:', len({o.props.get('AnimationId') for o in objs.values() if o.cls=='Animation'}))
    durs, curvas = [], collections.Counter()
    for o in objs.values():
        if re.search(r'react|promise|Camera|Control', o.path()): continue
        for m in re.finditer(r'TweenInfo\.new\(\s*([\d.]+)(?:\s*,\s*Enum\.EasingStyle\.(\w+))?(?:\s*,\s*Enum\.EasingDirection\.(\w+))?', o.props.get('Source','')):
            durs.append(float(m[1])); curvas[(m[2] or 'Quad', m[3] or 'Out')] += 1
    durs.sort()
    if durs: print('tweens:', len(durs), 'duração 25/50/75%:', [durs[len(durs)*k//4] for k in (1,2,3)], curvas.most_common(5))
    # quadros salvos no arquivo
    for ks in (o for o in objs.values() if o.cls=='KeyframeSequence'):
        kf = sorted((k for k in ks.children if k.cls=='Keyframe'), key=lambda k: k.props['Time'])
        print('-', ks.path(), len(kf), 'keyframes')
        for k in kf:
            poses = [p for p in k.walk() if p.cls=='Pose']
            print('   t=%.3f' % k.props['Time'], ', '.join('%s %s' % (p.name, p.props['CFrame'][0].round(2).tolist()) for p in poses))
