"""Read-only core evidence audit: never imports or starts the application."""
from collections import Counter
from pathlib import Path
import ast
import csv
import hashlib
import html
import json
import re
import subprocess
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / 'evidence/manual/sqe-task1.wTi4kV'
RETRY = MAIN / 'stt-retry-20261129-174942'
APP = Path('/home/jordan/Desktop/SQE/task-manager')
PIN = '83d90a8b6bf970a93028e56f1dbe66926bbbeab0'


def rows(path):
    with (ROOT / path).open(newline='') as stream:
        values = list(csv.DictReader(stream))
    assert all(None not in row and None not in row.values() for row in values), path
    return values


def status(folder, label, expected):
    assert (folder / (label + '.status')).read_text().strip() == str(expected), label


def body(folder, label):
    return json.loads((folder / (label + '.body')).read_text())


def main():
    design = rows('tests/blackbox/test-cases.csv')
    results = rows('tests/manual/execution-results.csv')
    ids = [f'TC-{n:03}' for n in range(1, 31)]
    assert [x['Test case ID'] for x in design] == ids
    assert [x['Test case ID'] for x in results] == ids
    assert Counter(x['Testing technique'] for x in design) == dict(EP=7, BVA=6, DTT=4, STT=6, SBT=2, EG=5)
    assert Counter(x['Execution status'] for x in results) == dict(PASS=26, FAIL=4)
    assert all(x['Actual result'] == 'Not Executed' and x['Execution status'] == 'Not Run' for x in design)
    matrix = (ROOT / 'docs/requirement-traceability-matrix.md').read_text()
    assert re.findall(r'^\| (TC-\d{3}) \|', matrix, re.M) == ids
    for d, r in zip(design, results):
        for key in ['Test case ID', 'Test case title', 'Testing technique', 'Scenario ID', 'Requirement ID', 'Quality expectation', 'Expected result']:
            assert d[key] == r[key], (d['Test case ID'], key)
        assert d['Test data'] == r['Test inputs']
        assert r['Execution status'] == ('FAIL' if r['Test case ID'] in ['TC-026','TC-027','TC-028','TC-029'] else 'PASS')
        for path in r['Evidence reference'].split('; '):
            assert (ROOT / path).is_file(), path
        for ref in d['Requirement ID'].split(', '):
            assert re.fullmatch(r'FR-(0[1-9]|1[0-2])', ref)
        for ref in d['Scenario ID'].split(', '):
            assert re.fullmatch(r'TS-0[1-8]', ref)
    print('PASS: 30 unchanged designs, technique counts 7/6/4/6/2/5, current verdicts 26 PASS / 4 FAIL (86.67%).')

    requests = 0
    for path in MAIN.rglob('*.status'):
        requests += 1
        code = path.read_text().strip()
        headers = path.with_suffix('.headers').read_text()
        assert re.match(r'HTTP/\d\.\d ' + code, headers), path
        assert path.with_suffix('.transport').read_text().strip() == 'curl_exit=0', path
        payload = path.with_suffix('.body').read_text()
        if code in ('200','201'):
            json.loads(payload)
        if code == '204':
            assert payload == '', path
    assert requests == 176
    comparisons = 0
    for p in MAIN.rglob('*comparison.txt'):
        prefix = p.name.removesuffix('-comparison.txt')
        before, after = body(p.parent, prefix+'-before'), body(p.parent, prefix+'-after')
        b, a = {x['id'] for x in before}, {x['id'] for x in after}
        expected = f'Before count: {len(before)} After count: {len(after)}\nAdded IDs: {sorted(a-b)} Removed IDs: {sorted(b-a)}\n'
        assert p.read_text() == expected, p
        comparisons += 1
    assert comparisons == 23
    assert len(list(MAIN.rglob('*.png'))) == 23
    assert body(MAIN, 'TC-001-before') == []
    assert body(MAIN, 'TC-001-get') == dict(completed=False,deadline=None,id=1,title='Bilal')
    for n in [2,3,5,6,8,13,15,16,17]:
        cid=f'TC-{n:03}'
        assert body(MAIN,cid+'-before') == body(MAIN,cid+'-after') == []
        if n>3: status(MAIN,cid+'-post',400)
    for n in [4,7,9,10,11,12,14]:
        cid=f'TC-{n:03}'; status(MAIN,cid+'-post',201)
        expected=json.loads(design[n-1]['Test data'])
        saved=body(MAIN,cid+'-get')
        assert saved == body(MAIN,cid+'-post')
        assert saved == dict(id=1,completed=False,title=expected['title'],deadline=expected.get('deadline'))
        assert body(MAIN,cid+'-after') == [saved]
    for n, before, after in [(18,False,True),(19,True,False)]:
        cid=f'TC-{n:03}'
        assert body(RETRY,cid+'-setup-get')['completed'] is before
        assert body(RETRY,cid+'-after')['completed'] is after
    for n in [20,23]:
        status(RETRY,f'TC-{n:03}-after',404)
        assert body(RETRY,f'TC-{n:03}-after-list') == []
    status(RETRY,'TC-021-delete',204);status(RETRY,'TC-021-put',404);status(RETRY,'TC-021-get',404)
    assert body(RETRY,'TC-022-after')['title'] == 'STT TC-022 Updated'
    assert body(RETRY,'TC-022-after')['completed'] is False
    assert body(RETRY,'TC-024-created')[0]['title'] == 'Prepare SQE Presentation'
    for label in ['completed','refreshed']:
        assert body(RETRY,'TC-024-'+label) == dict(id=1,title='Finalize SQE Presentation',deadline=None,completed=True)
    assert body(RETRY,'TC-024-reopened')['completed'] is False
    status(RETRY,'TC-024-deleted',404)
    assert (RETRY/'TC-025-before-get.body').read_bytes() == (RETRY/'TC-025-after-get.body').read_bytes()
    assert (MAIN/'TC-025-database-path.txt').read_text().splitlines() == ['/tmp/sqe-task1.wTi4kV/TC-025/tasks.db']*2
    log=(MAIN/'server-main.log').read_text()
    assert 'NOT NULL constraint failed: tasks.title' in log
    assert 'TypeError: strptime() argument 1 must be str, not int' in log
    for n in [26,27]:
        cid=f'TC-{n:03}';status(RETRY,cid+'-post',500)
        assert body(RETRY,cid+'-before') == body(RETRY,cid+'-after') == []
    status(RETRY,'TC-028-post',201)
    assert body(RETRY,'TC-028-post') == dict(id=1,title='   ',deadline=None,completed=False)
    for label in ['setup','before-get','put','get']:
        assert body(RETRY,'TC-029-'+label) == dict(id=2,title='EG TC-029',deadline='2026-12-01',completed=False)
    status(RETRY,'TC-029-put',200)
    for label,code in [('delete1',204),('delete2',404),('get',404)]:status(RETRY,'TC-030-'+label,code)
    print('PASS: 176 complete HTTP captures, 23 recomputed comparisons, 23 existing screenshots; selected states and four failures reconciled.')

    hashed=0
    for entry in rows('evidence/audit/original-artifacts.csv'):
        p=ROOT/entry['Path']
        if not p.exists() and entry['Preservation'].startswith('Unchanged; retained locally'):
            continue  # Generated HTML rebuild metadata is intentionally not committed.
        assert hashlib.sha256(p.read_bytes()).hexdigest() == entry['SHA-256'], p
        hashed+=1
    assert len(rows('evidence/audit/original-artifacts.csv')) == 770
    tracked=set(subprocess.check_output(['git','-C',str(ROOT),'ls-files'],text=True).splitlines())
    manifest=[r for r in rows('evidence/audit/original-artifacts.csv') if r['Path'] in tracked]
    blobs=subprocess.check_output(['git','-C',str(ROOT),'cat-file','--batch'],
        input=''.join(':'+r['Path']+'\n' for r in manifest).encode())
    position=0
    for entry in manifest:
        end=blobs.index(b'\n',position)
        size=int(blobs[position:end].split()[2]);start=end+1
        assert hashlib.sha256(blobs[start:start+size]).hexdigest()==entry['SHA-256']
        position=start+size+1
    assert len(manifest)==768
    print(f'PASS: original artifact hashes unchanged ({hashed} local files of 770; all 768 committed evidence blobs match; two rebuild-control files stay local).')

    filecov=next(iter(json.loads((ROOT/'evidence/whitebox/coverage.json').read_text())['files'].values()))
    f=filecov['functions']['TaskService.update_task'];s=f['summary'];whole=filecov['summary']
    assert (s['covered_lines'],s['num_statements'],s['missing_lines'],s['covered_branches'],s['num_branches'],s['missing_branches']) == (14,14,0,8,8,0)
    expected_branches=[[44,45],[44,46],[46,47],[46,48],[48,49],[48,50],[50,51],[50,52]]
    assert f['executed_branches'] == expected_branches and f['missing_branches'] == []
    assert (whole['covered_lines'],whole['num_statements'],whole['missing_lines'],whole['covered_branches'],whole['num_branches']) == (25,52,27,8,12)
    assert whole['percent_covered'] == 51.5625 and whole['percent_covered_display'] == '52'
    assert '5 passed in 0.41s' in (ROOT/'evidence/whitebox/pytest-results.txt').read_text()
    for directory in [ROOT/'evidence/whitebox', ROOT/'evidence/whitebox/safety-verification']:
        suite=ET.parse(directory/'pytest-results.xml').find('.//testsuite')
        assert suite is not None and suite.get('tests')=='5'
        assert all(suite.get(k)=='0' for k in ['errors','failures','skipped'])
        assert len(suite.findall('testcase'))==5
    verify=next(iter(json.loads((ROOT/'evidence/whitebox/safety-verification/coverage.json').read_text())['files'].values()))
    assert verify['functions']['TaskService.update_task']['summary'] == s
    assert verify['summary'] == whole
    assert '5 passed in 0.49s' in (ROOT/'evidence/whitebox/safety-verification/pytest-results.txt').read_text()
    # Assertions and test actions are unchanged, while fixture implementation differs.
    def test_asts(path):
        return {n.name:ast.dump(n) for n in ast.parse(path.read_text()).body if isinstance(n,ast.FunctionDef) and n.name.startswith('test_wb')}
    assert test_asts(ROOT/'tests/whitebox/test_update_task.py') == test_asts(ROOT/'evidence/whitebox/original-test_update_task.py')
    assert len(test_asts(ROOT/'tests/whitebox/test_update_task.py'))==5
    report=(ROOT/'evidence/whitebox/coverage-html/z_689a77eaf4c7614c_services_py.html').read_text()
    source_lines={int(n):html.unescape(re.sub('<[^>]+>','',code)).replace('\xa0',' ').rstrip()
        for n,code in re.findall(r'<p[^>]*>\s*<span class="n"><a id="t(\d+)".*?</span><span class="t">(.*?)</span><span class="r">',report)}
    if (APP/'services.py').exists():
        original=(APP/'services.py').read_text().splitlines()
        assert all(source_lines[n]==original[n-1].rstrip() for n in range(1,67))
    function_html=(ROOT/'evidence/whitebox/coverage-html/function_index.html').read_text()
    assert 'data-ratio="14 14">100%' in function_html and 'data-ratio="8 8">100%' in function_html
    print('PASS: original five PASS / 0.41 s preserved; separate verification five PASS / 0.49 s; function 14/14 statements and 8/8 branches, file and HTML/source metrics reconciled.')

    graph=json.loads((ROOT/'docs/diagrams/update-task-cfg.json').read_text())
    edges={(x['source'],x['target'],x['label']) for x in graph['edges']}
    expected={('N1','N2',''),('N2','N3',''),('N3','N4','True'),('N3','N5','False'),('N4','N12',''),('N5','N6','True'),('N5','N7','False'),('N6','N7',''),('N7','N8','True'),('N7','N9','False'),('N8','N9',''),('N9','N10','True'),('N9','N11','False'),('N10','N11',''),('N11','N12',''),('N12','N13','')}
    assert edges == expected and len(graph['nodes'])==13
    analysis=(ROOT/'docs/white-box-testing.md').read_text()
    for node in graph['nodes']:
        assert f"| {node['id']} | {node['label']} | {node['line']} |" in analysis
    for i,edge in enumerate(graph['edges'],1):
        assert f"| E{i} | {edge['source']} | {edge['target']} | {edge['label'] or 'Unconditional'} |" in analysis
    svg=ET.parse(ROOT/'docs/diagrams/update-task-cfg.svg')
    svgedges={(x.get('data-source'),x.get('data-target'),x.get('data-label')) for x in svg.iter() if x.get('data-source')}
    assert svgedges == edges
    mermaid=(ROOT/'docs/diagrams/update-task-cfg.mmd').read_text()
    mm={(a,b,t) for a,t,b in re.findall(r'(N\d+) -->\|(True|False)\| (N\d+)',mermaid)}
    mm|={(a,b,'') for a,b in re.findall(r'(N\d+) --> (N\d+)',mermaid)}
    assert mm == edges
    adjacent={n['id']:[] for n in graph['nodes']}
    for a,b,t in edges:adjacent[a].append(b)
    def allpaths(n,path):
        if n=='N13':return [path+[n]]
        return [p for child in adjacent[n] for p in allpaths(child,path+[n])]
    feasible=allpaths('N1',[])
    assert len(feasible)==9 and len(edges)-len(graph['nodes'])+2==5
    basis=[[1,2,3,4,12,13],[1,2,3,5,7,9,11,12,13],
           [1,2,3,5,6,7,9,11,12,13],[1,2,3,5,7,8,9,11,12,13],
           [1,2,3,5,7,9,10,11,12,13]]
    for sequence in basis:
        assert ['N'+str(n) for n in sequence] in feasible
    ordered=sorted((a,b) for a,b,t in edges)
    vectors=[]
    for path in basis:
        used={('N'+str(a),'N'+str(b)) for a,b in zip(path,path[1:])}
        vectors.append(sum(1<<i for i,e in enumerate(ordered) if e in used))
    pivots={}
    for value in vectors:
        while value:
            bit=value.bit_length()-1
            if bit not in pivots:
                pivots[bit]=value
                break
            value ^= pivots[bit]
    assert len(pivots)==5
    assert (ROOT/'docs/diagrams/update-task-cfg.png').read_bytes().startswith(b'\x89PNG\r\n\x1a\n')
    source=APP/'services.py'
    if source.exists():
        snippet=re.search(r'```python\n(.*?)\n```',(ROOT/'docs/white-box-testing.md').read_text(),re.S).group(1)
        assert snippet == '\n'.join(source.read_text().splitlines()[39:55])
    print('PASS: CFG SVG/Mermaid/model agree on 13 nodes / 16 edges; V(G)=5 and nine feasible paths; source excerpt matches lines 40–55.')

    local_links=0;bashblocks=0
    docs=[ROOT/'README.md', *ROOT.glob('docs/**/*.md'), *ROOT.glob('tests/**/*.md'), *ROOT.glob('evidence/**/*.md')]
    docs=[p for p in docs if '.pytest_cache' not in p.parts]
    for p in docs:
        text=p.read_text()
        for target in re.findall(r'!?\[[^\]]*\]\(([^)]+)\)',text):
            if target.startswith(('http://','https://','#','mailto:')):continue
            target=target.split('#')[0]
            assert (p.parent/target).exists(),(p,target)
            local_links+=1
        for block in re.findall(r'```bash\n(.*?)```',text,re.S):
            result=subprocess.run(['bash','-n'],input=block,text=True,capture_output=True)
            assert result.returncode==0,(p,result.stderr)
            bashblocks+=1
    if APP.exists():
        assert subprocess.check_output(['git','-C',str(APP),'rev-parse','HEAD'],text=True).strip()==PIN
        assert subprocess.run(['git','-C',str(APP),'diff','--quiet']).returncode==0
        protected=json.loads((ROOT/'evidence/whitebox/safety-verification/protected-file-integrity.json').read_text())
        assert protected['before']==protected['after'] and protected['unchanged'] is True
        for p,digest in protected['after'].items():
            if Path(p).exists():assert hashlib.sha256(Path(p).read_bytes()).hexdigest()==digest,p
    staged=subprocess.check_output(['git','-C',str(ROOT),'diff','--cached','--name-only'],text=True).splitlines()
    for p in staged:
        assert not p.startswith(('tests/selenium/','tests/postman/','tests/jmeter/','evidence/selenium/','evidence/postman/','evidence/jmeter/'))
        assert not re.search(r'(^|/)(\.venv[^/]*|node_modules|__pycache__|\.pytest_cache)(/|$)|\.(db|sqlite|sqlite3|pyc)$|(^|/)\.coverage$',p),p
    print(f'PASS: {local_links} local documentation links, {bashblocks} Bash blocks syntax-only; original tracked source/protected database hashes unchanged; staged boundaries checked.')
    print('No black-box requests, application startup or table operations performed by this audit script.')

if __name__ == '__main__':
    main()
