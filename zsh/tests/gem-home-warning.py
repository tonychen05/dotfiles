"""Run with: python3 zsh/tests/gem-home-warning.py"""

import os
from pathlib import Path
import subprocess
import tempfile

config = (Path(__file__).resolve().parents[1] / '.zshrc').read_text()
start = config.index('  if [[ -o interactive')
end = config.index('\n  fi', start) + len('\n  fi')
check = config[start:end]

with tempfile.TemporaryDirectory(prefix='gem-warning-test-') as directory:
    root = Path(directory)
    home = root / 'home with spaces'
    system_gems = root / 'system-gems'
    system_gems.mkdir()
    (system_gems / '3.5.0').mkdir()
    check = check.replace('/usr/lib/ruby/gems', str(system_gems))

    def verify(label, gem_home, warning=False, interactive=True):
        env = {**os.environ, 'HOME': str(home), 'GEM_HOME': str(gem_home),
               'PATH': '/nonexistent'}
        command = ['/usr/bin/zsh', '-f']
        if interactive:
            command.append('-i')
        # A nonmatching conditional is not a shell startup failure.
        result = subprocess.run(command + ['-c', check + '\ntrue'], env=env,
                                capture_output=True, text=True, check=True)
        assert not result.stdout, (label, 'unexpected stdout')
        if warning:
            assert 'gem env user_gemhome' in result.stderr, (label, result.stderr)
            assert 'GEM_HOME' in result.stderr, (label, result.stderr)
        else:
            assert not result.stderr, (label, result.stderr)
        print('PASS:', label)

    pinned = home / '.local/share/gem/ruby/3.4.0'
    verify('warn after system Ruby changes to 3.5', pinned, warning=True)
    verify('stay quiet in noninteractive shells', pinned, interactive=False)
    verify('respect unrelated custom GEM_HOME', home / 'custom-gems')
    verify('updated pin matches system Ruby', home / '.local/share/gem/ruby/3.5.0')
    (system_gems / '3.4.0').mkdir()
    verify('current Ruby version stays quiet', pinned)
    (system_gems / '3.4.0').rmdir()
    (system_gems / '3.5.0').rmdir()
    system_gems.rmdir()
    verify('skip unsupported system directory layout', pinned)
