"""Count declaration sites in tracked Pascal source."""
from collections import Counter
from hashlib import sha256
from pathlib import Path
import json
import re
import subprocess

TOKEN = re.compile(
    r"(?P<directive>\{\$[^}]*\}|\(\*\$.*?\*\))"
    r"|(?P<comment>\{[^}]*\}|\(\*.*?\*\)|//[^\n]*)"
    r"|(?P<literal>'(?:''|[^'])*'|\$[\da-fA-F]+|\d+)"
    r"|(?P<code>[a-zA-Z_]\w*|:=|\.\.|[^\s])",
    re.S,
)
IDENTIFIER = re.compile(r'[a-z_]\w*')
ROUTINES = {'procedure', 'function', 'constructor', 'destructor'}
SECTIONS = {'const': 'constant', 'resourcestring': 'constant', 'type': 'type', 'var': 'variable',
            'threadvar': 'variable'}
VISIBILITY = {'private', 'protected', 'public', 'published', 'automated'}
KEYWORDS = ROUTINES | SECTIONS.keys() | VISIBILITY | set(
    'absolute and array as asm assembly begin case class dispinterface div do downto else end '
    'exports file finalization for goto if implementation in inherited initialization interface '
    'is label library mod nil not object of or out packed program property raise record repeat '
    'set shl shr then to try unit until uses while with xor'.split()
)
PLACEHOLDER = re.compile(
    r'proc(?:\d+_)?[0-9a-f]+|(?:far|stub|buf|cell)[0-9a-f]+'
    r'|[abdfghlpws][a-f]{0,2}\d[0-9a-f]*|[gdw][a-f]{4}'
    r'|(?:[tp]?(?:item|thing)|p(?:pointer|integer|longint)|m|r)\d[0-9a-f]{3}'
    r'|[cv]\d[0-9a-f]{2}|(?:arr|pair|set|tbl)\d[0-9a-f]{3}(?:_l[0-9a-f]{4})?'
    r'|[tp](?:rec|record|blk|scroll|state|view)(?:arr|lad|table)?'
    r'(?=[0-9a-f]*\d)[0-9a-f]+(?:arr|n|slot|tab)?'
    r'|[tp]\w*view[0-9a-f]*\d[0-9a-f]*'
    r'|field[0-9a-f]+|(?:value|cost|percent|n)(?=[0-9a-f]*\d)[0-9a-f]+|value[a-f]{1,2}',
)
UNKNOWN_LAYOUT = re.compile(
    r'unknown|unresolved|unrecovered|opaque|reserved|^pad(?:ding|\d|[a-f][0-9a-f]+$|after|before|data\d|itemscenario)|^pad$'
    r'|^data[0-9]|^storedfarptr[0-9a-f]*\d|^unused',
)
CONVENTIONAL = set('i j k n x y z dx dy ix iy row col idx x1 x2 y1 y2'.split())
DECLARATION_BOUNDARIES = {';', ')', '(', 'record', 'object', 'class', 'case'} | VISIBILITY | SECTIONS.keys()


def category(name):
    name = name.lower()
    if UNKNOWN_LAYOUT.search(name):
        return 'explicit_unknown_or_layout'
    if PLACEHOLDER.fullmatch(name):
        return 'placeholder'
    if name in CONVENTIONAL:
        return 'conventional'
    return 'descriptive_candidate'


def tokens(source, english):
    """Yield normalized tokens and physical offsets for one language branch."""
    defines = {'expanded', 'english'} if english else set()
    active = True
    branches = []
    for match in TOKEN.finditer(source):
        value = match[0].lower()
        if match.lastgroup == 'directive':
            directive, *args = value[value.index('$') + 1:].rstrip('}*)').split() or ['']
            if directive in {'ifdef', 'ifndef'}:
                enabled = (args[0] in defines) == (directive == 'ifdef')
                branches.append((active, enabled))
                active = active and enabled
            elif directive == 'else':
                parent, enabled = branches[-1]
                active = parent and not enabled
            elif directive == 'endif':
                active, _ = branches.pop()
            elif active and directive == 'define':
                defines.add(args[0])
            elif active and directive == 'undef':
                defines.discard(args[0])
            elif directive == 'ifopt':
                # Project builds compile with default switches (-$Q- etc.).
                option = args[0] if args else ''
                enabled = option.endswith('-')
                branches.append((active, enabled))
                active = active and enabled
            elif directive in {'if', 'elseif', 'ifend'}:
                raise ValueError(f'Unsupported Pascal conditional directive: {match[0]}')
        elif active and match.lastgroup != 'comment':
            # A literal still occupies a token, e.g. a record variant label.
            yield (value if match.lastgroup == 'code' else '<literal>', match.start())
    if branches:
        raise ValueError('Unclosed Pascal conditional directive')


def is_name(word):
    return IDENTIFIER.fullmatch(word) and word not in KEYWORDS


def name_group(words, start):
    """Read a comma-separated declaration head."""
    index = start
    while is_name(words[index]):
        index += 1
        if words[index] != ',':
            return range(start, index, 2), index
        index += 1
    return range(0), start


def group_end(words, start):
    """Locate the closing bracket of a balanced parenthesis or bracket group."""
    depth = 1
    for index in range(start + 1, len(words)):
        word = words[index]
        if word in {'(', '['}:
            depth += 1
        elif word in {')', ']'}:
            depth -= 1
            if depth == 0:
                return index
    return len(words) - 1


def parameters(words, start):
    end = group_end(words, start)
    index = start + 1
    while index < end:
        if words[index] in {'const', 'var', 'out'}:
            index += 1
        names, after_names = name_group(words, index)
        if words[after_names] in {':', ';', words[end]}:
            yield from names
        index = after_names
        while index < end and words[index] != ';':
            if words[index] in {'(', '['}:
                index = group_end(words, index)
            index += 1
        index += 1


def declarations(source, english=False):
    """Yield (offset, declaration kind, spelling) for each declaration site."""
    stream = list(tokens(source, english))
    words = ['', *(value for value, _ in stream), '', '']
    section = None
    aggregates = []
    index = 1

    def site(position, kind):
        return stream[position - 1][1], kind, words[position]

    while index <= len(stream):
        word = words[index]
        previous = words[index - 1]
        following = words[index + 1]
        if word in ROUTINES:
            index += 1
            if is_name(words[index]):
                while words[index + 1] == '.':
                    index += 2
                yield site(index, 'routine')
                index += 1
                section = None
            if words[index] == '(':
                for name in parameters(words, index):
                    yield site(name, 'parameter')
                index = group_end(words, index)
            else:
                continue
        elif word == 'property' and aggregates and is_name(following):
            yield site(index + 1, 'property')
            if words[index + 2] == '[':
                for name in parameters(words, index + 2):
                    yield site(name, 'parameter')
                index = group_end(words, index + 2)
            else:
                index += 1
        elif word in SECTIONS:
            section = SECTIONS[word]
        elif word in {'record', 'object', 'class'} and previous in {'=', ':', 'of', 'packed'}:
            if following not in {';', 'of'}:
                aggregates.append(section)
                section = None
                if following == '(':
                    index = group_end(words, index + 1)
                    # A class alias such as class(Exception); has no members.
                    if words[index + 1] == ';':
                        section = aggregates.pop()
        elif word == 'end' and aggregates:
            section = aggregates.pop()
        elif word in {'begin', 'asm', 'implementation', 'initialization', 'finalization',
                      'uses', 'exports', 'label'}:
            section = None
            if word == 'asm':
                while words[index + 1] not in {'end', ''}:
                    index += 1
        elif word in {'(', '['}:
            # The parenthesized arms of a variant record contain field declarations.
            if not (aggregates and word == '(' and previous == ':'):
                index = group_end(words, index)
        elif (section or aggregates) and previous in DECLARATION_BOUNDARIES:
            names, after_names = name_group(words, index)
            delimiter = words[after_names]
            kind = section or 'field'
            expected = {'constant': {'=', ':'}, 'type': {'='}}.get(kind, {':'})
            if names and delimiter in expected:
                if kind == 'field' and words[after_names + 1] == '(':
                    # A parenthesized field type is an enum. Variant arms contain declarations.
                    first = after_names + 2
                    _, after_members = name_group(words, first)
                    if words[after_members] != ')':
                        index += 1
                        continue
                for name in names:
                    yield site(name, kind)
                index = after_names - 1
                if kind == 'type' and words[after_names + 1] == '(':
                    first = after_names + 2
                    for member in name_group(words, first)[0]:
                        yield site(member, 'enum_member')
                    index = group_end(words, after_names + 1)
        index += 1


def counts_for(sites):
    return dict(sorted(Counter(category(name) for _, _, name in sites).items()))


def census():
    files = {}
    input_sha256 = {}
    all_counts = Counter()
    kinds = {}
    language_counts = {'german': Counter(), 'english': Counter()}
    paths = subprocess.check_output(['git', 'ls-files', '-z', 'src']).decode().split('\0')
    for name in filter(None, paths):
        path = Path(name)
        if path.suffix.lower() not in {'.pas', '.dpr', '.inc'}:
            continue
        raw = path.read_bytes()
        input_sha256[name] = sha256(raw).hexdigest()
        source = raw.decode('latin1')
        german = set(declarations(source))
        english = set(declarations(source, english=True))
        shared_source = german | english
        per_file = counts_for(shared_source)
        files[name] = per_file
        all_counts.update(per_file)
        language_counts['german'].update(counts_for(german))
        language_counts['english'].update(counts_for(english))
        for _, kind, spelling in shared_source:
            kinds.setdefault(kind, Counter())[category(spelling)] += 1
    return {
        'scope': 'Physical declaration sites in tracked Pascal source under src, including SDK declarations.',
        'interpretation': 'Spelling categories are heuristic. Descriptive candidates require semantic review.',
        'counts': dict(sorted(all_counts.items())),
        'by_kind': {kind: dict(sorted(kinds[kind].items())) for kind in sorted(kinds)},
        'by_language_scope': (
            'File-local conditional scans of every tracked Pascal file. '
            'German starts without EXPANDED and ENGLISH, English with both. '
            'Each include is scanned independently. Unit dependencies, compiler reachability, '
            'and linked output are outside this measurement.'
        ),
        'by_language': {language: dict(sorted(counts.items())) for language, counts in language_counts.items()},
        'files': files,
        'input_sha256': input_sha256,
    }


if __name__ == '__main__':
    from proj_lock import locked
    with locked():
        report = census()
    print(json.dumps(report, indent=2))
