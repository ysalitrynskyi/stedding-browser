#!/usr/bin/env python3
"""Writes Stedding's update feeds: updates/appcast.xml for the Mac (ADR 0022) and
updates/appcast-windows.xml for Windows (ADR 0023, ADR 0026).

Sparkle reads the feed from the repository's main branch. tooling/publish-appcast
calls this with the release it adds; the newest item comes first and the older
ones follow, up to a few, so a Mac whose system the newest no longer supports
still finds the last one that runs there. The Windows feed has items for two
architectures (ADR 0041), each kept to the same few. The feed's own signature is
added afterwards by Sparkle's sign_update, over exactly the text written here.

Usage:
  appcast.py write --feed updates/appcast.xml --repo owner/name --version 0.2.0-beta.16 \
      --bundle-version 10020.16 --minimum-system 12.0 --length 185000000 \
      --signature <base64> --date "Fri, 16 Oct 2026 12:00:00 +0000"
      [--url http://127.0.0.1:8765/Stedding.dmg]   # the n-1 check's own server
  appcast.py write --platform windows --feed updates/appcast-windows.xml --repo owner/name \
      --version 0.2.0-beta.19 --bundle-version 156.2.0.19 --minimum-system 10.0 \
      --length 176000000 --signature <base64> --date "..."   # the Windows installer's item
      [--arch arm64]             # the ARM64 installer's item (ADR 0041): sparkle:os
                                # windows-arm64 instead of windows-x64. Each architecture
                                # has its own items; a rewrite keeps the other's
      [--important "<reason>"]   # an important update (updates Up23, ADR 0031): Sparkle's
                                # criticalUpdate and the reason, one line of plain text
      [--phased 3d]              # a phased rollout (ADR 0042): seven groups, one more every
                                # seventh of the time (Sparkle's phasedRolloutInterval)
  A beta version (0.7.8-beta.1) is written into the beta channel (ADR 0042), which only
  copies with "Get beta versions" on take.
  appcast.py pause --feed f --version 0.7.8 [--resume]
      # ADR 0042: the Windows items, of both architectures, are marked stedding:paused
      # (or no longer); a Mac item, which Sparkle cannot skip, moves to updates/paused/
      # and back
  appcast.py attach-signature --feed f --signature <base64>
      # appends the feed's own signature, over every byte written before it, as Sparkle's
      # sign_update does; the Windows browser checks it (updates Up15)
  appcast.py check --feed updates/appcast.xml   # parses it and lists the items
  appcast.py selftest
"""

import argparse
import re
import sys
import xml.etree.ElementTree as ET
from xml.sax.saxutils import escape, quoteattr

SPARKLE = 'http://www.andymatuschak.org/xml-namespaces/sparkle'
# Stedding's own elements beside Sparkle's (ADR 0031): Sparkle ignores them.
STEDDING = 'https://stedding.dev/xml/appcast'
# ADR 0041: a Windows item is for one architecture, and each build reads its own.
WINDOWS_ARCHES = ('x64', 'arm64')
WINDOWS_OSES = tuple('windows-' + arch for arch in WINDOWS_ARCHES)
SIGNATURE_MARK = '<!-- sparkle-signatures:'
KEEP = 5
VERSION_RE = re.compile(r'^\d+\.\d+\.\d+(-beta\.\d+)?$')


def _text(item, tag):
    node = item.find(tag)
    return node.text.strip() if node is not None and node.text else ''


def read_items(text):
    """The feed's items as dictionaries, newest first, as written."""
    root = ET.fromstring(text)
    channel = root.find('channel')
    items = []
    for item in channel.findall('item') if channel is not None else []:
        enclosure = item.find('enclosure')
        if enclosure is None:
            continue
        items.append({
            'title': _text(item, 'title'),
            'link': _text(item, 'link'),
            'date': _text(item, 'pubDate'),
            'version': _text(item, '{%s}shortVersionString' % SPARKLE),
            'bundle_version': _text(item, '{%s}version' % SPARKLE),
            'minimum_system': _text(item, '{%s}minimumSystemVersion' % SPARKLE),
            'os': enclosure.get('{%s}os' % SPARKLE, ''),
            'url': enclosure.get('url', ''),
            'length': enclosure.get('length', ''),
            'signature': enclosure.get('{%s}edSignature' % SPARKLE, ''),
            # updates Up23: kept when the feed is written again.
            'important': _text(item, '{%s}important' % STEDDING),
            # ADR 0042: the beta channel, a phased rollout's interval in seconds, a pause.
            'channel': _text(item, '{%s}channel' % SPARKLE),
            'phased': _text(item, '{%s}phasedRolloutInterval' % SPARKLE),
            'paused': '1' if item.find('{%s}paused' % STEDDING) is not None else '',
        })
    return items


def title_of(version):
    return 'Stedding ' + version.replace('-beta.', ' beta ')


def important_xml(item):
    """updates Up23: an important update, as Sparkle's critical one, with its reason."""
    if not item.get('important'):
        return []
    return [
        '      <sparkle:criticalUpdate></sparkle:criticalUpdate>',
        '      <stedding:important>%s</stedding:important>' % escape(item['important']),
    ]


def flexible_xml(item):
    """ADR 0042: the beta channel, a phased rollout and a pause, when the item has them."""
    lines = []
    if item.get('channel'):
        lines.append('      <sparkle:channel>%s</sparkle:channel>' % escape(item['channel']))
    if item.get('phased'):
        lines.append('      <sparkle:phasedRolloutInterval>%s</sparkle:phasedRolloutInterval>'
                     % escape(item['phased']))
    if item.get('paused'):
        lines.append('      <stedding:paused></stedding:paused>')
    return lines


def phased_seconds(text):
    """ADR 0042: a rollout's whole duration (90m, 36h, 3d) as Sparkle's interval: the
    seconds between one group's turn and the next, of seven."""
    match = re.match(r'^(\d+)([mhd])$', text or '')
    if not match:
        raise SystemExit('a phased rollout takes a duration such as 36h or 3d: %r' % text)
    seconds = int(match.group(1)) * {'m': 60, 'h': 3600, 'd': 86400}[match.group(2)]
    if seconds < 7 * 60:
        raise SystemExit('a phased rollout shorter than seven minutes is no rollout')
    return str(seconds // 7)


def item_xml(item):
    if item.get('os') in WINDOWS_OSES:
        return '\n'.join([
            '    <item>',
            '      <title>%s</title>' % escape(item['title']),
            '      <link>%s</link>' % escape(item['link']),
            '      <pubDate>%s</pubDate>' % escape(item['date']),
            '      <sparkle:version>%s</sparkle:version>'
            % escape(item['bundle_version']),
            '      <sparkle:shortVersionString>%s</sparkle:shortVersionString>'
            % escape(item['version']),
            '      <sparkle:minimumSystemVersion>%s</sparkle:minimumSystemVersion>'
            % escape(item['minimum_system']),
        ] + important_xml(item) + flexible_xml(item) + [
            '      <enclosure url=%s length=%s type="application/octet-stream" '
            'sparkle:os=%s sparkle:edSignature=%s/>' % (
                quoteattr(item['url']), quoteattr(item['length']),
                quoteattr(item['os']), quoteattr(item['signature'])),
            '    </item>',
        ])
    return '\n'.join([
        '    <item>',
        '      <title>%s</title>' % escape(item['title']),
        '      <link>%s</link>' % escape(item['link']),
        '      <pubDate>%s</pubDate>' % escape(item['date']),
        '      <sparkle:version>%s</sparkle:version>' % escape(item['bundle_version']),
        '      <sparkle:shortVersionString>%s</sparkle:shortVersionString>'
        % escape(item['version']),
        '      <sparkle:minimumSystemVersion>%s</sparkle:minimumSystemVersion>'
        % escape(item['minimum_system']),
        '      <sparkle:hardwareRequirements>arm64</sparkle:hardwareRequirements>',
    ] + important_xml(item) + flexible_xml(item) + [
        '      <enclosure url=%s length=%s type="application/octet-stream" '
        'sparkle:edSignature=%s/>' % (quoteattr(item['url']),
                                      quoteattr(item['length']),
                                      quoteattr(item['signature'])),
        '    </item>',
    ])


def feed_xml(repo, items, platform='mac'):
    releases = 'https://github.com/%s/releases' % repo
    where = 'Windows' if platform == 'windows' else 'the Mac'
    head = [
        '<?xml version="1.0" encoding="utf-8"?>',
        '<rss version="2.0" xmlns:sparkle="%s" xmlns:stedding="%s">' % (SPARKLE,
                                                                        STEDDING),
        '  <channel>',
        '    <title>Stedding</title>',
        '    <link>%s</link>' % escape(releases),
        '    <description>New versions of Stedding for %s, from the '
        'project’s GitHub releases.</description>' % where,
        '    <language>en</language>',
    ]
    body = [item_xml(item) for item in items]
    return '\n'.join(head + body + ['  </channel>', '</rss>']) + '\n'


def new_item(args):
    windows = getattr(args, 'platform', 'mac') == 'windows'
    if not VERSION_RE.match(args.version):
        raise SystemExit('not a Stedding version: %s' % args.version)
    # ADR 0041: the Windows installer for x64 or for ARM64; the Mac's image is arm64 alone.
    arch = getattr(args, 'arch', None)
    if arch and not windows:
        raise SystemExit('--arch is for the Windows feed (--platform windows)')
    arch = arch or 'x64'
    if arch not in WINDOWS_ARCHES:
        raise SystemExit('not a Windows architecture: %s' % arch)
    # The Mac's CFBundleVersion (updates Up11) or the Windows installer's four-part version
    # (updates Up14).
    shape = r'^\d+\.\d+\.\d+\.\d+$' if windows else r'^\d+\.\d+$'
    if not re.match(shape, args.bundle_version):
        raise SystemExit('not a bundle version: %s' % args.bundle_version)
    if not re.match(r'^\d+$', args.length):
        raise SystemExit('not a length: %s' % args.length)
    if not re.match(r'^[A-Za-z0-9+/]+={0,2}$', args.signature):
        raise SystemExit('not an EdDSA signature: %s' % args.signature)
    tag = 'v' + args.version
    # ADR 0042: a beta is in the beta channel; a phased rollout is chosen per release.
    channel = 'beta' if '-beta.' in args.version else ''
    phased = phased_seconds(args.phased) if getattr(args, 'phased', None) else ''
    important = (getattr(args, 'important', None) or '').strip()
    if important and (len(important) > 200 or '\n' in important or '<' in important):
        raise SystemExit('an important update\'s reason is one line of plain text, '
                         'at most 200 characters')
    if windows:
        return {
            'title': title_of(args.version),
            'link': 'https://github.com/%s/releases/tag/%s' % (args.repo, tag),
            'date': args.date,
            'version': args.version,
            'bundle_version': args.bundle_version,
            'minimum_system': getattr(args, 'minimum_system', None) or '10.0',
            'os': 'windows-' + arch,
            'url': getattr(args, 'url', None) or
            'https://github.com/%s/releases/download/%s/Stedding-%s-win-%s.exe'
            % (args.repo, tag, args.version, arch),
            'length': args.length,
            'signature': args.signature,
            'important': important,
            'channel': channel,
            'phased': phased,
            'paused': '',
        }
    return {
        'title': title_of(args.version),
        'link': 'https://github.com/%s/releases/tag/%s' % (args.repo, tag),
        'date': args.date,
        'version': args.version,
        'bundle_version': args.bundle_version,
        'minimum_system': args.minimum_system,
        'url': getattr(args, 'url', None) or
        'https://github.com/%s/releases/download/%s/Stedding-%s-arm64.dmg'
        % (args.repo, tag, args.version),
        'length': args.length,
        'signature': args.signature,
        'os': '',
        'important': important,
        'channel': channel,
        'phased': phased,
        'paused': '',
    }


def unsigned(text):
    """The feed as written, without a signature comment a signing appended."""
    at = text.find(SIGNATURE_MARK)
    return text if at < 0 else text[:at]


def newest_of_each(items):
    """The items newest first, and the newest KEEP of each architecture (ADR 0041) and
    channel (ADR 0042): the Windows feed keeps five releases for x64 and five for ARM64,
    the Mac's feed five, and as many betas beside them. Counted together, five betas
    after a stable release pushed every stable item out, and a copy with betas off
    below the latest stable was offered nothing. Items of one version keep the order
    given."""
    items = sorted(items, key=lambda i: _version_key(i['version']), reverse=True)
    count = {}
    kept = []
    for item in items:
        key = (item['os'], item.get('channel') or '')
        count[key] = count.get(key, 0) + 1
        if count[key] <= KEEP:
            kept.append(item)
    return kept


def write(args):
    try:
        with open(args.feed, encoding='utf-8') as f:
            old = read_items(unsigned(f.read()))
    except FileNotFoundError:
        old = []
    item = new_item(args)
    # The item replaces only its own: the same version for the same architecture. The
    # other architecture's item of that version stays (ADR 0041).
    kept = [o for o in old if (o['version'], o['os']) != (item['version'], item['os'])]
    platform = getattr(args, 'platform', 'mac')
    with open(args.feed, 'w', encoding='utf-8', newline='\n') as f:
        f.write(feed_xml(args.repo, newest_of_each([item] + kept), platform))


def _version_key(version):
    base, _, beta = version.partition('-beta.')
    return tuple(int(x) for x in base.split('.')) + ((int(beta),) if beta else (10 ** 6,))


def pause(args):
    """ADR 0042: stop offering a release, or offer it again. Windows' updater skips an
    item marked stedding:paused (from 0.7.8); Sparkle cannot skip one, so the Mac's item
    leaves the feed for updates/paused/ and comes back from there."""
    import json
    import os
    with open(args.feed, encoding='utf-8') as f:
        items = read_items(unsigned(f.read()))
    windows = any(i.get('os') in WINDOWS_OSES for i in items)
    stash_dir = os.path.join(os.path.dirname(os.path.abspath(args.feed)), 'paused')
    stash = os.path.join(stash_dir, '%s-%s.json' % (
        os.path.splitext(os.path.basename(args.feed))[0], args.version))
    repo = args.repo
    if windows:
        found = [i for i in items if i['version'] == args.version]
        if not found:
            raise SystemExit('%s has no item for %s' % (args.feed, args.version))
        for i in found:
            i['paused'] = '' if args.resume else '1'
    elif args.resume:
        if not os.path.exists(stash):
            raise SystemExit('%s was not paused here (no %s)' % (args.version, stash))
        with open(stash, encoding='utf-8') as f:
            item = json.load(f)
        items = sorted([i for i in items if i['version'] != args.version] + [item],
                       key=lambda i: _version_key(i['version']), reverse=True)
        os.remove(stash)
    else:
        found = [i for i in items if i['version'] == args.version]
        if not found:
            raise SystemExit('%s has no item for %s' % (args.feed, args.version))
        os.makedirs(stash_dir, exist_ok=True)
        with open(stash, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(found[0], f, indent=1, sort_keys=True)
            f.write('\n')
        items = [i for i in items if i['version'] != args.version]
    with open(args.feed, 'w', encoding='utf-8', newline='\n') as f:
        f.write(feed_xml(repo, items, 'windows' if windows else 'mac'))


def attach_signature(args):
    """Sparkle's signed-feed form: the signature over every byte before it, and that
    length, in a comment at the end (updates Up15). The bytes signed are the file's as
    it is on disk when this runs, which is what the signature was made over."""
    if not re.match(r'^[A-Za-z0-9+/]+={0,2}$', args.signature):
        raise SystemExit('not an EdDSA signature: %s' % args.signature)
    with open(args.feed, 'rb') as f:
        data = f.read()
    if SIGNATURE_MARK.encode() in data:
        raise SystemExit('%s is signed already' % args.feed)
    with open(args.feed, 'ab') as f:
        f.write(('%s\nedSignature: %s\nlength: %d\n-->\n'
                 % (SIGNATURE_MARK, args.signature, len(data))).encode())


def check(args):
    with open(args.feed, encoding='utf-8') as f:
        items = read_items(f.read())
    for item in items:
        print('%s  %s  %s bytes%s' % (item['version'], item['bundle_version'],
                                      item['length'],
                                      '  ' + item['os'] if item['os'] else ''))
    return 0 if items else 1


def selftest():
    class A:
        pass
    a = A()
    a.repo, a.version, a.bundle_version = 'o/r', '0.2.0-beta.16', '10020.16'
    a.minimum_system, a.length, a.signature = '12.0', '123', 'abc+/='
    a.date = 'Fri, 16 Oct 2026 12:00:00 +0000'
    first = new_item(a)
    text = feed_xml('o/r', [first])
    items = read_items(text)
    assert items == [first], items
    a.version, a.bundle_version = '0.2.0-beta.17', '10020.17'
    second = new_item(a)
    items = read_items(feed_xml('o/r', [second] + items))
    assert [i['version'] for i in items] == ['0.2.0-beta.17', '0.2.0-beta.16']
    assert items[0]['url'].endswith('/v0.2.0-beta.17/Stedding-0.2.0-beta.17-arm64.dmg')
    assert title_of('0.2.0-beta.17') == 'Stedding 0.2.0 beta 17'
    for bad in ('0.2.0-rc.1', 'v0.2.0', '0.2'):
        a.version = bad
        try:
            new_item(a)
        except SystemExit:
            continue
        raise AssertionError('accepted ' + bad)
    # Windows items (updates Up14): their own version shape and enclosure.
    a.platform, a.version, a.bundle_version = 'windows', '0.2.0-beta.19', '156.2.0.19'
    win = new_item(a)
    text = feed_xml('o/r', [win], 'windows')
    items = read_items(text)
    assert items[0]['os'] == 'windows-x64' and items[0]['bundle_version'] == '156.2.0.19', items
    assert items[0]['url'].endswith('/v0.2.0-beta.19/Stedding-0.2.0-beta.19-win-x64.exe')
    assert 'for Windows' in text
    a.bundle_version = '10020.19'
    try:
        new_item(a)
        raise AssertionError('a Mac bundle version passed for Windows')
    except SystemExit:
        pass
    signed = text + SIGNATURE_MARK + '\nedSignature: abc=\nlength: %d\n-->\n' % len(text.encode())
    assert unsigned(signed) == text
    assert read_items(signed)[0]['version'] == '0.2.0-beta.19'
    # updates Up23: an important item carries Sparkle's criticalUpdate and its reason,
    # and both survive the next release's rewrite.
    a.platform, a.version, a.bundle_version = 'mac', '0.4.0-beta.9', '10040.9'
    a.important = 'Fixes a security hole in the PDF viewer'
    urgent = new_item(a)
    text = feed_xml('o/r', [urgent])
    assert '<sparkle:criticalUpdate></sparkle:criticalUpdate>' in text, text
    assert read_items(text)[0]['important'] == a.important
    a.version, a.bundle_version, a.important = '0.4.0-beta.10', '10040.10', None
    later = new_item(a)
    items = read_items(feed_xml('o/r', [later] + read_items(text)))
    assert items[0]['important'] == '' and items[1]['important'] == urgent['important']
    a.important = 'two\nlines'
    try:
        new_item(a)
        raise AssertionError('a reason of two lines passed')
    except SystemExit:
        pass
    # ADR 0042: a beta's item is in the beta channel, a phased rollout writes Sparkle's
    # interval, and both survive the next release's rewrite.
    a.important = None
    a.version, a.bundle_version, a.phased = '0.4.1-beta.1', '10041.1', '7d'
    beta = new_item(a)
    assert beta['channel'] == 'beta' and beta['phased'] == '86400', beta
    text = feed_xml('o/r', [beta])
    assert '<sparkle:channel>beta</sparkle:channel>' in text, text
    assert '<sparkle:phasedRolloutInterval>86400</sparkle:phasedRolloutInterval>' in text
    a.version, a.bundle_version, a.phased = '0.4.1', '10041.999', None
    stable = new_item(a)
    items = read_items(feed_xml('o/r', [stable] + read_items(text)))
    assert items[0]['channel'] == '' and items[0]['phased'] == ''
    assert items[1]['channel'] == 'beta' and items[1]['phased'] == '86400'
    for bad in ('3', '3w', '5m', ''):
        try:
            phased_seconds(bad)
            raise AssertionError('accepted the duration %r' % bad)
        except SystemExit:
            pass
    # ADR 0042: a pause marks the Windows item and moves the Mac's out, and both undo.
    import os
    import tempfile
    with tempfile.TemporaryDirectory() as d:
        a.platform, a.version, a.bundle_version = 'windows', '0.4.1', '156.41.1.999'
        win_new = new_item(a)
        a.version, a.bundle_version = '0.4.0', '156.40.0.999'
        win_old = new_item(a)
        wfeed = os.path.join(d, 'appcast-windows.xml')
        with open(wfeed, 'w', encoding='utf-8') as f:
            f.write(feed_xml('o/r', [win_new, win_old], 'windows'))
        p = A()
        p.feed, p.version, p.resume, p.repo = wfeed, '0.4.1', False, 'o/r'
        pause(p)
        with open(wfeed, encoding='utf-8') as f:
            got = read_items(f.read())
        assert [i['paused'] for i in got] == ['1', ''], got
        p.resume = True
        pause(p)
        with open(wfeed, encoding='utf-8') as f:
            assert [i['paused'] for i in read_items(f.read())] == ['', '']
        mfeed = os.path.join(d, 'appcast.xml')
        with open(mfeed, 'w', encoding='utf-8') as f:
            f.write(feed_xml('o/r', [stable, urgent]))
        p.feed, p.version, p.resume = mfeed, '0.4.1', False
        pause(p)
        with open(mfeed, encoding='utf-8') as f:
            assert [i['version'] for i in read_items(f.read())] == ['0.4.0-beta.9']
        assert os.path.exists(os.path.join(d, 'paused', 'appcast-0.4.1.json'))
        p.resume = True
        pause(p)
        with open(mfeed, encoding='utf-8') as f:
            assert [i['version'] for i in read_items(f.read())] == ['0.4.1', '0.4.0-beta.9']
        assert not os.path.exists(os.path.join(d, 'paused', 'appcast-0.4.1.json'))
    # ADR 0041: the Windows feed has an item per architecture, each with its own sparkle:os
    # and address. A rewrite replaces only its own architecture's item of that version,
    # keeps five of each, and a pause marks the items of both.
    with tempfile.TemporaryDirectory() as d:
        wfeed = os.path.join(d, 'appcast-windows.xml')

        def publish(version, arch, signature='abc=', phased=None):
            w = A()
            w.feed, w.repo, w.platform, w.arch, w.version = wfeed, 'o/r', 'windows', arch, version
            w.bundle_version = '159.5.%s.999' % version.split('.')[2]
            w.minimum_system, w.length, w.signature = '10.0', '100', signature
            w.date, w.phased = 'Sun, 06 Dec 2026 12:00:00 +0000', phased
            write(w)
            with open(wfeed, encoding='utf-8') as f:
                text = f.read()
            return text, [(i['version'], i['os']) for i in read_items(text)], read_items(text)

        publish('0.5.1', 'x64')
        text, got, items = publish('0.5.1', 'arm64')
        assert got == [('0.5.1', 'windows-arm64'), ('0.5.1', 'windows-x64')], got
        assert 'sparkle:os="windows-arm64"' in text and 'sparkle:os="windows-x64"' in text
        assert items[0]['url'] == ('https://github.com/o/r/releases/download/v0.5.1/'
                                   'Stedding-0.5.1-win-arm64.exe'), items[0]
        assert items[1]['url'].endswith('/v0.5.1/Stedding-0.5.1-win-x64.exe'), items[1]
        # The x64 item written again replaces its own and keeps the ARM64 one.
        text, got, items = publish('0.5.1', 'x64', signature='again=')
        assert got == [('0.5.1', 'windows-x64'), ('0.5.1', 'windows-arm64')], got
        assert [i['signature'] for i in items] == ['again=', 'abc='], items
        # A phased ARM64 item keeps its rollout when the x64 item of its version is written.
        publish('0.5.2', 'arm64', phased='7d')
        text, got, items = publish('0.5.2', 'x64')
        assert got[:2] == [('0.5.2', 'windows-x64'), ('0.5.2', 'windows-arm64')], got
        assert items[1]['phased'] == '86400' and items[0]['phased'] == '', items
        # Five of each architecture: x64 releases do not push the ARM64 items out.
        for patch in range(3, 8):
            text, got, items = publish('0.5.%d' % patch, 'x64')
        assert [v for v, o in got if o == 'windows-x64'] == [
            '0.5.7', '0.5.6', '0.5.5', '0.5.4', '0.5.3'], got
        assert [v for v, o in got if o == 'windows-arm64'] == ['0.5.2', '0.5.1'], got
        for patch in range(3, 8):
            text, got, items = publish('0.5.%d' % patch, 'arm64')
        assert len(got) == 10 and got[:2] == [('0.5.7', 'windows-arm64'),
                                              ('0.5.7', 'windows-x64')], got
        assert [v for v, o in got if o == 'windows-arm64'] == [
            '0.5.7', '0.5.6', '0.5.5', '0.5.4', '0.5.3'], got
        # An ARM64 item written late for an older release still sits by its version.
        publish('0.5.4', 'arm64', signature='late=')
        with open(wfeed, encoding='utf-8') as f:
            got = [(i['version'], i['os']) for i in read_items(f.read())]
        assert got[4:6] == [('0.5.5', 'windows-arm64'), ('0.5.5', 'windows-x64')], got
        assert got[6] == ('0.5.4', 'windows-arm64'), got
        p = A()
        p.feed, p.version, p.resume, p.repo = wfeed, '0.5.7', False, 'o/r'
        pause(p)
        with open(wfeed, encoding='utf-8') as f:
            got = [(i['version'], i['os'], i['paused']) for i in read_items(f.read())]
        assert [g for g in got if g[2]] == [('0.5.7', 'windows-arm64', '1'),
                                            ('0.5.7', 'windows-x64', '1')], got
        p.resume = True
        pause(p)
        with open(wfeed, encoding='utf-8') as f:
            assert not any(i['paused'] for i in read_items(f.read()))
    a.platform, a.arch, a.version, a.bundle_version = 'mac', 'arm64', '0.5.1', '10051.999'
    try:
        new_item(a)
        raise AssertionError('--arch passed for the Mac')
    except SystemExit:
        pass
    a.platform, a.arch, a.bundle_version = 'windows', 'x86', '159.5.1.999'
    try:
        new_item(a)
        raise AssertionError('accepted the architecture x86')
    except SystemExit:
        pass
    print('appcast.py: ok')
    return 0


def main(argv):
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest='command', required=True)
    w = sub.add_parser('write')
    for name in ('feed', 'repo', 'version', 'bundle-version', 'minimum-system',
                 'length', 'signature', 'date'):
        w.add_argument('--' + name, required=True)
    # The n-1 check's local feed serves the image itself (docs/HANDOFF.md,
    # "The updater"); a release's comes from the release.
    w.add_argument('--url')
    w.add_argument('--platform', choices=('mac', 'windows'), default='mac')
    # ADR 0041: which Windows installer the item is for (x64 when not given).
    w.add_argument('--arch', choices=WINDOWS_ARCHES)
    # updates Up23 (ADR 0031): an important update, with its reason.
    w.add_argument('--important')
    # ADR 0042: a phased rollout over this duration (36h, 3d).
    w.add_argument('--phased')
    pz = sub.add_parser('pause')
    pz.add_argument('--feed', required=True)
    pz.add_argument('--version', required=True)
    pz.add_argument('--repo', required=True)
    pz.add_argument('--resume', action='store_true')
    s = sub.add_parser('attach-signature')
    s.add_argument('--feed', required=True)
    s.add_argument('--signature', required=True)
    c = sub.add_parser('check')
    c.add_argument('--feed', required=True)
    sub.add_parser('selftest')
    args = parser.parse_args(argv)
    if args.command == 'write':
        write(args)
        return 0
    if args.command == 'check':
        return check(args)
    if args.command == 'attach-signature':
        attach_signature(args)
        return 0
    if args.command == 'pause':
        pause(args)
        return 0
    return selftest()


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
