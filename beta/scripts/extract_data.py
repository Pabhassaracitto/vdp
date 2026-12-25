#!/usr/bin/env python3
"""Sinh src/data/*.generated.ts từ dữ liệu gốc của app VDP (../../assets/data).

    python3 scripts/extract_data.py

Chỉ chuẩn hoá hình thức (bỏ tiền tố CS_/CI_, sắp thứ tự truyền thống, chuẩn hoá
tên Pāli sai chính tả ở bản cũ); KHÔNG đổi nội dung giáo lý. Mọi dữ liệu do con
người biên soạn trong repo VDP — xem docs/DATA_AUDIT.md để biết mức đối chiếu.
"""
import json, os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, '..', 'assets', 'data')
OUT = os.path.join(ROOT, 'src', 'data')

PALI_FIX = {'kusalaa': 'kusalā', 'vipakaa': 'vipākā', 'kiriyaa': 'kiriyā'}
TYPE_NAMES = {'cetasikas.generated.ts': ('CETASIKAS_RAW', 'RawCetasika'),
              'cittas.generated.ts': ('CITTAS_RAW', 'RawCitta'),
              'vithis.generated.ts': ('VITHIS_RAW', 'RawVithi')}


def load(name):
    with open(os.path.join(ASSETS, name), encoding='utf-8') as f:
        return json.load(f)


def q(v):
    return json.dumps(v, ensure_ascii=False)


def emit(name, doc, rows):
    const_name, type_name = TYPE_NAMES[name]
    path = os.path.join(OUT, name)
    with open(path, 'w', encoding='utf-8') as f:
        f.write('// TỆP SINH TỰ ĐỘNG bởi scripts/extract_data.py — đừng sửa tay.\n')
        f.write('// Nguồn: assets/data/*.json của app VDP.\n')
        f.write("import type { %s } from './raw-types'\n" % type_name)
        if doc:
            f.write('/**\n')
            for line in doc:
                f.write(' * ' + line + '\n')
            f.write(' */\n')
        else:
            f.write('\n')
        f.write('export const %s: %s[] = [\n' % (const_name, type_name))
        for r in rows:
            f.write('  ' + r + ',\n')
        f.write(']\n')
    print(name, len(rows), 'dòng', os.path.getsize(path), 'byte')


cetasikas = sorted(load('cetasikas.json')['cetasikas'], key=lambda c: c['traditionalOrder'])
rows = []
for c in cetasikas:
    rows.append('{ id: %s, pali: %s, vi: %s, group: %s, sub: %s, order: %d, ipa: %s, desc: %s, descPali: %s, tuTuong: { trangThai: %s, phanSu: %s, thanhTuu: %s, nhanGan: %s } }' % (
        q(c['id'][3:]), q(c['namePali']), q(c['nameVietnamese']), q(c['group']),
        q(c['akusalaSubGroup'] or c['sobhanaSubGroup']), c['traditionalOrder'], q(c['ipaTranscription']),
        q(c['descriptionVi']), q(c['descriptionPali']),
        q(c['trangThai']), q(c['phanSu']), q(c['thanhTuu']), q(c['nhanGan'])))
emit('cetasikas.generated.ts', ['52 tâm sở theo thứ tự truyền thống (Abhidhammatthasaṅgaha).'], rows)

cittas = sorted(load('cittas.json')['cittas'], key=lambda c: c['orderIndex'])
rows = []
for c in cittas:
    pali = re.sub(r'(kusalaa|vipakaa|kiriyaa)-', lambda m: PALI_FIX[m.group(1)] + '-', c['namePali'])
    alw = [a['cetasikaId'][3:] for a in c['cetasikaAssociations'] if a['type'] == 'always']
    som = [a['cetasikaId'][3:] for a in c['cetasikaAssociations'] if a['type'] == 'sometimes']
    notes = {a['cetasikaId'][3:]: a['note'] for a in c['cetasikaAssociations']
             if a['type'] in ('always', 'sometimes') and a.get('note')}
    rows.append('{ id: %s, pali: %s, vi: %s, bhumi: %s, kind: %s, vedana: %s, order: %d, always: %s, sometimes: %s, notes: %s, note: %s, examples: %s, kamma: %s }' % (
        q(c['id'][3:]), q(pali), q(c['nameVietnamese']), q(c['bhumiGroup']), q(c['function']), q(c['vedana']),
        c['orderIndex'], q(alw), q(som), q(notes), q(c.get('doctrinalNote')),
        q(c.get('examples') or []), q(c.get('kammaLinks') or [])))
emit('cittas.generated.ts', ['121 tâm; `always` = tâm sở cố định, `sometimes` = tâm sở bất định.'], rows)

rows = []
for v in sorted(load('vithis.json')['vithis'], key=lambda v: v['orderIndex']):
    steps = ['{ role: %s, pali: %s, vi: %s, desc: %s, allowed: %s, repeat: %d, optional: %s, note: %s }' % (
        q(s['role']), q(s['namePali']), q(s['nameVietnamese']), q(s['description']),
        q([x[3:] for x in s['allowedCittaIds']]), s['repeatCount'], 'true' if s['isOptional'] else 'false',
        q(s.get('doctrinalNote'))) for s in sorted(v['steps'], key=lambda s: s['stepNumber'])]
    rows.append('{ id: %s, pali: %s, vi: %s, short: %s, dvara: %s, type: %s, desc: %s, condition: %s, significance: %s, note: %s, steps: [\n    %s,\n  ] }' % (
        q(v['id']), q(v['namePali']), q(v['nameVietnamese']), q(v['nameShort']), q(v['dvara']), q(v['vithiType']),
        q(v['descriptionVi']), q(v['arisingCondition']), q(v['significance']), q(v['doctrinalNote']),
        ',\n    '.join(steps)))
emit('vithis.generated.ts', ['Bốn mô hình lộ trình tâm gốc của VDP.'], rows)
