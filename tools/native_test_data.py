"""Keep isolated data probes independent of whole-program allocation owners."""
from functools import cache
import re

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
