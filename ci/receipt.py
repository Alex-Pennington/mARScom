"""Write station-candidate.json from an assembled pair with check-candidate.py's own functions."""
import importlib.util
import json
from pathlib import Path
import sys

index, base = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
spec = importlib.util.spec_from_file_location('cc', index/'check-candidate.py')
cc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cc)
old = json.loads((index/'station-candidate.json').read_text())
station, core = base/'station', base/'station-core/P'
new = dict(old)
new['station-pins.txt'] = cc.digest(index/'station-pins.txt')
new['station-files.txt'] = cc.digest(index/'station-files.txt')
new['core'] = cc.source_id(core/'src/appliance-core')
for field, root, ref in [('commit', station, 'HEAD'), ('tree', station, 'HEAD^{tree}'), ('base', station, 'HEAD^'),
                         ('core_commit', core, 'HEAD'), ('core_tree', core, 'HEAD^{tree}'), ('core_base', core, 'HEAD^')]:
    new[field] = cc.git(root, 'rev-parse', ref)
(index/'station-candidate.json').write_text(json.dumps(new, indent=2)+'\n')
print(json.dumps(new, indent=2))
