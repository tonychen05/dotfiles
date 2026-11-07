"""Integration check: python3 zsh/tests/node-tools.py (requires installed CLI tools)."""

import json
import os
from pathlib import Path
import subprocess

# Match a fresh terminal, without inherited NVM variables or Node paths.
env = {key: os.environ[key] for key in (
    'HOME', 'USER', 'LOGNAME', 'LANG', 'TERM', 'XDG_RUNTIME_DIR',
    'DBUS_SESSION_BUS_ADDRESS', 'SSH_AUTH_SOCK'
) if key in os.environ}
env.update(PATH='/usr/local/bin:/usr/bin:/bin', SHELL='/usr/bin/zsh')
home = Path.home()

check = '''
(( ! $+functions[nvm] && ! $+functions[nvm_find_nvmrc] )) || exit 1
[[ ":$PATH:" != *"/nvm/versions/node/"* ]] || exit 1
for name in node npm npx node-gyp nopt semver; do
  [[ "$commands[$name]" == "/usr/bin/$name" ]] || exit 1
done
for name in codex gemini bw defuddle corepack; do
  [[ "$commands[$name]" == "$HOME/.local/bin/$name" ]] || exit 1
done
node -p 'process.execPath'
npm config get prefix
'''
result = subprocess.run(['/usr/bin/zsh', '-i', '-c', check], env=env,
                        capture_output=True, text=True, timeout=15)
assert result.returncode == 0, f'Clean-terminal path check failed (exit {result.returncode})'
assert result.stdout.strip().splitlines() == ['/usr/bin/node', str(home / '.local')]
assert not result.stderr.strip(), 'Unexpected shell startup warnings'
print('PASS: clean terminal uses system Node/npm and user-global tools without NVM')

for command in ['codex', 'gemini', 'bw', 'defuddle', 'corepack', 'try']:
    result = subprocess.run(['/usr/bin/zsh', '-i', '-c', f'{command} --version'],
                            env=env, capture_output=True, text=True, timeout=30)
    assert result.returncode == 0, f'{command} --version failed (exit {result.returncode})'
    assert (result.stdout + result.stderr).strip(), f'{command} returned no version'
    print(f'PASS: {command} --version')

# Native dependencies must load under the selected system Node ABI.
script = '''
const {createRequire} = require('node:module');
const requireGemini = createRequire(process.argv[1]);
for (const name of ['keytar', 'node-pty', 'tree-sitter-bash', 'protobufjs']) {
  requireGemini(name);
}
'''
result = subprocess.run(['/usr/bin/node', '-e', script,
                         str(home / '.local/lib/node_modules/@google/gemini-cli/package.json')],
                        env=env, capture_output=True, text=True, timeout=15)
assert result.returncode == 0, 'Gemini native dependencies failed to load'
print('PASS: Gemini native dependencies load under system Node')

paragraph = ('This is a local migration check for the article extraction command. '
             'It verifies that real HTML can be processed without accessing the network. ')
html = ('<html><head><title>Migration smoke check</title></head><body><article>'
        + ''.join(f'<p>{paragraph}</p>' for _ in range(8))
        + '</article></body></html>')
result = subprocess.run([str(home / '.local/bin/defuddle'), 'parse', '--json'],
                        input=html, env={**env, 'PATH': str(home / '.local/bin') + ':' + env['PATH']},
                        capture_output=True, text=True, timeout=15, check=True)
article = json.loads(result.stdout)
assert article['title'] == 'Migration smoke check'
assert paragraph.strip() in article['content']
print('PASS: Defuddle parses local HTML with the migrated installation')
