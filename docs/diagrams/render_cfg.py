"""Render the selected logical CFG; standard library plus rsvg-convert for PNG."""
from pathlib import Path
import json
import subprocess
from xml.sax.saxutils import escape

HERE = Path(__file__).resolve().parent
NODES = [
    ('N1', 'Start', 'start', 550, 70, '40'),
    ('N2', 'Open session and retrieve task', 'process', 550, 190, '41–43'),
    ('N3', 'Task is None?', 'decision', 550, 330, '44'),
    ('N4', 'Raise TaskNotFoundError', 'exception', 170, 330, '45'),
    ('N5', 'Title is not None?', 'decision', 550, 500, '46'),
    ('N6', 'Update title', 'process', 980, 500, '47'),
    ('N7', 'Deadline is not None?', 'decision', 550, 670, '48'),
    ('N8', 'Update deadline', 'process', 980, 670, '49'),
    ('N9', 'Completed is not None?', 'decision', 550, 840, '50'),
    ('N10', 'Update completion status', 'process', 980, 840, '51'),
    ('N11', 'Commit and initiate return', 'process', 550, 1020, '52–53'),
    ('N12', 'Close session in finally', 'finally', 550, 1190, '54–55'),
    ('N13', 'Exit', 'start', 550, 1350, 'Return / propagate'),
]
# Each path connects node boundaries. Data attributes allow independent audit.
EDGES = [
    ('N1','N2','', 'M550 102 V150'),
    ('N2','N3','', 'M550 230 V275'),
    ('N3','N4','True', 'M410 330 H320'),
    ('N3','N5','False', 'M550 385 V445'),
    ('N4','N12','', 'M170 370 V1190 H370'),
    ('N5','N6','True', 'M690 500 H830'),
    ('N5','N7','False', 'M550 555 V615'),
    ('N6','N7','', 'M980 540 V590 H550 V615'),
    ('N7','N8','True', 'M690 670 H830'),
    ('N7','N9','False', 'M550 725 V785'),
    ('N8','N9','', 'M980 710 V760 H550 V785'),
    ('N9','N10','True', 'M690 840 H830'),
    ('N9','N11','False', 'M550 895 V980'),
    ('N10','N11','', 'M980 880 V945 H550 V980'),
    ('N11','N12','', 'M550 1060 V1150'),
    ('N12','N13','', 'M550 1230 V1318'),
]

def main():
    assert len(NODES) == 13 and len(EDGES) == 16
    labels = {(a,b): t for a,b,t,_ in EDGES}
    for n in ['N3','N5','N7','N9']:
        assert {t for (a,b),t in labels.items() if a==n} == {'True','False'}
    model = {'nodes':[dict(id=n,label=t,kind=k,line=l) for n,t,k,x,y,l in NODES],
             'edges':[dict(source=a,target=b,label=t) for a,b,t,_ in EDGES]}
    (HERE/'update-task-cfg.json').write_text(json.dumps(model,indent=2)+'\n')
    mermaid=['flowchart TD']
    for n,t,k,x,y,l in NODES:
        text=f'{n}: {t}'
        mermaid.append(f'    {n}{{"{text}"}}' if k=='decision' else f'    {n}["{text}"]')
    for a,b,t,_ in EDGES:
        mermaid.append(f'    {a} -->|{t}| {b}' if t else f'    {a} --> {b}')
    (HERE/'update-task-cfg.mmd').write_text('\n'.join(mermaid)+'\n')
    svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1180" height="1450" viewBox="0 0 1180 1450">',
         '<title>TaskService.update_task — logical control flow</title>',
         '<desc>13 nodes, 16 edges, four explicit predicates. Finally runs before return or propagation.</desc>',
         '<defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0 0 L10 5 L0 10 Z" fill="#334155"/></marker></defs>',
         '<rect width="1180" height="1450" fill="#f8fafc"/>',
         '<g font-family="DejaVu Sans, sans-serif" font-size="16" fill="#0f172a">',
         '<text x="35" y="35" font-size="21" font-weight="bold">TaskService.update_task()</text>']
    coords={n:(x,y) for n,t,k,x,y,l in NODES}
    for i,(a,b,t,path) in enumerate(EDGES,1):
        svg.append(f'<g id="E{i}" data-source="{a}" data-target="{b}" data-label="{t}"><path d="{path}" fill="none" stroke="#334155" stroke-width="2.5" marker-end="url(#arrow)"/>')
        if t:
            x,y=coords[a]
            tx,ty=(x+195,y-12) if t=='True' and a!='N3' else ((x-205,y-12) if t=='True' else (x+15,y+88))
            svg.append(f'<text x="{tx}" y="{ty}" font-size="15" fill="#475569">{t}</text>')
        svg.append('</g>')
    for n,t,k,x,y,l in NODES:
        svg.append(f'<g id="{n}" data-kind="{k}">')
        fill={'decision':'#dbeafe','exception':'#fee2e2','finally':'#dcfce7','start':'#e2e8f0'}.get(k,'#ffffff')
        if k=='decision':
            svg.append(f'<polygon points="{x},{y-55} {x+140},{y} {x},{y+55} {x-140},{y}" fill="{fill}" stroke="#2563eb" stroke-width="2"/>')
        elif k=='start':
            svg.append(f'<rect x="{x-100}" y="{y-32}" width="200" height="64" rx="32" fill="{fill}" stroke="#64748b" stroke-width="2"/>')
        else:
            w=360 if n in ['N2','N11','N12'] else 300
            svg.append(f'<rect x="{x-w/2}" y="{y-40}" width="{w}" height="80" rx="10" fill="{fill}" stroke="#64748b" stroke-width="2"/>')
        svg.append(f'<text x="{x}" y="{y-8}" text-anchor="middle" font-weight="bold">{n}</text><text x="{x}" y="{y+16}" text-anchor="middle">{escape(t)}</text></g>')
    svg+=['<text x="35" y="1400" font-size="16">V(G) = 16 − 13 + 2 = 5 · Five basis paths · Nine feasible explicit decision paths</text>',
           '<text x="35" y="1428" font-size="14" fill="#475569">Explicit task-not-found path included; implicit database exceptions outside this model.</text>','</g></svg>']
    (HERE/'update-task-cfg.svg').write_text('\n'.join(svg)+'\n')
    subprocess.run(['rsvg-convert','-o',str(HERE/'update-task-cfg.png'),str(HERE/'update-task-cfg.svg')],check=True)
    print('Rendered SVG, PNG, Mermaid and graph model: 13 nodes / 16 edges.')

if __name__ == '__main__':
    main()
