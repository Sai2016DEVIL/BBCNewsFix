#!/usr/bin/env python3
"""Integration test for the flat Cydia/APT index generator. Requires dpkg-deb."""
from pathlib import Path
import gzip, shutil, subprocess, tempfile
import sys

ROOT = Path(__file__).resolve().parents[1]
BUILDER = ROOT / 'scripts' / 'build_repo.py'

def make_deb(base, folder, package, name, section):
    package_root = base / folder
    (package_root / 'DEBIAN').mkdir(parents=True)
    control = f"""Package: {package}
Name: {name}
Version: 1.0.0
Architecture: iphoneos-arm
Description: Test package for repository index
Maintainer: Test Maintainer
Author: Test Author
Section: {section}
Depends: firmware (>= 6.0)
"""
    (package_root / 'DEBIAN' / 'control').write_text(control)
    (package_root / 'payload.txt').write_text('test payload')
    deb = base / f'{folder}.deb'
    subprocess.run(['dpkg-deb', '--build', str(package_root), str(deb)], check=True, stdout=subprocess.DEVNULL)
    return deb

def main():
    with tempfile.TemporaryDirectory(prefix='bbc-repo-test-') as tmp:
        tmp = Path(tmp)
        debs = tmp / 'debs'; debs.mkdir()
        legacy_deb = make_deb(tmp, 'legacy', 'com.sai2016devil.bbcnewslegacy', 'BBC News Legacy', 'Applications')
        diagnostic_deb = make_deb(tmp, 'diagnostic', 'com.sai2016devil.bbcnewsdiagnostic', 'BBC News Diagnostic', 'Tweaks')
        shutil.move(str(legacy_deb), str(debs / 'legacy.deb'))
        shutil.move(str(diagnostic_deb), str(debs / 'diagnostic.deb'))
        output = tmp / 'site'
        subprocess.run([sys.executable, str(BUILDER), '--debs-dir', str(debs), '--output-dir', str(output), '--base-url', 'https://example.github.io/BBC-News-Fix/'], check=True)
        text = (output / 'Packages').read_text()
        with gzip.open(output / 'Packages.gz', 'rt') as compressed:
            assert compressed.read() == text
        assert text.count('Package: ') == 2
        assert 'Filename: debs/diagnostic.deb' in text
        assert 'Filename: debs/legacy.deb' in text
        page = (output / 'index.html').read_text()
        assert 'BBC News Legacy 1.0.0' in page
        assert 'BBC News Diagnostic 1.0.0' in page
        assert 'https://example.github.io/BBC-News-Fix/' in page
        for file in ('Packages', 'Packages.gz', 'Release', 'index.html'):
            assert (output / file).is_file()
    print('Repository builder integration test passed.')

if __name__ == '__main__':
    main()
