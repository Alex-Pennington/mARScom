"""Compare loopback latency in ABBA order with identical inputs on Linux."""
import hashlib
import os
from pathlib import Path
import statistics
import sys
import tempfile

root, previous = [Path(a).resolve() for a in sys.argv[1:]]
sys.path.insert(0, str(root/'mARScom-audit'))
import pairs

os.sched_setaffinity(0, sorted(os.sched_getaffinity(0))[:2])
print('build,sha256,inbox_ms,ack_ms,enqueue_ms,messages')
for build in ('previous', 'network', 'network', 'previous'):
    binary = previous if build == 'previous' else root/'bP/appliance-core'
    timings = {'inbox': [], 'frame_ack': [], 'enqueue': []}

    def record(event, mode, trial, elapsed, ok, **kwargs):
        if not ok:
            raise ValueError((event, mode, trial))
        if event in timings:
            timings[event].append(elapsed*1000)

    with tempfile.TemporaryDirectory() as tmp:
        base = Path(tmp)
        (base/'P').symlink_to(root/'P')
        (base/'contracts').symlink_to(root/'contracts')
        (base/'bP').mkdir()
        (base/'bP/appliance-core').symlink_to(binary)
        pairs.phoenix(base, None, False, record, 25)
    if any(len(series) != 100 for series in timings.values()):
        raise ValueError('Incomplete loopback run')
    print(build, hashlib.sha256(binary.read_bytes()).hexdigest(),
          *(round(statistics.median(series), 4) for series in timings.values()), 100,
          sep=',', flush=True)
