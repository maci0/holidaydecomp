#!/usr/bin/env python3
"""Render and compile tracked form layouts using Rebrew's Delphi form codec."""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
import os
from pathlib import Path
import re

from rebrew.config import load_config
from rebrew.formats import dfm
from rebrew.formats.win16_res import encode_resource
from rebrew.metadata.functions import load_metadata

import unit_names

ROOT = Path(__file__).resolve().parent.parent
DIRECTORY = ROOT / "src/forms"
MODEL = DIRECTORY / "layouts.json"
# Per target, the overrides of a property it reads: the 1997 games share "expanded".
OVERRIDES = {"main": (), "english": ("expanded", "english"), "erweitert": ("expanded", "erweitert"),
             "japan": ("expanded", "japan")}


def form_directory(target: str = "main") -> Path:
    return DIRECTORY / target


def unit_for_form(cls: str) -> str:
    return unit_names.form_unit(cls)[1]


def import_node(node: dfm.Component, omitted: list[dict], form: str) -> dict:
    properties = []
    for name, value in node.props:
        if isinstance(value, dfm.Binary):
            omitted.append({"form": form, "component": node.name, "property": name, "bytes": len(value.data)})
            continue
        properties.append({"name": name, "wire_type": value.type_byte,
                           "value": value.items if isinstance(value, dfm.SetOfIdentifiers) else value.value})
    return {"class": node.cls, "name": node.name, "properties": properties,
            "children": [import_node(child, omitted, form) for child in node.kids]}


def merge_models(models: dict[str, dict]) -> dict:
    """Merge the native imports of all targets, which have identical ordered component and property trees."""
    def merge_rows(variants):
        result = []
        for rows in zip(*variants, strict=True):
            base = rows[0]
            if any((row["class"], row["name"]) != (base["class"], base["name"]) for row in rows):
                raise ValueError("Form variants have different ordered components")
            properties = []
            for props in zip(*(row["properties"] for row in rows), strict=True):
                original, english, erweitert, _ = props
                if any(prop["name"] != original["name"] for prop in props):
                    raise ValueError("Form variants have different ordered properties")
                expanded = english if english == erweitert else original
                overrides = {name: {key: prop[key] for key in ("wire_type", "value") if prop[key] != inherited[key]}
                             for name, prop, inherited in (("expanded", expanded, original), *zip(
                                 list(OVERRIDES)[1:], props[1:], [expanded] * 3, strict=True)) if prop != inherited}
                properties.append({**original, **overrides})
            result.append({**base, "properties": properties,
                           "children": merge_rows([row["children"] for row in rows])})
        return result

    imports = [models[target] for target in OVERRIDES]
    if any(model["omitted_binary_properties"] != imports[0]["omitted_binary_properties"] for model in imports):
        raise ValueError("Form variants have different omitted binary properties")
    return {
        "format": 3,
        "reference_sha256": {target: models[target]["reference_sha256"] for target in OVERRIDES},
        "omitted_binary_properties": imports[0]["omitted_binary_properties"],
        "forms": merge_rows([model["forms"] for model in imports]),
    }


def component(row: dict, *, target: str = "main") -> dfm.Component:
    for key in ("class", "name"):
        if not re.fullmatch(r"[A-Za-z_]\w*", row[key]):
            raise ValueError(f"Invalid component {key}: {row[key]!r}")
    constructors = {2: dfm.Int8, 3: dfm.Int16, 4: dfm.Int32, 6: dfm.Str,
                    7: dfm.Identifier, 11: dfm.SetOfIdentifiers}
    properties = []
    for prop in row["properties"]:
        base = prop
        for variant in ("expanded", *list(OVERRIDES)[1:]):
            if variant not in base:
                continue
            override = base[variant]
            if not isinstance(override, dict) or not override or override.keys() - {"wire_type", "value"}:
                raise ValueError(f"Invalid {variant} override for {row['name']}.{prop['name']}")
            if variant in OVERRIDES[target]:
                prop = prop | override
        kind, value = prop["wire_type"], prop["value"]
        if type(kind) is not int:
            raise ValueError(f"Invalid form wire type {kind!r}")
        if kind in (8, 9):
            if type(value) is not bool or value != (kind == 9):
                raise ValueError("Boolean form value disagrees with its wire type")
            decoded = dfm.Bool(value, kind)
        elif kind in constructors:
            expected = int if kind in (2, 3, 4) else list if kind == 11 else str
            if type(value) is not expected or (kind == 11 and any(type(item) is not str for item in value)):
                raise ValueError(f"Invalid form value for wire type {kind}: {value!r}")
            decoded = constructors[kind](value)
        else:
            raise ValueError(f"Unsupported form wire type {kind}; binary assets are not form source")
        properties.append((prop["name"], decoded))
    result = dfm.Component(row["class"], row["name"], properties,
                           [component(child, target=target) for child in row["children"]])
    dfm.encode(result)  # Check Delphi widths, identifiers and short strings before resource writes.
    return result


def forms_from_model(data: dict, *, target: str = "main") -> list[dfm.Component]:
    if target not in OVERRIDES:
        raise ValueError(f"Unknown form target {target!r}")
    if data.get("format") != 3:
        raise ValueError("Unsupported form source format")
    forms = [component(row, target=target) for row in data["forms"]]
    classes = [form.cls for form in forms]
    if len(classes) != len(set(classes)) or set(classes) != set(unit_names.FORM_ORDER):
        raise ValueError("Form sources must define every known form class exactly once")
    return forms


def load_forms(path: Path | None = None, *, target: str = "main") -> list[dfm.Component]:
    path = MODEL if path is None else path
    return forms_from_model(json.loads(path.read_text()), target=target)


def render_index(forms: list[dfm.Component], *, target: str = "main", directory: Path | None = None) -> str:
    config = load_config(root=ROOT, target=target)
    directory = directory or form_directory(target)
    module = config.module

    def link(path: Path) -> str:
        return Path(os.path.relpath(path, directory)).as_posix()

    metadata = load_metadata(ROOT)
    bindings = {row.get("name", "").casefold(): (va, row.get("file"))
                for (owner, va), row in metadata.items() if owner == module}
    resource_name = {"main": "HOLIDAY.RES", "english": "HOLIDAYE.RES", "erweitert": "HOLIDAYX.RES",
                     "japan": "HOLIDAYE.RES"}[target]
    build_command = "make build" if target == "main" else f"./build.sh {target}"
    lines = ["# Form sources", "",
             f"Edit the shared [layouts.json]({link(MODEL)}) model. `.DFM` files are generated snapshots.",
             f"Run `make forms` after editing the model. `{build_command}` compiles these layouts into local `{resource_name}`.",
             "The source build uses the textual application icon model.",
             "Layouts define geometry, properties and event wiring. Pascal implements callbacks.", "",
             f"See [form reconstruction]({link(ROOT / 'docs/forms.md')}) for the build and evidence boundaries.", "",
             "| Form | Pascal unit | Components | Events |", "| --- | --- | ---: | ---: |"]
    for root in forms:
        unit = unit_for_form(root.cls)
        lines.append(f"| [{root.cls}]({root.cls}.DFM) | [{unit}.PAS]({link(ROOT / 'src/main' / (unit + '.PAS'))}) | "
                     f"{len(list(root.walk())) - 1} | {sum(len(node.events()) for node in root.walk())} |")
    for root in forms:
        lines += ["", f"## {root.cls}", "", "| Component | Event | Handler | Native address |",
                  "| --- | --- | --- | --- |"]
        for node in root.walk():
            for event, method in node.events():
                va, file = bindings.get(f"{root.cls}.{method}".casefold(), (None, None))
                address = f"`{va >> 16}:0x{va & 0xffff:04X}` / `{module}.0x{va:08x}`" if va is not None else "not bound"
                handler = f"[{method}]({link(ROOT / file)})" if file else f"`{method}`"
                lines.append(f"| `{node.name}` | `{event}` | {handler} | {address} |")
    return "\n".join(lines) + "\n"


def snapshots(forms: list[dfm.Component], *, target: str = "main", directory: Path | None = None) -> dict[Path, str]:
    directory = directory or form_directory(target)
    return {**{directory / f"{form.cls}.DFM": dfm.render(form) for form in forms},
            directory / "README.md": render_index(forms, target=target, directory=directory)}


def recover_icon(data: bytes, first_form: int) -> tuple[bytes, bytes] | None:
    """The application icon the project linked, as (image, group-directory).

    The trailer holds it just before the form streams: the icon image (a DIB
    whose `biSize` is 40) then, after padding, the 22-byte `RT_GROUP_ICON`
    directory whose entry names the image by id.  Both are recovered from the
    image rather than from the shipped `.ico`, because the linker rewrites the
    directory (the entry's last field is the resource id, not the file offset).
    """
    start = max(0, first_form - 2048)
    window = data[start:first_form]
    for pos in range(len(window) - 22, -1, -1):
        cand = window[pos : pos + 22]
        if cand[:6] != b"\x00\x00\x01\x00\x01\x00":
            continue
        width, height = cand[6], cand[7]
        planes = int.from_bytes(cand[10:12], "little")
        bpp = int.from_bytes(cand[12:14], "little")
        size = int.from_bytes(cand[14:18], "little")
        ident = int.from_bytes(cand[18:20], "little")
        if not (width and height and planes in (0, 1) and bpp in (1, 4, 8, 24, 32)):
            continue
        if size <= 0 or ident == 0:
            continue
        # Image ends within one 512-byte alignment unit of the directory.
        absolute = start + pos
        for pad in range(0, 512):
            image_end = absolute - pad
            image_start = image_end - size
            if (
                image_start < start
                or data[image_start : image_start + 4] != b"\x28\x00\x00\x00"
            ):
                continue
            return data[image_start:image_end], cand[:20]
    return None


def resource(forms: list[dfm.Component], reference: bytes | None = None) -> bytes:
    prefix = b""
    if reference is not None:
        native = dfm.parse_forms(reference)
        originals = {form.cls: form for _, form, _ in native}
        if len(originals) != len(native) or set(originals) != {form.cls for form in forms}:
            raise ValueError("Reference form classes differ from the source model")
        forms = copy.deepcopy(forms)
        for form in forms:
            nodes = {(node.name, node.cls): node for node in originals[form.cls].walk()}
            for node in form.walk():
                original = nodes.get((node.name, node.cls))
                if original is None:
                    continue
                for index, (name, value) in enumerate(original.props):
                    if isinstance(value, dfm.Binary):
                        if any(prop == name for prop, _ in node.props):
                            raise ValueError(f"Binary reference property already defined: {node.name}.{name}")
                        node.props.insert(index, (name, value))
        icon = recover_icon(reference, native[0][0])
        if icon is None:
            raise ValueError("Reference application icon could not be recovered")
        image, group = icon
        prefix = encode_resource(1, image, 3, 0x1010) + encode_resource("MAINICON", group, 14, 0x1010)
    return prefix + b"".join(encode_resource(form.cls.upper(), b"TPF0" + dfm.encode(form)) for form in forms)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", choices=tuple(OVERRIDES), default="main")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--resource", type=Path, help="write local compiled form resources")
    parser.add_argument("--import-reference", action="store_true", help="explicitly import all reference layouts, omitting binary properties")
    parser.add_argument("--force", action="store_true", help="replace an existing model during import")
    args = parser.parse_args()
    if args.check and args.resource:
        parser.error("--check excludes --resource")
    config = load_config(root=ROOT, target=args.target)
    directory = form_directory(args.target)
    model = MODEL
    if args.import_reference:
        if args.check or args.resource:
            parser.error("--import-reference excludes --check and --resource")
        if model.exists() and not args.force:
            parser.error("form model already exists; --force is required to replace source edits")
        imports = {}
        for target in OVERRIDES:
            data = load_config(root=ROOT, target=target).target_binary.read_bytes()
            omitted = []
            rows = [import_node(root, omitted, root.cls) for _, root, _ in dfm.parse_forms(data)]
            imports[target] = {"reference_sha256": hashlib.sha256(data).hexdigest(),
                               "omitted_binary_properties": omitted, "forms": rows}
        value = merge_models(imports)
        for target in OVERRIDES:
            forms_from_model(value, target=target)
        model.parent.mkdir(parents=True, exist_ok=True)
        model.write_text(json.dumps(value, indent=2) + "\n")
    forms = load_forms(model, target=args.target)
    files = snapshots(forms, target=args.target)
    if args.check:
        stale = [p.name for p, text in files.items() if not p.exists() or p.read_text() != text]
        if stale:
            print("Stale form sources: " + ", ".join(stale) + "; run make forms")
            return 1
        print(f"Form sources current: {len(forms)} asset-free layouts")
    else:
        directory.mkdir(parents=True, exist_ok=True)
        for path, text in files.items():
            path.write_text(text)
        print(f"Rendered {len(forms)} tracked form layouts")
    if args.resource:
        args.resource.parent.mkdir(parents=True, exist_ok=True)
        args.resource.write_bytes(resource(forms, config.target_binary.read_bytes()))
        print(f"Packed {len(forms)} form resources into {args.resource}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
