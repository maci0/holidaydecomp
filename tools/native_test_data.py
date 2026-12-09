"""Keep isolated data probes independent of whole-program allocation owners."""
from functools import cache
import re
import struct

import decompile
import gen_data


@cache
def _fixture():
    image = decompile.Image(decompile.ORIGINAL)
    source, _ = gen_data.unit_source(image)
    _, owners, *_ = gen_data.distributed_data(image)
    return source, owners


def flat_data_source():
    return _fixture()[0]


@cache
def _map_constants():
    """{name: value} of the integer constants in MAP's interface."""
    import pascal_source
    text = (pascal_source.ROOT / 'src/main/MAP.PAS').read_text(encoding='latin-1')
    interface = text[:re.search(r'(?mi)^implementation\b', text).start()]
    return dict(re.findall(r'(?m)^  (\w+) = (\d+);$', interface))


def flat_data_references(source):
    """Bind canonical references to the flat storage supplied by a probe, and write MAP's
    interface integer constants as their values, as the compiler does, so a probe needs
    neither unit."""
    owners = _fixture()[1]
    def replace(match):
        unit, name = match.groups()
        return 'DataVal.' + name if owners.get(name) == unit.upper() else match[0]
    constants = _map_constants()
    source = re.sub(r'\b(?:MAP\.)?(\w+)\b', lambda m: constants.get(m[1], m[0]), source)
    return re.sub(r'\b(\w+)\.(\w+)', replace, source)


def form_layout(image, name):
    marker = bytes([len(name)]) + name.encode('latin1')
    candidates = []
    for segment in image.segments:
        for match in re.finditer(re.escape(marker), segment.data):
            at = match.start()
            if at < 154 or struct.unpack_from('<H', segment.data, at - 148)[0] != at:
                continue
            table = struct.unpack_from('<H', segment.data, at - 154)[0]
            if table + 2 <= len(segment.data):
                candidates.append((segment, at))
    assert len(candidates) == 1, (name, len(candidates))
    segment, at = candidates[0]
    size = struct.unpack_from('<H', segment.data, at - 146)[0]
    table = struct.unpack_from('<H', segment.data, at - 154)[0]
    count = struct.unpack_from('<H', segment.data, table)[0]
    assert count < 200, (name, count)
    fields = {}
    pos = table + 4
    for _ in range(count):
        offset = struct.unpack_from('<H', segment.data, pos)[0]
        length = segment.data[pos + 4]
        field = segment.data[pos + 5:pos + 5 + length].decode('latin1')
        assert field.isidentifier(), (name, field)
        assert field not in fields, (name, field)
        assert offset + 4 <= size, (name, field, offset, size)
        fields[field] = offset
        pos += 5 + length
    return (size, fields)


_UNIT_ENTRY = re.compile(r'^  (\w+) = (.*)$')
_SECTION = re.compile(r'(?i)^(const|type|var|label)\s*$')


@cache
def _unit_entries():
    """{unit: {lowercased name: (section, declaration lines)}} for the `const` and
    `type` entries declared at implementation level in each committed unit."""
    import pascal_source
    out = {}
    for path in sorted((pascal_source.ROOT / 'src/main').glob('*.PAS')):
        text = path.read_text(encoding='latin-1')
        start = re.search(r'(?mi)^implementation\b', text)
        if not start:
            continue
        entries, section, lines = {}, None, text[start.end():].split('\n')
        index = 0
        while index < len(lines):
            line = lines[index]
            header = _SECTION.match(line)
            if header:
                section = header[1].lower()
            elif re.match(r'(?i)^(procedure|function|constructor|destructor|\{ ADDRESS:)', line):
                section = None
            elif section in ('const', 'type') and (entry := _UNIT_ENTRY.match(line)):
                block = [line]
                if re.match(r'(?i)(packed\s+)?record\s*$', entry[2]):
                    while not lines[index].startswith('  end;'):
                        index += 1
                        block.append(lines[index])
                entries[entry[1].lower()] = (section, block)
            index += 1
        out[path.stem.upper()] = entries
    return out


def with_unit_declarations(routine, unit, *names):
    """*routine* with the implementation-level `const`/`type` entries *names* of *unit*
    declared locally, so a probe can compile the routine text alone."""
    entries = _unit_entries()[unit]
    wanted = {name.lower() for name in names}
    missing = wanted - entries.keys()
    if missing:
        raise KeyError(f"no unit-level declaration of {sorted(missing)}")
    sections = []
    for section in ('const', 'type'):
        block = [line for name, (kind, lines) in entries.items()
                 if kind == section and name in wanted for line in lines]
        if block:
            sections.append(section + '\n' + '\n'.join(block) + '\n')
    depth, end = 0, 0
    for end, char in enumerate(routine):
        depth += {'(': 1, ')': -1}.get(char, 0)
        if char == ';' and depth == 0:
            break
    return routine[:end + 1] + '\n' + ''.join(sections).rstrip('\n') + routine[end + 1:]
