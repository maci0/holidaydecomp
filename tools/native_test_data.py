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


def flat_data_references(source):
    """Bind canonical references to the flat storage supplied by a probe."""
    owners = _fixture()[1]
    def replace(match):
        unit, name = match.groups()
        return 'DataVal.' + name if owners.get(name) == unit.upper() else match[0]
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
