"""Read-only checks of the report and preserved evidence; no application/test runs."""
from pathlib import Path
from collections import Counter
from urllib.parse import unquote
import csv
import hashlib
import json
import math
import re
import subprocess
import xml.etree.ElementTree as ET
import pymupdf

ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / 'report'
BASE = 'b11a776570d5f80af8cd9613484c3a5d5551bb7a'
PREFIX = f'https://github.com/jordanonlycodes/SQE-TaskManager-Testing/blob/{BASE}/'

def read_json(path):
    return json.loads((ROOT / path).read_text())

def digest(data):
    return hashlib.sha256(data).hexdigest()

def git(*args):
    return subprocess.check_output(['git', '-C', str(ROOT), *args])

def normalized(value):
    return re.sub(r'\s+', '', value.replace('\xad', '').replace('\u2060', ''))

pdf_path = REPORT / 'SQE_Assignment_3_Final_Report.pdf'
doc = pymupdf.open(pdf_path)
assert not doc.is_encrypted and not doc.is_repaired
assert len(doc) == 48, 'Page count changed: recheck layout and update verification record.'
texts = [p.get_text() for p in doc]
full_text = '\n'.join(texts)
assert all(len(t.strip()) > 100 for t in texts)
for i, page in enumerate(doc):
    assert round(min(page.rect.width, page.rect.height)) == 595
    assert round(max(page.rect.width, page.rect.height)) == 842
    if i:
        assert f'{i + 1} / {len(doc)}' in texts[i]
    for block in page.get_text('dict')['blocks']:
        for line in block.get('lines', []):
            for span in line['spans']:
                x0, y0, x1, y1 = span['bbox']
                assert x0 >= 30 and x1 <= page.rect.width - 30, (i + 1, span['text'])
                assert y0 >= 15 and y1 <= page.rect.height - 15, (i + 1, span['text'])
    page.get_pixmap(matrix=pymupdf.Matrix(.3, .3))  # Decode/render every page.
assert sum(p.rect.width > p.rect.height for p in doc) == 2
outline = doc.get_toc()
assert len(outline) == 77
for _, title, number in outline:
    assert 1 <= number <= len(doc)
    assert normalized(title) in normalized(texts[number - 1]), (title, number)
for kind, expected in [('Figure', 15), ('Table', 39)]:
    numbers = [int(x) for x in re.findall(rf'{kind}\s+(\d+):', full_text)]
    assert numbers == list(range(1, expected + 1)), (kind, numbers)
print('PASS: 48 nonblank A4 pages, 2 landscape; 77 correct outline destinations; 15 figures and 39 tables in sequence; page numbers and text bounds.')

# Validate all embedded local-evidence links against the exact pinned Git tree.
tree = set(git('ls-tree', '-r', '--name-only', BASE).decode().splitlines())
links = [link for page in doc for link in page.get_links()]
uris = set(link['uri'] for link in links if 'uri' in link)
for uri in uris:
    assert not uri.startswith(('file:', '/home/', '/tmp/')), uri
    if uri.startswith(PREFIX):
        assert unquote(uri[len(PREFIX):].split('#')[0]) in tree, uri
for link in links:
    if link['kind'] == pymupdf.LINK_GOTO:
        assert 0 <= link['page'] < len(doc)
print(f'PASS: {len(links)} PDF links; {len(uris)} distinct external destinations; all pinned evidence paths exist. External network availability is not asserted.')

cases = list(csv.DictReader((ROOT / 'tests/blackbox/test-cases.csv').open()))
results = list(csv.DictReader((ROOT / 'tests/manual/execution-results.csv').open()))
ids = {f'TC-{i:03}' for i in range(1, 31)}
assert {r['Test case ID'] for r in cases} == {r['Test case ID'] for r in results} == ids
assert len(cases) == len(results) == 30
assert Counter(r['Testing technique'] for r in cases) == {'EP':7, 'BVA':6, 'DTT':4, 'STT':6, 'SBT':2, 'EG':5}
assert Counter(r['Execution status'] for r in results) == {'PASS':26, 'FAIL':4}
assert {r['Test case ID'] for r in results if r['Execution status']=='FAIL'} == {f'TC-{i:03}' for i in range(26,30)}
design_text = ''.join(texts[9:14]); actual_text = ''.join(texts[20:26])
for cid in ids:
    assert cid in design_text and cid in actual_text, cid
for r in results:
    assert normalized(r['Actual result']) in normalized(actual_text), r['Test case ID']
for tech in ['EP','BVA','DTT','STT','SBT','EG']:
    generated = (REPORT / 'generated' / f'design-{tech}.typ').read_text()
    for r in cases:
        if r['Testing technique'] == tech:
            assert json.dumps(r['Expected result'],ensure_ascii=False) in generated
for i in range(1,6):
    assert f'BUG-{i:03}' in full_text
print('PASS: all 30 canonical IDs in both design and execution tables; expected outcomes unchanged; actual narratives match CSV verbatim after layout whitespace; 26 PASS / 4 FAIL.')

cov = read_json('evidence/whitebox/coverage.json')
f = next(iter(cov['files'].values()))
method = f['functions']['TaskService.update_task']
assert len(method['executed_lines']) == 14 and not method['missing_lines']
assert len(method['executed_branches']) == 8 and not method['missing_branches']
assert len(f['executed_lines']) == 25 and len(f['missing_lines']) == 27
assert len(f['executed_branches']) == 8 and len(f['missing_branches']) == 4
xml = ET.parse(ROOT / 'evidence/whitebox/pytest-results.xml')
assert len(xml.findall('.//testcase')) == 5 and not xml.findall('.//failure') and not xml.findall('.//error')
cfg = read_json('docs/diagrams/update-task-cfg.json')
assert len(cfg['nodes']) == 13 and len(cfg['edges']) == 16
sel = read_json('evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/test-report.json')
assert sel['summary'] == {'total':3,'passed':3,'failed':0,'blocked':0,'screenshotFailures':0,'cleanupFailures':0}
api = read_json('evidence/postman/verification_corrected/newman-results.json')['run']
assert api['stats']['requests']['total'] == api['stats']['assertions']['total'] == 10 and not api['failures']
assert [e['response']['code'] for e in api['executions']] == [200,201,200,200,200,204,404,400,400,200]
for users, samples, mean, throughput, p95 in [(5,100,21.23,9.5639,31),(20,400,22.82,35.4925,38)]:
    rows = list(csv.DictReader((ROOT / f'evidence/jmeter/results_{users}_users.jtl').open()))
    elapsed = sorted(int(r['elapsed']) for r in rows)
    window = max(int(r['timeStamp'])+int(r['elapsed']) for r in rows)-min(int(r['timeStamp']) for r in rows)
    assert len(rows)==samples and max(int(r['allThreads']) for r in rows)==users
    assert all(r['success']=='true' and r['responseCode']=='200' for r in rows)
    assert round(sum(elapsed)/samples,2)==mean and round(samples*1000/window,4)==throughput
    assert elapsed[math.ceil(.95*samples)-1]==p95
print('PASS: original 5 WB cases; 14/14 function statements, 8/8 outcomes; CFG 13/16; Selenium 3 PASS; Newman 10/10/0; both final JTL metrics independently recalculated.')

manifest = read_json('report/asset-provenance.json')
assert len(manifest) == 9
for entry in manifest:
    original = (ROOT / entry['source']).read_bytes()
    copy = (REPORT / entry['report_asset']).read_bytes()
    assert digest(original) == digest(copy) == entry['sha256'] and entry['unaltered']
integrity = read_json('evidence/postman/verification_corrected/evidence_integrity.json')
assert len(integrity['original_evidence_hashes']) == 16
for path, data in integrity['original_evidence_hashes'].items():
    assert digest((ROOT/path).read_bytes()) == data['baseline_sha256']
    assert (ROOT/path).read_bytes() == git('show', integrity['baseline_testing_commit']+':'+path)
original_selenium = git('ls-tree','-r','--name-only','b66d11d','evidence/selenium').decode().splitlines()
assert len(original_selenium) == 11
for path in original_selenium:
    assert (ROOT/path).read_bytes() == git('show','b66d11d:'+path)
print('PASS: 5 defect images + 3 Selenium images + CFG are byte-identical copies; 16 original API/JMeter and 11 Selenium paths match historical Git blobs.')
print(f'PDF: {len(doc)} pages; {pdf_path.stat().st_size} bytes; SHA-256 {digest(pdf_path.read_bytes())}')
print('No application, Selenium, pytest, Newman or JMeter tests executed. Visual review remains a separate human/agent inspection.')
