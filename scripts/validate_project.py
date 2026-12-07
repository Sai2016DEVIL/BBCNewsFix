#!/usr/bin/env python3
"""Static sanity checks for the BBC News Fix source tree."""
from pathlib import Path
import plistlib
import sys

ROOT = Path(__file__).resolve().parents[1]
required = [
    'Makefile', 'README.md', 'CHANGELOG.md', 'LICENSE',
    'packages/bbc-news-legacy/Makefile',
    'packages/bbc-news-legacy/control',
    'packages/bbc-news-legacy/Info.plist',
    'packages/bbc-news-legacy/main.m',
    'packages/bbc-news-legacy/AppDelegate.m',
    'packages/bbc-news-legacy/NewsViewController.m',
    'packages/bbc-news-legacy/ArticleViewController.m',
    'packages/bbc-news-legacy/FeedParser.m',
    'packages/bbc-news-legacy/Resources/Icon.png',
    'packages/bbc-news-legacy/Resources/Icon@2x.png',
    'packages/bbc-news-legacy/Resources/BBCNewsWordmark.png',
    'packages/bbc-news-legacy/Resources/BBCNewsWordmark@2x.png',
    'branding/BBC-News-2022-Reconstruction.svg',
    'docs/ORIGINAL_APP_API.md',
    'packages/bbc-news-legacy/Resources/Default@2x.png',
    'packages/bbc-news-diagnostic/Makefile',
    'packages/bbc-news-diagnostic/control',
    'packages/bbc-news-diagnostic/Tweak.xm',
    'packages/bbc-news-diagnostic/layout/Library/MobileSubstrate/DynamicLibraries/BBCNewsDiagnostic.plist',
    '.github/workflows/build.yml',
    'scripts/build_repo.py', 'scripts/test_repo_builder.py',
]
errors = []
for item in required:
    if not (ROOT / item).is_file():
        errors.append(f'Missing required file: {item}')

try:
    with (ROOT / 'packages/bbc-news-legacy/Info.plist').open('rb') as f:
        info = plistlib.load(f)
    if info.get('CFBundleIdentifier') != 'com.sai2016devil.bbcnewslegacy':
        errors.append('App bundle identifier does not match its Cydia package.')
    if info.get('MinimumOSVersion') != '6.0':
        errors.append('App minimum OS is not 6.0.')
    if 'Icon.png' not in info.get('CFBundleIconFiles', []):
        errors.append('App icon is not declared in Info.plist.')
except Exception as exc:
    errors.append(f'App Info.plist invalid: {exc}')

try:
    with (ROOT / 'packages/bbc-news-diagnostic/layout/Library/MobileSubstrate/DynamicLibraries/BBCNewsDiagnostic.plist').open('rb') as f:
        filt = plistlib.load(f)
    if filt.get('Filter', {}).get('Bundles') != ['uk.co.bbc.news']:
        errors.append('Diagnostic tweak is not restricted to uk.co.bbc.news.')
except Exception as exc:
    errors.append(f'Tweak filter plist invalid: {exc}')

for package in ('bbc-news-legacy', 'bbc-news-diagnostic'):
    control_path = ROOT / 'packages' / package / 'control'
    try:
        fields = {}
        for line in control_path.read_text(encoding='utf-8').splitlines():
            if ': ' in line:
                key, value = line.split(': ', 1)
                fields[key] = value
        for field in ('Package', 'Version', 'Architecture', 'Depends'):
            if field not in fields:
                errors.append(f'{package}: missing {field} field')
        if fields.get('Version') != '1.4.0':
            errors.append(f'{package}: expected version 1.4.0')
        if fields.get('Architecture') != 'iphoneos-arm':
            errors.append(f'{package}: expected iphoneos-arm architecture')
    except Exception as exc:
        errors.append(f'{package}: could not read control metadata: {exc}')

workflow = (ROOT / '.github/workflows/build.yml').read_text(encoding='utf-8')
for marker in ('macos-26', "xcode-version: '26.6'", 'iPhoneOS9.3.sdk', 'scripts/build_repo.py'):
    if marker not in workflow:
        errors.append(f'Build workflow is missing expected setting: {marker}')

if errors:
    print('\n'.join('ERROR: ' + error for error in errors))
    sys.exit(1)

print('Source validation passed: package metadata, app/tweak plists, icons and build workflow are consistent.')
