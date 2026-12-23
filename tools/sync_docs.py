#!/usr/bin/env python3
"""Generate docs/DCTelnet.readme and docs/DCTelnet.guide from the Markdown docs.

Usage: sync_docs.py [--check]

docs/DCTelnet.readme (Aminet, plain text) is made from the README.md sections
enclosed in these markers:

    <!-- BEGIN: synced to Amiga docs by tools/sync_docs.py -->
    ...
    <!-- END: synced to Amiga docs by tools/sync_docs.py -->

Its Aminet header (Short:, Author:, ...) is kept as-is from the existing
file and must be edited by hand, except its Version: field.

docs/DCTelnet.guide (AmigaGuide) is made from the same README.md sections,
docs/USAGE.md and docs/CHANGELOG.md. The MAIN node holds the logo and a
menu of the top-level nodes: Introduction (the README.md text before its
first "##" section), one node per "##" section of README.md, a node named
after the USAGE.md title (its introduction and a menu of its sub-nodes,
one per "##" section of USAGE.md) and the whole of CHANGELOG.md.
The version (in the guide and the readme's Version: field) comes from
DCTELNET_VERSION in src/DCTelnet.c.

Both files are wrapped to 75 columns (to fit a TextEdit window on the Amiga)
and encoded in ISO-8859-1.

With --check, nothing is written: the script exits with status 1 if a
generated file is out of date.
"""
import os
import re
import sys
import textwrap

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
README_MD = os.path.join(ROOT, 'README.md')
USAGE_MD = os.path.join(ROOT, 'docs', 'USAGE.md')
CHANGELOG_MD = os.path.join(ROOT, 'docs', 'CHANGELOG.md')
AMINET_README = os.path.join(ROOT, 'docs', 'DCTelnet.readme')
AMIGA_GUIDE = os.path.join(ROOT, 'docs', 'DCTelnet.guide')
VERSION_SOURCE = os.path.join(ROOT, 'src', 'DCTelnet.c')
# Links to these files become links to their guide node, or "text (in
# DCTelnet.guide)" in the Aminet readme.
GUIDE_DOCS = ('docs/USAGE.md', 'docs/CHANGELOG.md')

BEGIN_MARKER = '<!-- BEGIN: synced to Amiga docs by tools/sync_docs.py -->'
END_MARKER = '<!-- END: synced to Amiga docs by tools/sync_docs.py -->'
PROJECT_URL = 'https://github.com/bruno-frederic/dctelnet'
WIDTH = 75

# Already escaped for AmigaGuide (a backslash is written "\\").
LOGO = r"""     ______  ______ ____________________    __    ___________________
    /\\_____\\/\\_____\\\\_________\\______\\__\\  /\\_\\  /\\__\\______\\_________\\
   / /  ___ \\/  ___//___   ___/  ____/  / / /  \\/ /  /  ____/___   ___/
  / /  // / /  /     / /  // /  /_\\ /  / / /    \\/  /  /_\\   / /  /
 / /  // / /  /_    / /  // /  ___//  /_/ /   /\\   /  ___/  / /  /
/ /  /_\\/ /  /__\\  / /  // /  /__\\/  /__\\/   / /  /  /__\\  / /  /
\\/_______/______/  \\/__/ \\/______/______/___/\\/__/______/  \\/__/"""

# Characters replaced by a plain-text equivalent: those outside ISO-8859-1,
# and accented letters that the Aminet readme spells without accent.
CHAR_REPLACEMENTS = {
    '\u2010': '-', '\u2011': '-', '\u2012': '-', '\u2013': '-', '\u2014': '-',
    '\u2018': "'", '\u2019': "'", '\u201c': '"', '\u201d': '"',
    '\u2026': '...', '\u2192': '->', '\u00a0': ' ',
    '\u00e7': 'c',
}

IMAGE_RE = re.compile(r'^\s*!\[[^\]]*\]\([^)]*\)\s*$')
LINK_RE = re.compile(r'\[([^\]]+)\]\(([^)\s]+)\)')
LIST_ITEM_RE = re.compile(r'^(\s*)([-*]|\d+\.)\s+')
HEADING_RE = re.compile(r'^(#+)\s+(.*)$')
TOC_RE = re.compile(r'^\s*(\*\*Contents\*\*|[-*] \[[^\]]+\]\(#[^)]+\))\s*$')


def fail(msg):
    sys.exit('sync_docs: ' + msg)


def read(path, encoding='utf-8'):
    with open(path, encoding=encoding) as f:
        return f.read()


def extract_synced_blocks(markdown):
    blocks = []
    lines = None
    for number, line in enumerate(markdown.splitlines(), 1):
        stripped = line.strip()
        if stripped == BEGIN_MARKER:
            if lines is not None:
                fail('README.md:%d: nested BEGIN marker' % number)
            lines = []
        elif stripped == END_MARKER:
            if lines is None:
                fail('README.md:%d: END marker without BEGIN' % number)
            blocks.append(lines)
            lines = None
        elif lines is not None:
            lines.append(line)
    if lines is not None:
        fail('README.md: missing END marker')
    if not blocks:
        fail('README.md: no synced block found')
    return blocks


def read_aminet_header():
    try:
        text = read(AMINET_README, 'iso-8859-1')
    except FileNotFoundError:
        fail('%s not found: its Aminet header is needed' % AMINET_README)
    header = []
    for line in text.splitlines():
        if not line.strip():
            break
        header.append(line)
    if not header or not header[0].startswith('Short:'):
        fail('%s must start with an Aminet header (Short: ...)' % AMINET_README)
    return header


def read_version():
    match = re.search(r'#define DCTELNET_VERSION "([^"]+)"', read(VERSION_SOURCE, 'iso-8859-1'))
    if not match:
        fail('DCTELNET_VERSION not found in src/DCTelnet.c')
    return match.group(1)


def slug(text):
    # Same anchors as GitHub for plain ASCII titles; also used as node names.
    return re.sub(r'[^a-z0-9 -]', '', text.lower()).strip(' -').replace(' ', '-')


def strip_non_latin1(text):
    # Drops emoji (and their variation selectors) from headings.
    return ''.join(char for char in text if ord(char) < 256)


def convert_link(match, nodes):
    text, url = match.group(1), match.group(2)
    key = slug(url) if url.startswith('#') else url
    if nodes is not None and key in nodes:
        return '@{"%s" LINK %s}' % (text, nodes[key])
    if nodes is None and url in GUIDE_DOCS:
        return '%s (in DCTelnet.guide)' % text
    if not re.match(r'^[a-z]+://', url):
        return text  # link to a repository file or a section
    if '/' in text and url.rstrip('/').endswith(text.rstrip('/')):
        return url  # e.g. [comm/tcp/DCTelnet](https://aminet.net/.../comm/tcp/DCTelnet)
    return '%s (%s)' % (text, url)


def convert_inline(text, nodes=None):
    """Plain text when nodes is None, else AmigaGuide (nodes maps anchors to node names)."""
    guide = nodes is not None
    text = text.replace('\\*', '\x01')
    if guide:
        text = text.replace('\\', '\\\\')
    text = LINK_RE.sub(lambda m: convert_link(m, nodes), text)
    text = re.sub(r'\*\*(.+?)\*\*', r'@{b}\1@{ub}' if guide else r'\1', text)
    if guide:
        text = re.sub(r'(?<![\w*])\*(\S(?:.*?\S)?)\*(?![\w*])', r'@{i}\1@{ui}', text)
        text = text.replace('\U0001d538', 'A')
    return text.replace('`', '').replace('\x01', '*')


def wrap(text, first_prefix='', next_prefix=''):
    # Spaces in an AmigaGuide link label must not be broken across lines.
    text = re.sub(r'@\{"[^"]*" LINK [^}]*\}', lambda m: m.group().replace(' ', '\x02'), text)
    lines = textwrap.wrap(text, width=WIDTH, initial_indent=first_prefix,
                          subsequent_indent=next_prefix,
                          break_long_words=False, break_on_hyphens=False)
    return [line.replace('\x02', ' ') for line in lines]


def markdown_to_text(lines, nodes=None):
    out = []
    parts = []                    # text of the current paragraph or list item
    first_prefix = next_prefix = ''
    in_code = False

    def flush():
        if parts:
            out.extend(wrap(' '.join(parts), first_prefix, next_prefix))
            parts.clear()

    for raw in lines:
        line = raw.rstrip()
        if line.strip().startswith('```'):
            flush()
            in_code = not in_code
            continue
        if in_code:
            out.append(line.replace('\\', '\\\\') if nodes is not None else line)
            continue
        if IMAGE_RE.match(line) or re.match(r'^\s*<!--.*-->\s*$', line):
            continue
        if not line.strip():
            flush()
            if out and out[-1] != '':
                out.append('')
            continue
        if line.strip() == '---':
            flush()
            if nodes is None:
                out.append('---')
            continue
        heading = HEADING_RE.match(line)
        if heading:
            flush()
            title = strip_non_latin1(convert_inline(heading.group(2), nodes)).strip()
            out.append('@{b}%s@{ub}' % title if nodes is not None
                       else '%s %s' % (heading.group(1), title))
            continue
        item = LIST_ITEM_RE.match(line)
        if item:
            flush()
            first_prefix = item.group(1) + item.group(2) + ' '
            next_prefix = ' ' * len(first_prefix)
            parts.append(convert_inline(line[item.end():].strip(), nodes))
            continue
        if not parts:
            first_prefix = next_prefix = ''
        parts.append(convert_inline(line.strip(), nodes))
    flush()

    while out and out[0] == '':
        out.pop(0)
    while out and out[-1] == '':
        out.pop()
    return out


def to_latin1(text):
    for char, replacement in CHAR_REPLACEMENTS.items():
        text = text.replace(char, replacement)
    for number, line in enumerate(text.splitlines(), 1):
        for char in line:
            try:
                char.encode('iso-8859-1')
            except UnicodeEncodeError:
                fail('generated line %d: character %r (U+%04X) is not ISO-8859-1; '
                     'add it to CHAR_REPLACEMENTS or remove it from the Markdown file'
                     % (number, char, ord(char)))
    return text.encode('iso-8859-1')


def generate_readme(blocks):
    lines = [re.sub(r'^(Version:\s*).*', lambda m: m.group(1) + read_version(), line)
             for line in read_aminet_header()] + ['']
    for index, block in enumerate(blocks):
        text = markdown_to_text(block)
        if not text:
            continue
        if lines[-1] != '':
            lines.append('')
        lines.extend(text)
        if index == 0:
            lines.extend(['', 'Project home page and source code:', PROJECT_URL])
    return to_latin1('\n'.join(lines) + '\n')


def heading_title(text):
    return strip_non_latin1(convert_inline(text)).strip()


def split_nodes(lines, node_level):
    """Splits Markdown lines into (file title, intro lines, [(title, body lines)]).

    A heading of node_level starts a node; deeper headings stay in the node
    body; a shallower one is the file title.
    """
    file_title, intro, nodes = None, [], []
    in_code = False
    for line in lines:
        if line.strip().startswith('```'):
            in_code = not in_code
        heading = None if in_code else HEADING_RE.match(line)
        if heading and len(heading.group(1)) < node_level:
            file_title = file_title or heading_title(heading.group(2))
        elif heading and len(heading.group(1)) == node_level:
            nodes.append((heading_title(heading.group(2)), []))
        elif nodes:
            nodes[-1][1].append(line)
        else:
            intro.append(line)
    return file_title, intro, nodes


def menu(nodes):
    # Buttons padded to the same width, so that they line up.
    width = max(len(node[0]) for node in nodes) + 2
    return [' @{"%s" LINK %s}' % (node[0].center(width), slug(node[0])) for node in nodes]


def generate_guide(blocks):
    readme_lines = [line for block in blocks for line in block + ['']]
    _, readme_intro, readme_nodes = split_nodes(readme_lines, 2)
    usage_title, usage_intro, usage_nodes = split_nodes(read(USAGE_MD).splitlines(), 2)
    _, _, changelog_nodes = split_nodes(read(CHANGELOG_MD).splitlines(), 1)
    if not usage_title:
        fail('docs/USAGE.md must start with a "#" title')
    usage_intro = [line for line in usage_intro if not TOC_RE.match(line)]

    # (title, body lines, child nodes listed in a menu, parent node name)
    nodes = [('Introduction', readme_intro, [], None)]
    nodes += [(title, body, [], None) for title, body in readme_nodes]
    nodes += [(usage_title, usage_intro, usage_nodes, None)]
    nodes += [(title, body, [], slug(usage_title)) for title, body in usage_nodes]
    nodes += [(title, body, [], None) for title, body in changelog_nodes]

    # Anchor of every heading -> name of the node holding it.
    anchors = dict(zip(GUIDE_DOCS, (slug(usage_title), slug(changelog_nodes[0][0]))))
    for title, body, _, _ in nodes:
        anchors[slug(title)] = slug(title)
        for line in body:
            heading = HEADING_RE.match(line)
            if heading:
                anchors[slug(strip_non_latin1(heading.group(2)))] = slug(title)

    version = read_version()
    out = ['@DATABASE "DCTelnet.guide"',
           '@$VER: DCTelnet.guide %s' % version,
           '@MASTER "README.md"',
           '@REM Generated by tools/sync_docs.py from README.md, %s and %s: do not edit.'
           % GUIDE_DOCS,
           '@node MAIN "DCTelnet %s"' % version,
           LOGO,
           '',
           ' ' * 18 + PROJECT_URL + '/',
           '']
    out += menu([node for node in nodes if node[3] is None])
    out += ['@EndNode']
    for title, body, children, parent in nodes:
        out += ['', '@node %s "%s"' % (slug(title), title)]
        if parent:
            out += ['@TOC %s' % parent]
        out += [''] + markdown_to_text(body, anchors)
        if children:
            out += [''] + menu(children)
        out += ['', '@EndNode']
    return to_latin1('\n'.join(out) + '\n')


def main():
    check = sys.argv[1:] == ['--check']
    if sys.argv[1:] and not check:
        sys.exit(__doc__.strip().splitlines()[2])

    blocks = extract_synced_blocks(read(README_MD))
    outputs = [(AMINET_README, generate_readme(blocks)),
               (AMIGA_GUIDE, generate_guide(blocks))]

    stale = []
    for path, content in outputs:
        with open(path, 'rb') as f:
            if f.read() == content:
                continue
        name = os.path.relpath(path, ROOT)
        stale.append(name)
        if not check:
            with open(path, 'wb') as f:
                f.write(content)
            print(name + ' updated')

    if check and stale:
        sys.exit('%s out of date: run tools/sync_docs.py' % ', '.join(stale))
    if not stale:
        print('docs are up to date')


if __name__ == '__main__':
    main()
