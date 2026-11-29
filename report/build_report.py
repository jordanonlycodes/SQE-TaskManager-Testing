"""Rebuild the report from preserved evidence; never starts the application/tests."""
from pathlib import Path
import csv, json, re, math, hashlib, shutil, subprocess, sys, zipfile
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT/'report'
ASSETS = OUT/'assets'
GEN = OUT/'generated'
BASE = 'b11a776570d5f80af8cd9613484c3a5d5551bb7a'
URL = f'https://github.com/jordanonlycodes/SQE-TaskManager-Testing/blob/{BASE}/'
for d in [ASSETS,GEN]: d.mkdir(exist_ok=True)
def q(s): return json.dumps(str(s),ensure_ascii=False)
def cell(s): return '['+'#text('+q(s)+')'+']'
def link(p,label=None): return '#link('+q(URL+p)+')['+ '#text('+q(label or p)+')'+']'
def table(cap,headers,rows,widths=None,size='8.6pt'):
 return '#tbl('+q(cap)+', ('+','.join(cell(h) for h in headers)+',), (\n'+''.join('('+','.join(x if isinstance(x,str) and x.startswith('[') else cell(x) for x in row)+',),\n' for row in rows)+'), widths: '+(widths or '('+','.join('1fr' for _ in headers)+',)')+', size: '+size+')\n'
def md_tables(path):
 groups=[];cur=[]
 for line in (ROOT/path).read_text().splitlines():
  if line.startswith('|'):
   row=[x.strip().replace('`','') for x in line.strip('|').split('|')]
   if not all(re.fullmatch(r':?-+:?',x) for x in row):cur.append(row)
  elif cur:groups.append(cur);cur=[]
 if cur:groups.append(cur)
 return groups
def write(name,s): (GEN/name).write_text('#import "../style.typ": *\n'+s)
def fig(path,caption,width='100%'):return '#figure(image('+q(path)+', width: '+width+'), caption: ['+caption+'])\n'
# Freeze authoritative imports as readable Typst, preserving canonical inputs/outcomes.
design=list(csv.DictReader((ROOT/'tests/blackbox/test-cases.csv').open()))
results=list(csv.DictReader((ROOT/'tests/manual/execution-results.csv').open()))
assert len(design)==len(results)==30
assert sum(r['Execution status']=='PASS' for r in results)==26
req=md_tables('docs/functional-requirements.md')
write('requirements.typ',table('Functional requirement baseline and provenance',req[0][0],req[0][1:], '(13mm,43mm,18mm,1fr)', '8.3pt'))
write('quality.typ',table('Proposed quality expectations (not confirmed specifications)',req[1][0],req[1][1:], '(14mm,1fr,33mm,1fr)','8.3pt'))
sc=md_tables('docs/test-scenarios.md')[0]
write('scenarios.typ',table('Eight canonical test scenarios',sc[0],sc[1:],'(14mm,40mm,30mm,1fr)','8.6pt'))
for tech in ['EP','BVA','DTT','STT','SBT','EG']:
 rows=[]
 for d in design:
  if d['Testing technique']!=tech:continue
  action=''
  if tech=='STT':action=' Action: '+{'TC-018':'check checkbox.','TC-019':'uncheck checkbox.','TC-020':'delete completed task.','TC-021':'PUT using deleted ID; no intervening creation.','TC-022':'edit title to STT TC-022 Updated.','TC-023':'delete incomplete task.'}[d['Test case ID']]
  rows.append([d['Test case ID']+'\n'+d['Interface'],d['Test data']+action,d['Expected result']])
 write('design-'+tech+'.typ',table(tech+' canonical cases: inputs and unchanged expected outcomes',['Case / interface','Input and operation','Expected outcome'],rows,'(23mm,1.1fr,1fr)','8.6pt'))
# All actual text is imported exactly. Compact evidence key links to complete per-case index.
for start in range(0,30,5):
 rows=[]
 for r in results[start:start+5]:
  cid=r['Test case ID'];paths=r['Evidence reference'].split('; ')
  primary=next((p for p in paths if p.endswith(('-post.body','-put.body','-get.body','-after.body'))),paths[0])
  evidence='['+link(primary,'Primary saved record')+'; '+link('tests/manual/execution-summary.md#'+cid.lower()+'--'+ '', 'full ledger')+']'
  # Use the stable full ledger file; heading fragments are not guessed.
  evidence='['+link(primary,'Primary record')+'; '+link('tests/manual/execution-results.csv','complete evidence list')+'\n'+ '#text('+q(r.get('Related defect ID','None'))+')'+']'
  rows.append([cell(cid+' · '+r['Execution status']+'\n'+r['Test inputs']+'\nExpected: '+r['Expected result']),cell(r['Actual result']),evidence])
 write('manual-'+str(start//5+1)+'.typ',table(f'Manual execution ledger: TC-{start+1:03}–TC-{start+5:03}',['Case, input and expected result','Actual result (verbatim ledger text)','Evidence / defect'],rows,'(58mm,1fr,27mm)','8.2pt'))
# WB mappings are taken from the model and documented original five cases.
g=json.loads((ROOT/'docs/diagrams/update-task-cfg.json').read_text())
assert len(g['nodes'])==13 and len(g['edges'])==16
write('cfg-tables.typ',table('CFG node mapping',['Node','Operation','Source line(s)'],[[n['id'],n['label'],n['line']] for n in g['nodes']], '(16mm,1fr,30mm)','8.5pt')+table('All sixteen CFG edges',['Edge','From','To','Condition'],[[f'E{i}',e['source'],e['target'],e['label'] or 'Unconditional'] for i,e in enumerate(g['edges'],1)],'(18mm,22mm,22mm,1fr)','8.3pt'))
wb=md_tables('docs/white-box-testing.md')
write('wb-paths.typ',table('Independent basis paths and their tests',wb[2][0],wb[2][1:], '(15mm,1fr,20mm,45mm)','8.2pt')+table('White-box case inputs and observed assertions',wb[3][0],wb[3][1:], '(22mm,44mm,1fr,18mm)','8.5pt'))
write('coverage.typ',table('Measured coverage by scope',wb[4][0],wb[4][1:],'(1fr,18mm,18mm,18mm,35mm)','8.8pt'))
source=subprocess.check_output(['git','-C',str(ROOT.parent/'task-manager'),'show','83d90a8:services.py']).decode().splitlines()[39:55]
write('function.typ','#raw('+q('\n'.join(f'{i:2}  {line}' for i,line in enumerate(source,40)))+', block: true, lang: "python")\n')
# Collection and actual execution agree by item name; response bodies are real recorded bytes.
c=json.loads((ROOT/'tests/postman/TaskManager_API_Testing_Collection.json').read_text())
n=json.loads((ROOT/'evidence/postman/verification_corrected/newman-results.json').read_text())['run']
assert n['stats']['requests']['total']==n['stats']['assertions']['total']==10 and not n['failures']
apirows=[]
for item,e in zip(c['item'],n['executions']):
 assert item['name']==e['item']['name']
 method=item['request']['method'];url=item['request']['url']['raw'].replace('{{base_url}}','').replace('{{task_id}}','{id}')
 payload=item['request'].get('body',{}).get('raw','No body')
 if payload != 'No body': payload=json.dumps(json.loads(payload),indent=0,ensure_ascii=False)
 body=bytes(e['response']['stream']['data']).decode().strip();status=e['response']['code']
 if body.startswith('<!doctype'):body=re.search(r'<p>(.*?)</p>',body,re.S).group(1)
 if not body:body='Empty response body'
 elif body.startswith(('{','[')):body=json.dumps(json.loads(body),indent=0,ensure_ascii=False)
 expected=[200,201,200,200,200,204,404,400,400,200][len(apirows)]
 assert status==expected
 apirows.append([item['name'],method+' '+url+'\n'+payload,str(expected)+' / '+str(status)+' · PASS',body])
for part in range(2):write('api-'+str(part+1)+'.typ',table('Corrected Postman request execution, '+('creation and update' if part==0 else 'deletion and negative checks'),['Collection item','Method, endpoint and payload','Expected / actual status','Observed response'],apirows[part*5:part*5+5], '(34mm,54mm,24mm,1fr)','8.3pt'))
# Traceability appendix: complete original matrix and integrated supplement.
rt=md_tables('docs/requirement-traceability-matrix.md')
write('traceability.typ',table('Full original requirement-to-scenario/case traceability',rt[0][0],rt[0][1:], '(19mm,27mm,40mm,25mm,30mm,1fr)','8.1pt')+table('Quality expectation traceability',rt[1][0],rt[1][1:], '(22mm,30mm,1fr,30mm,1fr)','8.5pt'))
write('integrated-trace.typ',table('Complementary integrated coverage without changing the 30 manual cases',rt[-1][0],rt[-1][1:], '(38mm,1fr,1fr)','8.5pt'))
# Asset copies are byte-for-byte authentic; no screenshots are edited.
manifest=[]
for path in sorted((ROOT/'evidence/defects/screenshots').glob('*.png')):
 dest=ASSETS/path.name;shutil.copyfile(path,dest);manifest.append((path,dest))
seldir=ROOT/'evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb'
for path in sorted(seldir.glob('*.png')):
 dest=ASSETS/('selenium-'+path.name);shutil.copyfile(path,dest);manifest.append((path,dest))
path=ROOT/'docs/diagrams/update-task-cfg.svg';dest=ASSETS/path.name;shutil.copyfile(path,dest);manifest.append((path,dest))
(OUT/'asset-provenance.json').write_text(json.dumps([{'source':str(a.relative_to(ROOT)),'report_asset':str(b.relative_to(OUT)),'sha256':hashlib.sha256(a.read_bytes()).hexdigest(),'unaltered':a.read_bytes()==b.read_bytes()} for a,b in manifest],indent=2)+'\n')
# New charts visualize recorded data, not execution screenshots.
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.titleweight':'bold','svg.fonttype':'none'})
navy='#203954';accent='#4e7b82';fail='#ad6152'
fig,ax=plt.subplots(figsize=(8,3));names=['EP','BVA','DTT','STT','SBT','EG'];passes=[7,6,4,6,2,1];fails=[0,0,0,0,0,4]
ax.bar(names,passes,color=navy,label='PASS');ax.bar(names,fails,bottom=passes,color=fail,label='FAIL');ax.set_ylabel('Formal cases');ax.set_ylim(0,8);ax.set_yticks(range(9));ax.legend(frameon=False,ncol=2,loc='upper right');ax.set_title('Manual execution: 26 PASS / 4 FAIL (30 cases)',loc='left',pad=14)
for i,(a,b) in enumerate(zip(passes,fails)):ax.text(i,a+b+.12,str(a+b),ha='center')
fig.tight_layout();fig.savefig(ASSETS/'manual-results.svg');plt.close(fig)
metrics=[]
for u in [5,20]:
 rows=list(csv.DictReader((ROOT/f'evidence/jmeter/results_{u}_users.jtl').open()));v=sorted(int(r['elapsed']) for r in rows);window=max(int(r['timeStamp'])+int(r['elapsed']) for r in rows)-min(int(r['timeStamp']) for r in rows)
 metrics.append([sum(v)/len(v),len(v)*1000/window,v[math.ceil(.95*len(v))-1]])
fig,axs=plt.subplots(1,3,figsize=(9,3.3))
for i,(title,unit) in enumerate([('Mean response','ms'),('Throughput','requests/s'),('Nearest-rank p95','ms')]):
 vals=[m[i] for m in metrics];axs[i].bar(['5 users','20 users'],vals,color=[navy,accent]);axs[i].set_title(title,fontsize=10);axs[i].set_ylabel(unit);axs[i].set_ylim(0,max(vals)*1.25)
 for j,v in enumerate(vals):axs[i].text(j,v+max(vals)*.035,f'{v:.2f}' if i<2 else str(v),ha='center',fontsize=9)
fig.tight_layout();fig.savefig(ASSETS/'performance-comparison.svg');plt.close(fig)
# Reproducible architecture and lifecycle drawings are source-derived illustrations.
def svg(name,body,w=1000,h=330):
 (ASSETS/name).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs><marker id="arrow" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto"><path d="M0 0 L8 4 L0 8" fill="{navy}"/></marker></defs><rect width="100%" height="100%" fill="white"/><g font-family="DejaVu Sans, sans-serif" font-size="19" fill="{navy}">'+body+'</g></svg>')
def box(x,y,w,h,lines):
 return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="7" fill="#edf1f5" stroke="{navy}"/>'+''.join(f'<text x="{x+w/2}" y="{y+30+i*25}" text-anchor="middle">{s}</text>' for i,s in enumerate(lines))
def arrow(x,y,xx,yy,label='',dy=-10):return f'<path d="M{x} {y} L{xx} {yy}" fill="none" stroke="{navy}" stroke-width="2" marker-end="url(#arrow)"/><text x="{(x+xx)/2}" y="{(y+yy)/2+dy}" text-anchor="middle" font-size="16">{label}</text>'
svg('architecture.svg',box(5,60,195,115,['Browser','HTML / Bootstrap','JavaScript fetch'])+box(280,60,210,115,['Flask app.py','routes.py','HTTP / JSON'])+box(565,60,190,115,['services.py','TaskService','SQLAlchemy ORM'])+box(820,60,175,115,['database.py','models.Task','SQLite tasks.db'])+arrow(200,112,280,112,'HTTP')+arrow(490,112,565,112,'calls')+arrow(755,112,820,112,'SQL')+'<text x="500" y="235" text-anchor="middle">GET / serves static/index.html; API and UI share one origin.</text><text x="500" y="270" text-anchor="middle">SQLite path is relative to the server working directory.</text>',h=300)
svg('lifecycle.svg',box(10,80,190,70,['Nonexistent'])+box(290,80,185,70,['Incomplete'])+box(650,80,180,70,['Completed'])+box(410,290,180,70,['Deleted'])+arrow(200,112,290,112,'Create')+arrow(475,95,650,95,'Check')+arrow(650,140,475,140,'Uncheck',28)+arrow(380,150,460,290,'Delete',-12)+arrow(730,150,550,290,'Delete',5)+'<path d="M300 80 C240 25 480 25 460 80" fill="none" stroke="#203954" stroke-width="2" marker-end="url(#arrow)"/><text x="375" y="22" text-anchor="middle" font-size="16">Edit title; stays incomplete</text><text x="500" y="405" text-anchor="middle">Deleted-ID PUT → HTTP 404; remains absent (no intervening creation).</text>',w=850,h=435)
svg('boundary.svg','<line x1="60" y1="90" x2="940" y2="90" stroke="#203954" stroke-width="3"/>'+''.join(f'<circle cx="{x}" cy="90" r="7" fill="{fail if i in [0,5] else accent}"/><text x="{x}" y="55" text-anchor="middle">{v}</text><text x="{x}" y="130" text-anchor="middle" font-size="16">{b}</text><text x="{x}" y="160" text-anchor="middle" font-size="16">TC-{8+i:03}</text>' for i,(x,v,b) in enumerate(zip([60,230,400,600,770,940],['00','01','02','29','30','31'],['min−1','min','min+1','max−1','max','max+1'])))+'<text x="500" y="210" text-anchor="middle">November 2026 held constant • valid day interval: 1–30</text>',h=235)
# Exact formatted extracts are explicitly captioned as excerpts, not screenshots.
console=(ROOT/'evidence/postman/verification_corrected/newman-console.txt').read_text()
write('newman-excerpt.typ','#raw('+q('\n'.join(x for x in console.splitlines() if x.startswith(('→','  GET','  POST','  PUT','  DELETE','  √'))))+',block:true)\n')
# Extract only the archived dashboard statistics, with no load execution.
statrows=[]
for u in [5,20]:
 with zipfile.ZipFile(ROOT/f'evidence/jmeter/report_{u}_users.zip') as z:
  stats=json.loads(z.read(f'report_{u}_users/statistics.json'))['Total']
 statrows.append([str(u),str(stats['sampleCount']),str(stats['errorCount']),f"{stats['meanResTime']:.2f}",f"{stats['pct2ResTime']:.2f}",f"{stats['throughput']:.4f}"])
write('dashboard-stats.typ',table('Formatted excerpt from archived statistics.json (interpolated p95)', ['Users','Samples','Errors','Mean ms','Dashboard p95 ms','Throughput /s'],statrows,'(18mm,23mm,20mm,25mm,1fr,1fr)','8.6pt'))
index=[
('Requirements / scenarios','docs/functional-requirements.md','docs/test-scenarios.md'),
('Six techniques / full canonical designs','docs/black-box-testing.md','tests/blackbox/test-cases.md'),
('Design CSV / actual manual ledger','tests/blackbox/test-cases.csv','tests/manual/execution-results.csv'),
('Case narratives / raw manual index','tests/manual/execution-summary.md','evidence/manual/README.md'),
('Traceability / environment','docs/requirement-traceability-matrix.md','docs/test-environment.md'),
('WB analysis / original tests','docs/white-box-testing.md','tests/whitebox/test_update_task.py'),
('CFG vector / model','docs/diagrams/update-task-cfg.svg','docs/diagrams/update-task-cfg.json'),
('WB results / coverage','evidence/whitebox/pytest-results.txt','evidence/whitebox/coverage.json'),
('WB function extraction / HTML','evidence/whitebox/function-coverage.txt','evidence/whitebox/coverage-html/index.html'),
('Defect register / screenshot provenance','evidence/defects/defect-register.md','evidence/defects/screenshots/README.md'),
('Selenium runner / final execution','tests/selenium/run.js','evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/test-report.json'),
('Selenium log / all screenshot paths','evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/execution.log','evidence/selenium/README.md'),
('Corrected Postman collection / results','tests/postman/TaskManager_API_Testing_Collection.json','evidence/postman/verification_corrected/newman-results.json'),
('API console / safety provenance','evidence/postman/verification_corrected/newman-console.txt','evidence/postman/verification_corrected/README.md'),
('JMeter plan / comparison','tests/jmeter/TaskManager_Load_Test.jmx','evidence/jmeter/performance_comparison.md'),
('Final raw JTLs','evidence/jmeter/results_5_users.jtl','evidence/jmeter/results_20_users.jtl'),
('Dashboards','evidence/jmeter/report_5_users.zip','evidence/jmeter/report_20_users.zip'),
('Integrity / integrated audit','evidence/audit/original-artifacts.csv','docs/final-integration-audit.md')]
write('artifact-index.typ',table('Repository artifact index (links pinned to integrated baseline)', ['Content','Repository-relative files'],[[label,'['+link(a)+'\\ '+link(b)+']'] for label,a,b in index],'(43mm,1fr)','8pt'))

# Normalize whitespace only in newly generated charts (never in copied evidence).
for name in ['manual-results.svg', 'performance-comparison.svg']:
 p=ASSETS/name
 p.write_text('\n'.join(line.rstrip() for line in p.read_text().splitlines())+'\n')

# Pin reproduction dependencies in requirements-report.txt externally, not a project environment.
if '--prepare-only' not in sys.argv:
 import typst
 typst.compile(str(OUT/'SQE_Assignment_3_Final_Report.typ'),output=str(OUT/'SQE_Assignment_3_Final_Report.pdf'),root=str(ROOT))
 print('Rendered',OUT/'SQE_Assignment_3_Final_Report.pdf')
