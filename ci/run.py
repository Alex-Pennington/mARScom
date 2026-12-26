"""Run one suite job's cases on the head tree. A case that fails runs again on the base tree, and only a
failure the base does not have turns the job red. Failures the base has too are printed by name.

A new failure has to repeat on the head to count; one that does not is printed as FLAKY.

run.py KIND CASE...     (as the bench user, in the directory setup.sh made)
HEADS and BASE name the commits, as OWNER=SHA words."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from assemble import assemble  # noqa: E402

PASS, FAIL = 'PASS', 'FAIL'
ANSI = re.compile(r'\x1b\[[0-9;]*[A-Za-z]')


class Side:
    def __init__(self, work, name, overrides, web):
        self.root = work/name
        self.name, self.web = name, web
        assemble(HERE.parent, self.root, overrides)
        self.suite = self.root/'s'
        self.station = self.suite/'station'
        self.core = self.suite/'station-core/P'
        self.logs = self.root/'logs'
        self.units = self.root/'units'
        for d in (self.logs, self.units, self.station/'.t/tmp'):
            d.mkdir(parents=True, exist_ok=True)
        self.env = dict(os.environ, GALE_NO_TABLE='1', GALE_UNIT_LOGS=str(self.units), GALE_CORE_DIR=str(self.core))
        self.ready = set()
        if web:
            self.npm(self.station/'apps/gale-web')

    def command(self, label, argv, cwd=None, env=None, timeout=4500):
        """Run one command, its output in logs/LABEL.log. Returns (exit code, output)."""
        log = self.logs/(re.sub(r'[^A-Za-z0-9]+', '-', label) + '.log')
        with log.open('a') as f:
            start = f.tell()
            try:
                rc = subprocess.run([str(a) for a in argv], cwd=cwd or self.station, env=env or self.env,
                                    stdin=subprocess.DEVNULL, stdout=f, stderr=subprocess.STDOUT, timeout=timeout).returncode
            except subprocess.TimeoutExpired:
                f.write(f'\nFAIL {label} timed out after {timeout} s\n')
                rc = 124
        return rc, log.read_text(errors='replace')[start:]

    def must(self, label, argv, cwd=None):
        rc, text = self.command(label, argv, cwd)
        if rc:
            raise RuntimeError(f'{label} exit {rc}\n' + '\n'.join(text.splitlines()[-40:]))

    def npm(self, web):
        self.must('npm ci', ['npm', 'ci', '--no-audit', '--no-fund'], web)
        self.must('browser', ['npx', 'playwright', 'install', 'chromium'], web)

    def webrun(self):
        """The Web checkout under test with its own build, and the core the browser runs talk to."""
        web, core = self.root/'webrun', self.root/'core'
        if 'webrun' not in self.ready:
            shutil.copytree(self.suite/'mARScom-web', web, symlinks=True)
            self.npm(web)
            self.must('web build', ['npm', 'run', 'build'], web)
            self.must('core configure', ['cmake', '-S', self.core/'src/appliance-core', '-B', core,
                                         '-DCMAKE_BUILD_TYPE=Release'])
            self.must('core build', ['cmake', '--build', core, '-j4', '--target', 'appliance-core'])
            self.ready.add('webrun')
        return web, core/'appliance-core'

    # --- harness targets ---------------------------------------------------------------------------------------

    def harness(self, tids):
        """One harness.py run. {target: (result, note, log text)}"""
        results = self.station/'local/test-results'
        for stale in ('harness/last.json', 'T0-only/last.json', 'T1/last.json'):
            (results/stale).unlink(missing_ok=True)
        label = 'harness-' + (tids[0] if len(tids) == 1 else tids[0].split(':')[0])
        _, text = self.command(label, [sys.executable, '-I', 'tools/harness.py', 'run', *tids, '--no-reuse', '--no-table'],
                               timeout=6000)
        try:
            rows = {r['target']: r for r in json.loads((results/'harness/last.json').read_text())['targets']}
        except (OSError, ValueError, KeyError):
            rows = {}
        out = {}
        for tid in tids:
            row = rows.get(tid)
            if not row:
                out[tid] = ('NOT RUN', 'harness.py gave no result', text)
                continue
            log = str(row.get('note') or '')
            if row['result'] != PASS:
                if tid.startswith('unit:'):
                    log += ''.join('\n' + p.read_text(errors='replace') for p in sorted(self.units.glob(tid + '-*')))
                else:
                    log += self.walk_logs(results/('T0-only' if tid.startswith('t0:') else 'T1')/'last.json', tid) or '\n' + text
            out[tid] = (row['result'], str(row.get('note') or ''), log)
        return out

    def walk_logs(self, summary, tid):
        try:
            phases = json.loads(summary.read_text())['phases']
        except (OSError, ValueError, KeyError):
            return ''
        want = tid.split(':', 1)[1]
        out = []
        for step in (s for p in phases for s in p['steps']):
            label = step['label'] if step['label'].startswith('ui audit:') else step['label'].split(':')[0]
            stem = 'stub-e2e' if step['label'].startswith('stub e2e') else re.sub(r'[^a-z0-9]+', '-', label.lower()).strip('-')
            if step['result'] == 'pass' or (tid.startswith('t0:') and stem != want):
                continue
            for line in step.get('evidence') or []:
                if line.startswith('log: '):
                    log = Path(line[5:])
                    out.append(log.read_text(errors='replace') if log.is_file() else '')
                else:
                    out.append(line)
        return '\n' + '\n'.join(out) if out else ''

    # --- other cases -------------------------------------------------------------------------------------------

    def case(self, name):
        """(result, note, log text) for one case that is not a harness target."""
        try:
            steps = self.steps(name)
        except RuntimeError as exc:
            return FAIL, str(exc).splitlines()[0], str(exc)
        bad, text = [], ''
        for label, argv, cwd, env in steps:
            rc, out = self.command(f'{name} {label}', argv, cwd, env)
            text += f'\n{out}'
            if rc:
                bad.append(f'{label} exit {rc}')
                text += f'\nFAIL step {label}\n'
        return (FAIL if bad else PASS), ', '.join(bad), text

    def steps(self, name):
        py, s, station = sys.executable, self.suite, self.station
        tmp = dict(self.env, TMPDIR=str(station/'.t/tmp'))
        if name == 'contracts-gate':
            return [('contracts check', [py, '-B', 'mARScom-contracts/check.py', 'station', 'station-core/P'], s, None),
                    ('shared storage source', ['cmp', 'mARScom-apps/appliance/src/store.cpp', 'mARScom-network/src/store.cpp'], s, None),
                    ('contracts unit tests', [py, '-B', '-m', 'unittest', '-v', 'test_contracts', 'test_phase2'],
                     s/'mARScom-contracts', None)]
        if name == 'core-guide':
            web = station/'apps/gale-web'
            return [('guide copy against the core', ['node', 'scripts/core-guide.mjs', 'check', self.core], web, None),
                    ('API copy against the core', ['node', 'scripts/core-api.mjs', 'check', self.core], web, None)]
        if name in ('ctest-station', 'ctest-core'):
            src = station if name == 'ctest-station' else self.core/'src/appliance-core'
            build = self.root/name
            self.must(f'{name} configure', ['cmake', '-S', src, '-B', build, '-DBUILD_TESTING=ON', '-DCMAKE_BUILD_TYPE=Release'])
            self.must(f'{name} build', ['cmake', '--build', build, '-j4'])
            return [('ctest', ['ctest', '--test-dir', build, '-j2', '--output-on-failure', '--timeout', '600'], None, None)]
        if name == 'spec-check':
            web, _ = self.webrun()
            return [('typecheck', ['npm', 'run', 'typecheck'], web, None),
                    ('sheet names the specs use', [py, '-IB', HERE/'tags.py', web], web, None)]
        if name in ('pair', 'fresh', 'roundtrip-all'):
            web, core = self.webrun()
            shutil.rmtree(web/'test-results', ignore_errors=True)
            return [('browser', [py, '-B', 'verification/browser.py', core, self.core/'src/appliance-core/tests/fixtures/services',
                                 'roundtrip' if name == 'roundtrip-all' else name], web, None)]
        if name == 'real-decoders':
            bins = self.root/'q/bin'
            env = dict(tmp, BIGBRAIN_BIN=str(bins), M110D_BIN=str(bins), APPC_BIN=str(bins))
            shutil.rmtree(self.root/'q', ignore_errors=True)
            return [('qualify_bigbrain', [py, '-IB', 'verification/qualify_bigbrain.py', '--modem', s/'mARScom-modem',
                                          '--link', s/'mARScom-link', '--work', self.root/'q',
                                          '--report', self.logs/'qualify-report.json'], station, None),
                    *[(t, [py, '-I', f'tests/{t}.py', '-v'], station, env)
                      for t in ('test_bigbrain', 'test_content_serial', 'test_m110d_stream')]]
        if name == 'summary-page-without-cluster':
            env = {k: v for k, v in tmp.items() if k != 'GREYBEARD_PI_CLUSTER'}
            return [('summary page', [py, '-IB', 'conformance/test_summary_page.py'], station, env)]
        raise RuntimeError(f'FAIL no case named {name}')

    def run(self, cases):
        """{case: (result, note, log text)}. T0 targets share one harness run, units another."""
        out = {}
        for prefix in ('t0:', 'unit:'):
            batch = [c for c in cases if c.startswith(prefix)]
            if batch:
                out.update(self.harness(batch))
        for case in cases:
            if case in out:
                continue
            print(f'[{self.name}] {case}', flush=True)
            start = time.monotonic()
            out[case] = self.harness([case]) [case] if case.startswith('t1:') else self.case(case)
            print(f'[{self.name}] {case}: {out[case][0]} in {time.monotonic() - start:.0f} s', flush=True)
        return out


# Lines that say why, wherever they are in a log. They are also listed first.
CAUSE = re.compile(r'contract break|differs from|API drift|\bstale\b|\bmissing ste/|\bno (text|key|screen key) |error TS\d+')


def names(text, roots=()):
    """The names of what failed in a log, stable between two trees: test titles with their messages, and for
    logs without test titles the lines that state a cause."""
    text = ANSI.sub('', text)
    for root in roots:
        text = text.replace(str(root), 'TREE')

    def norm(line):
        line = re.sub(r'/proc/\d+/fd/\d+|TREE/s/station/\.t/tmp/\S+', 'TMP', line.strip())
        line = re.sub(r'0x[0-9a-fA-F]+|\b[0-9a-f]{12,64}\b', 'H', line)
        return re.sub(r'\d+', 'N', line)[:300]

    tests, ctests, crosses = set(), set(), set()
    # A passing test's title may say "failed", and a runner's totals name nothing.
    lines = [x for x in text.splitlines()
             if not re.match(r'\s*(✓|↓|⎯|Test Files |Tests |\d+% tests passed|The following tests FAILED|'
                             r'\d+/\d+ Test +#|require\(|\d+\|)', x)]
    title, frame = None, False
    for line in lines:
        head = re.match(r'(?:FAIL|ERROR): (\S.*\))\s*$', line)
        if head:
            title, frame = head.group(1), False
            tests.add(title)
        elif title and re.match(r'={20,}|Ran \d+ test', line):
            title = None
        elif title:
            if line.startswith('  File "'):
                frame = True
            elif frame:
                frame = False
            elif line.strip() and not re.match(r'-{20,}|Traceback|\s*[\^~]+\s*$', line):
                tests.add(f'{title} | {norm(line)}')
        playwright = re.match(r'\s+\d+\) (?:\[[^\]]*\] › )?(\S+\.spec\.ts)(?::\d+:\d+)? › (.+?)[ ─]*$', line)
        vitest = re.match(r'\s*FAIL\s+(\S+\.(?:test|spec)\.\w+(?: > .*)?)$', line)
        cross = re.match(r'\s+×\s+(.+?)(?: +\d+ ?ms)?$', line)
        ctest = re.match(r'\s*\d+ - (\S+) \((?!Disabled)[A-Za-z_ ]+\)', line)
        if playwright:
            tests.add(f'{playwright.group(1)} › {playwright.group(2)}')
        elif vitest:
            tests.add(vitest.group(1).strip())
        elif cross:
            crosses.add(cross.group(1).strip())
        elif ctest:
            ctests.add('ctest ' + ctest.group(1))
    found = (tests or crosses) | ctests
    found |= {norm(line) for line in lines if CAUSE.search(line)}
    # A step or a unit file that fails is named even when other failures in the same case have test names.
    found |= {norm(line) for line in lines if line.startswith('FAIL step ')}
    found |= {f'{name} failed' for name in re.findall(r'\b(tests/\S+\.py) (?:exit -?\d+|timed out)', text)}
    if not tests and not crosses:
        cause = re.compile(r'(?i)\bFAIL(ED)?\b|error:|mismatch|difference|AssertionError|core-api\.json')
        found |= {norm(line) for line in lines if cause.search(line)}
    return found


def ordered(found):
    return sorted(found, key=lambda n: (not CAUSE.search(n), n))


def report(line):
    print(line, flush=True)
    with open(os.environ['SUMMARY'], 'a') as f:
        f.write(line + '\n\n')


def annotate(title, found):
    """One annotation per case: GitHub keeps only ten of a step's."""
    body = '%0A'.join(n.replace('%', '%25') for n in found[:30])
    print(f'::error title={title.replace(":", "%3A")}::{body}', flush=True)


def main():
    kind, cases = sys.argv[1], sys.argv[2:]
    work = Path.cwd()
    words = lambda key: dict(w.split('=', 1) for w in os.environ[key].split())
    if 'unit:modem' in cases:
        subprocess.run(['git', 'clone', '-q', 'https://github.com/Alex-Pennington/greybeard-pi-cluster', str(work/'cluster')])
        if (work/'cluster/.git').is_dir():
            os.environ['GREYBEARD_PI_CLUSTER'] = str(work/'cluster')
    head = Side(work, 'head', words('HEADS'), kind == 'web')
    link = Path.home()/'phoenix_nest_mars'
    link.unlink(missing_ok=True)
    link.symlink_to(head.root/'mars')
    results = head.run(cases)
    failed = [c for c in cases if results[c][0] != PASS]
    base_results, base = {}, None
    if failed:
        print(f'::group::the failed cases again on the base: {" ".join(failed)}', flush=True)
        base = Side(work, 'base', words('BASE'), kind == 'web')
        base_results = base.run(failed)
        print('::endgroup::', flush=True)
    red, verdicts = False, {}
    for case in cases:
        result, note, text = results[case]
        if result == PASS:
            report(f'PASS {case}')
            continue
        print(f'::group::log of {case} on the head', flush=True)
        print('\n'.join(text.splitlines()[-250:]))
        print('::endgroup::', flush=True)
        if result != FAIL:
            red = True
            why = note.splitlines()[-1] if note else ''
            report(f'CANNOT RUN {case}: {result} {why}')
            annotate(f'CANNOT RUN {case}', [f'{result} {why}'])
            continue
        mine = names(text, [head.root])
        was, _, base_text = base_results[case]
        theirs = names(base_text, [base.root]) if was == FAIL else set()
        new = mine - theirs
        if was == FAIL and not mine and not theirs:
            tail = lambda t, r: [re.sub(r'\d+', 'N', x.replace(str(r), 'TREE')) for x in t.strip().splitlines()[-3:]]
            new = set() if tail(text, head.root) == tail(base_text, base.root) else {'an unnamed failure, see the log'}
        elif was != FAIL and not mine:
            new = {note.splitlines()[-1] if note else 'failed without a named test, see the log'}
        verdicts[case] = (mine, new)

    # Some tests fail now and then on their own. A new failure counts when it happens again on the head.
    suspects = [c for c, (_, new) in verdicts.items() if new]
    if suspects:
        print(f'::group::new failures again on the head: {" ".join(suspects)}', flush=True)
        again = head.run(suspects)
        print('::endgroup::', flush=True)
    for case, (mine, new) in verdicts.items():
        flaky = set()
        if new:
            result, _, text = again[case]
            if result == PASS:
                flaky = new
            elif result == FAIL:
                repeated = names(text, [head.root])
                if repeated:  # a failure without a name repeats when the case fails again
                    flaky = {n for n in new if n not in repeated and n in mine}
        for name in ordered(mine - new)[:60]:
            report(f'KNOWN (fails on the base too) {case}: {name}')
        for name in ordered(flaky)[:60]:
            report(f'FLAKY (failed once, not on the rerun) {case}: {name}')
        if flaky:
            print(f'::warning title=FLAKY {case.replace(":", "%3A")}::{"%0A".join(n.replace("%", "%25") for n in ordered(flaky)[:30])}')
        new -= flaky
        for name in ordered(new)[:60]:
            report(f'NEW FAILURE {case}: {name}')
        if new:
            red = True
            annotate(f'NEW FAILURE {case}', ordered(new))
        else:
            report(f'{case}: no new failure')
    # The guide coverage check only reports a stale or missing STE copy; show its lines whatever its result.
    for log in head.station.glob('local/test-results/T0*/runs/*/guide-coverage.log'):
        for line in log.read_text(errors='replace').splitlines():
            gap = re.match(r'Report only: ((?:stale|missing) ste/\S+)', line)
            if gap:
                report(f'guide-coverage reports {gap.group(1)}')
                print(f'::warning title=guide-coverage::{gap.group(1)}: its English page changed without it', flush=True)
    return int(red)


if __name__ == '__main__':
    sys.exit(main())
