"""Run the same projections on AuraDB Free without the GDS plugin."""
import networkx as nx
from db import rows


def free_steps(q, steps):
    if q == 'Q2':
        return [
            steps[1].split('WITH gds.graph.project')[0] +
            'RETURN a.id AS src, b.id AS dst',
            steps[-1].replace('coalesce(x.skor_betweenness, 0)', 'coalesce($scores[x.id], 0)'),
        ]
    return [
        steps[1].split('WITH gds.graph.project')[0] +
        'RETURN a.id AS src, b.id AS dst, a.nama AS asal, b.nama AS akhir, r.biaya_rp_per_kg AS biaya',
        steps[-1].split('CALL gds.shortestPath')[0] +
        'RETURN DISTINCT g.id AS src, t.id AS dst, g.wilayah AS sentra, butuh',
        '''UNWIND $paths AS p
RETURN p.sentra AS sentra_alternatif, toInteger(p.biaya) AS biaya_rp_per_kg,
       round(p.butuh, 1) AS kekurangan_ton,
       round(p.biaya * p.butuh / 1000.0, 1) AS estimasi_total_biaya_juta_rp,
       p.jalur AS jalur ORDER BY biaya_rp_per_kg ASC''',
    ]


def calculate(session, q, params, steps, computed):
    edges = rows(session, steps[0], params)
    if q == 'Q2':
        graph = nx.DiGraph((e['src'], e['dst']) for e in edges)
        scores = nx.betweenness_centrality(graph, normalized=False)
        computed['scores'] = scores
        return rows(session, steps[1], {**params, **computed})

    graph = nx.MultiDiGraph()
    names = {}
    for e in edges:
        graph.add_edge(e['src'], e['dst'], biaya=float(e['biaya']))
        names[e['src']], names[e['dst']] = e['asal'], e['akhir']
    paths = []
    for candidate in rows(session, steps[1], params):
        try:
            cost, route = nx.single_source_dijkstra(
                graph, candidate['src'], candidate['dst'], weight='biaya')
        except (nx.NetworkXNoPath, nx.NodeNotFound):
            continue
        paths.append({**candidate, 'biaya': cost, 'jalur': [names[n] for n in route]})
    computed['paths'] = paths
    return rows(session, steps[2], computed)
