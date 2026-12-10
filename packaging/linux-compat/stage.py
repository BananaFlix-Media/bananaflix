#!/usr/bin/env python3
"""Stage only our private runtime; use Focal packages for system libraries."""
from pathlib import Path
import re
import shutil
import subprocess
from elf import has_dynamic_segment, relocate_private_libraries

ROOT = Path('/compat-root')
LIB = ROOT / 'usr/lib/bananaflix'
LIB.mkdir(parents=True)
for name in ['engines', 'web']:
    shutil.copytree(name, LIB / name, ignore=shutil.ignore_patterns('__pycache__', '*.pyc'))
(LIB / 'scripts').mkdir()
shutil.copy2('scripts/camoufox_bridge.py', LIB / 'scripts')
for name in ['plugins-manifest.json', 'manga-sources-sfw.json']:
    shutil.copy2(Path('data') / name, LIB / name)
shutil.copy2('assets/logo.svg', LIB / 'web/icon.svg')
for source, dest in [('zig-out/bin/bananaflix', 'bananaflix-bin'),
                     ('zig-out/bin/bananaflix-mcp', 'bananaflix-mcp'),
                     ('zig-out/bin/zig-bypassdpi', 'zig-bypassdpi'),
                     ('libtorrent_wrapper.so', 'libtorrent_wrapper.so'),
                     ('/opt/bananaflix-runtime/bin/ffmpeg', 'ffmpeg'),
                     ('/opt/bananaflix-runtime/bin/ffprobe', 'ffprobe')]:
    shutil.copy2(source, LIB / dest)
for source in Path('/opt/bananaflix-runtime/lib').glob('*.so*'):
    if source.is_file():
        shutil.copy2(source, LIB / source.name)
for binary in LIB.iterdir():
    if not binary.is_file() or binary.read_bytes()[:4] != b'\x7fELF':
        continue
    if has_dynamic_segment(binary):
        relocate_private_libraries(binary, LIB)
    versions = subprocess.check_output(['readelf', '--version-info', str(binary)], text=True)
    required = [tuple(map(int, x.split('.'))) for x in re.findall(r'\bGLIBC_(\d+\.\d+(?:\.\d+)?)', versions)]
    if any(version > (2, 31) for version in required):
        raise SystemExit(f'{binary}: requires glibc newer than 2.31')
# A relocatable launcher also works after user-local .deb extraction. RPATH
# handles private libraries without exporting them to curl/other subprocesses.
(LIB / 'bananaflix').write_text('''#!/bin/sh
BANANAFLIX_RUNTIME=$(CDPATH= cd "$(dirname "$0")" && pwd)
PATH="$BANANAFLIX_RUNTIME:$PATH"
export PATH
exec "$BANANAFLIX_RUNTIME/bananaflix-bin" "$@"
''')
(LIB / 'bananaflix').chmod(0o755)
(ROOT / 'usr/bin').mkdir(parents=True)
(ROOT / 'usr/bin/bananaflix').write_text('#!/bin/sh\nexec /usr/lib/bananaflix/bananaflix "$@"\n')
(ROOT / 'usr/bin/bananaflix').chmod(0o755)
# MCP bridge on PATH for agent configs; the app itself finds the real binary
# next to bananaflix-bin in /usr/lib/bananaflix.
(ROOT / 'usr/bin/bananaflix-mcp').write_text('#!/bin/sh\nexec /usr/lib/bananaflix/bananaflix-mcp "$@"\n')
(ROOT / 'usr/bin/bananaflix-mcp').chmod(0o755)
for source, dest in [('packaging/bananaflix.desktop', 'usr/share/applications/bananaflix.desktop'),
                     ('assets/logo.svg', 'usr/share/icons/hicolor/scalable/apps/bananaflix.svg'),
                     ('docs/licenses/libwebp.txt', 'usr/share/doc/bananaflix/libwebp.txt'),
                     ('LICENSE', 'usr/share/doc/bananaflix/LICENSE'),
                     ('NOTICE', 'usr/share/doc/bananaflix/NOTICE'),
                     ('THIRD_PARTY_NOTICES.md', 'usr/share/doc/bananaflix/THIRD_PARTY_NOTICES.md'),
                     ('packaging/linux-compat/README.md', 'usr/share/doc/bananaflix/COMPATIBILITY.md')]:
    path = ROOT / dest
    path.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(source, path)
