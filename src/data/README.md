# Initial-data source

These Pascal includes define initial values, typed control tables and absolute
views in their existing owning units. They are build source, not compiled output.
`tools/prepare_build_inputs.py` stages them beside the Pascal units; edit these
canonical files rather than the ignored staging copies.

`icon.json` describes the 32 by 32, sixteen-color icon as palette entries,
color-index scanlines and a transparency mask. The build encodes the icon and
its Win16 resource records using the form model. No original EXE is read.

Original executables, extracted compatibility units, raw research dumps,
compiler files and compiled resources remain outside this source directory.
The optional reference-based generators are analysis tools, not prerequisites
for compiling the committed source.
