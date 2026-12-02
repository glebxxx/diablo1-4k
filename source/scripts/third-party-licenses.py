#!/usr/bin/env python3
"""Collect the license texts of the libraries linked into the app into one file for the disk image.
Usage: third-party-licenses.py <build dir> <devilutionx dir> <output file>
Run it after scripts/build.sh: the library sources it reads are the ones CMake downloaded into <build dir>/_deps."""
import pathlib, re, sys

deps = pathlib.Path(sys.argv[1]) / '_deps'
dvx = pathlib.Path(sys.argv[2])
out = pathlib.Path(sys.argv[3])
LIC = re.compile(r'^(LICEN[CS]E|COPYING|COPYRIGHT|NOTICE|THIRDPARTY)([._-].*)?$', re.I)
SKIP = re.compile(r'(^|/)(tests?|visualtest|docs?|examples?|bench\w*|fuzz\w*)(/|$)', re.I)
parts, summary = [], []

def add(title, text):
    parts.append('=' * 78 + '\n' + title + '\n' + '=' * 78 + '\n\n' + text.strip() + '\n\n')

def header_comment(path, prefix_re):
    lines = path.read_text(encoding='utf-8', errors='replace').splitlines()
    block = []
    for line in lines:
        if prefix_re.match(line) or (block and not line.strip()):
            block.append(line)
        elif block:
            break
    return '\n'.join(block)

for d in sorted(p for p in deps.glob('*-src') if p.is_dir()):
    name = d.name[:-4]
    if name in ('googletest', 'benchmark'):
        continue
    found = []
    for f in sorted(d.rglob('*')):
        rel = f.relative_to(d).as_posix()
        if f.is_file() and len(f.relative_to(d).parts) <= 2 and LIC.match(f.name) and not SKIP.search(rel):
            found.append(f)
    hidapi = d / 'src' / 'hidapi' / 'LICENSE-bsd.txt'
    if hidapi.is_file():
        found.append(hidapi)
    if not found:
        luah = next(iter(sorted(d.rglob('lua.h'))), None)
        if luah:
            text = luah.read_text(encoding='utf-8', errors='replace')
            m = re.search(r'/\*{10,}.*?Copyright \(C\).*?\*{10,}/', text, re.S)
            if m:
                add(f'{name}: notice from {luah.relative_to(d).as_posix()}', m.group(0))
                summary.append((name, [luah.relative_to(d).as_posix() + ' (notice)']))
                continue
    for f in found:
        add(f'{name}: {f.relative_to(d).as_posix()}', f.read_text(encoding='utf-8', errors='replace'))
    summary.append((name, [f.relative_to(d).as_posix() for f in found]))

# Bundled in devilutionx/ (from upstream) and added by this fork: notices kept in the source files.
inline = [
    ('PicoSHA2', dvx / '3rdParty/PicoSHA2/picosha2.h', re.compile(r'^\s*(/\*|\*|\*/|//)')),
    ('tl::function_ref', dvx / '3rdParty/tl/function_ref.hpp', re.compile(r'^\s*(/\*|\*|\*/|//)')),
    ('inspect.lua', dvx / 'assets/lua/inspect.lua', re.compile(r'^\s*--')),
    ('MMPX (this fork)', dvx / 'Source/utils/upscalers/mmpx.cpp', re.compile(r'^\s*(/\*|\*|\*/|//)')),
]
for title, path, rx in inline:
    text = header_comment(path, rx) if path.is_file() else ''
    if 'license' not in text.lower() and 'licence' not in text.lower() and 'permission' not in text.lower() and 'cc0' not in text.lower():
        text = path.read_text(encoding='utf-8', errors='replace')
        m = re.search(r'(?is)(MIT License|Permission is hereby granted|CC0|Creative Commons).{0,2500}', text)
        text = m.group(0) if m else ''
    add(f'{title}: notice from {path.relative_to(dvx).as_posix()}', text or '(no notice found)')
    summary.append((title, ['ok' if text else 'MISSING']))
for name in ('LICENSE.OFL.txt', 'LICENSE.CC-BY.txt'):
    p = dvx / 'Packaging/resources' / name
    add(f'DevilutionX assets (fonts and art shipped inside the app): {name}', p.read_text(encoding='utf-8', errors='replace'))
    summary.append(('Packaging/resources', [name]))

head = ('THIRD-PARTY LICENSES - Diablo 4K for macOS\n'
        '==========================================\n\n'
        'Diablo 4K is a modified build of DevilutionX (Sustainable Use License, see LICENSE.md).\n'
        'The app links the libraries below statically; NOTICE.md lists their versions and sources.\n'
        'This file collects their license texts as shipped with those sources.\n\n'
        'SDL_audiolib (LGPL-3.0-or-later) and libsmackerdec (LGPL-2.1-or-later) are linked statically.\n'
        'Their complete source is available at the URLs in NOTICE.md, and the app can be rebuilt against\n'
        'a modified copy of either library from https://github.com/glebxxx/diablo1-4k (see NOTICE.md).\n\n')
out.write_text(head + ''.join(parts), encoding='utf-8')
for name, files in summary:
    print(f'{name:22} {", ".join(files)}')
print(f'-> {out} ({out.stat().st_size} bytes)')
