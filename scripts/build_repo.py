#!/usr/bin/env python3
"""Generate a simple unsigned Cydia/APT repository from built .deb files."""
from pathlib import Path
import argparse, gzip, hashlib, shutil, subprocess, sys

FIELDS = ['Package','Name','Version','Architecture','Description','Maintainer','Author','Section','Depends']

def control_fields(deb):
    proc = subprocess.run(['dpkg-deb','-f',str(deb)], check=True, text=True, capture_output=True)
    data = {}
    for line in proc.stdout.splitlines():
        if not line or line[0].isspace():
            if data and line: data[list(data)[-1]] += '\n' + line
            continue
        if ': ' in line:
            k,v=line.split(': ',1); data[k]=v
    return data

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--debs-dir', required=True)
    ap.add_argument('--output-dir', required=True)
    ap.add_argument('--base-url', required=True)
    args=ap.parse_args()
    src=Path(args.debs_dir).resolve(); out=Path(args.output_dir).resolve()
    debs=sorted(src.glob('*.deb'))
    if not debs: raise SystemExit(f'No .deb files found in {src}')
    if out.exists(): shutil.rmtree(out)
    (out/'debs').mkdir(parents=True)
    index=[]
    package_links=[]
    for deb in debs:
        shutil.copy2(deb, out/'debs'/deb.name)
        metadata=control_fields(deb)
        for field in ('Package','Version','Architecture'):
            if field not in metadata: raise SystemExit(f'{deb.name} has no {field} field')
        lines=[]
        for f in FIELDS:
            if f in metadata: lines.append(f+': '+metadata[f])
        label = metadata.get('Name', metadata['Package']) + ' ' + metadata['Version']
        package_links.append(f'<li><a href="debs/{deb.name}">{label}</a> <span class="small">({metadata["Architecture"]})</span></li>')
        content=(out/'debs'/deb.name).read_bytes()
        lines += [f'Filename: debs/{deb.name}', f'Size: {len(content)}', f'MD5sum: {hashlib.md5(content).hexdigest()}', f'SHA256: {hashlib.sha256(content).hexdigest()}']
        index.append('\n'.join(lines))
    packages='\n\n'.join(index)+'\n'
    (out/'Packages').write_text(packages,encoding='utf-8')
    with (out/'Packages.gz').open('wb') as raw:
        with gzip.GzipFile(fileobj=raw,mode='wb',filename='',mtime=0) as gz: gz.write(packages.encode())
    (out/'Release').write_text('\n'.join([
        'Origin: Sai_2016DEVIL', 'Label: BBC News Fix', 'Suite: stable', 'Codename: stable',
        'Architectures: iphoneos-arm', 'Description: Unofficial legacy iOS packages', ''
    ]),encoding='utf-8')
    html=(Path(__file__).resolve().parents[1]/'repo'/'index.html').read_text(encoding='utf-8')
    html=html.replace('{{REPOSITORY_URL}}',args.base_url)
    html=html.replace('{{PACKAGE_COUNT}}',str(len(debs)))
    html=html.replace('{{PACKAGE_LINKS}}','\n'.join(package_links))
    (out/'index.html').write_text(html,encoding='utf-8')
    (out/'CNAME.example').write_text('Replace this file with your own domain if you configure a custom GitHub Pages domain.\n')
    print(f'Built repository site with {len(debs)} package(s): {out}')

if __name__ == '__main__': main()
