"""Qualified Pascal owners must survive compatibility wrappers and metadata refresh."""
import json
from pathlib import Path
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch
import gen_rebrew_functions as bindings


def _event(action):
    return {'action': action, 'reason': 'test', 'changed_at': '2026-01-01T00:00:00+00:00',
            'previous': {}, 'replacement': {}, 'counterpart_va': 0}

class QualifiedBindingsTests(unittest.TestCase):

    def setUp(self):
        scratch = bindings.ROOT / '.scratch'
        scratch.mkdir(exist_ok=True)
        self.temp = tempfile.TemporaryDirectory(prefix='qualified-test-', dir=scratch)
        self.addCleanup(self.temp.cleanup)
        root = Path(self.temp.name)
        inventory = root / 'src/main/function_structure.json'
        inventory.parent.mkdir(parents=True)
        self.mouse = 1573937
        self.ctor = 1572866
        self.retired = 1572926
        inventory.write_text(json.dumps([{'va': va, 'size': 7, 'name': f'native_{va:x}'} for va in (self.mouse, self.ctor, self.retired)]))
        self.definitions = [('function TBitmapList.Mouse: Boolean;', 'function TBitmapList.Mouse; begin Result:=True end;', 'native'), ('function Proc24_0431: Boolean;', 'function Proc24_0431; begin Result:=False end;', 'addressless compatibility'), ('constructor TBitmapControl.Initialize;', 'constructor TBitmapControl.Initialize; begin Left:=0 end;', 'native'), ('procedure Proc24_003E;', 'procedure Proc24_003E; begin end;', 'retired wrapper')]
        fake = SimpleNamespace(ORIGINAL=root / 'missing.exe', generated_units=lambda: [(24, 'UIBASE', (), 'test')], _RECOVERED_FREE_BODIES={24: self.definitions}, _RECOVERED_METHOD_BODIES={}, _RECOVERED_METHOD_LOCALS={})
        self.state = {('MAIN', self.mouse): {'file': 'src/main/UIBASE.PAS', 'name': 'Proc24_0431', 'symbol': 'TBitmapList.Mouse'}, ('MAIN', self.ctor): {'file': 'src/main/UIBASE.PAS', 'name': 'Initialize', 'symbol': 'TBitmapControl.Initialize'}, ('MAIN', self.retired): {'name': 'Proc24_003E', 'binding_history': [_event('retire')]}}
        for p in (patch.object(bindings, 'ROOT', root), patch.object(bindings, 'gen_tree', fake), patch.object(bindings, 'load_metadata', return_value=self.state)):
            p.start()
            self.addCleanup(p.stop)

    def test_reviewed_owner_wins_over_legacy_free_wrapper(self):
        rows = {r['va']: r for r in bindings.rows()}
        self.assertEqual(rows[self.mouse]['identity']['symbol'], 'TBitmapList.Mouse')
        self.assertEqual(rows[self.mouse]['identity']['name'], 'Proc24_0431')
        self.assertEqual(rows[self.ctor]['identity']['symbol'], 'TBitmapControl.Initialize')
        self.assertEqual(rows[self.ctor]['identity']['name'], 'Initialize')
        self.assertNotIn('symbol', rows[self.retired]['identity'])
        self.state['MAIN', self.mouse]['binding_history'] = [_event('rebind')]
        self.assertEqual(next((r for r in bindings.rows() if r['va'] == self.mouse))['identity']['symbol'], 'TBitmapList.Mouse')

    def test_native_suffix_discovers_unclaimed_qualified_constructor(self):
        declaration, body, note = self.definitions[2]
        self.definitions[2] = (declaration.replace('Initialize', 'Proc24_0002'),
                               body.replace('Initialize', 'Proc24_0002'), note)
        self.state.pop(('MAIN', self.ctor))
        row = next((r for r in bindings.rows() if r['va'] == self.ctor))
        self.assertEqual(row['identity']['symbol'], 'TBitmapControl.Proc24_0002')
        self.assertEqual(row['identity']['name'], 'Proc24_0002')

    def test_empty_destructor_has_implicit_compiler_body(self):
        self.assertEqual(bindings.body_state("destructor TBitmapControl.Destroy; begin end;"), "candidate")
        self.assertEqual(bindings.body_state("procedure TBitmapControl.Notify; begin end;"), "empty stub")

    def test_duplicate_qualified_owner_is_rejected(self):
        self.definitions.append(self.definitions[0])
        with self.assertRaisesRegex(ValueError, 'duplicate Pascal definition: TBitmapList.Mouse'):
            bindings.rows()
if __name__ == '__main__':
    unittest.main()
