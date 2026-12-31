import json,sys
for k in sys.argv[1:]:
    j=json.load(open(f'ph/{k}/m.gltf')); print('==',k,[ (n.get('name'),[round(x,2) for x in n.get('translation',[0,0,0])],sum(j['accessors'][p['indices']]['count']//3 for p in j['meshes'][n['mesh']]['primitives']) if 'mesh' in n else '-') for n in j['nodes']][:14],[m['name'] for m in j['materials']],[i['uri'] for i in j['images']][:9])
