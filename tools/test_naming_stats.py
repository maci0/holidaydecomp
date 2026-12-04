import json
from pathlib import Path
import select
import subprocess
import sys
import tempfile
import unittest

from naming_stats import category, declarations
from proj_lock import locked


def names(source, english=False):
    return [(kind, name) for _, kind, name in declarations(source, english)]


class NamingStatsTests(unittest.TestCase):
    def test_cli_waits_for_source_generation_lock(self):
        root = Path(__file__).resolve().parent.parent
        scratch = root / '.scratch'
        scratch.mkdir(exist_ok=True)
        process = None
        try:
            with tempfile.TemporaryDirectory(dir=scratch) as temporary:
                output = Path(temporary) / 'census.json'
                with output.open('w') as stdout:
                    with locked(root, quiet=True):
                        process = subprocess.Popen(
                            [sys.executable, str(root / 'tools/naming_stats.py')], cwd=root,
                            stdout=stdout, stderr=subprocess.PIPE, text=True)
                        self.assertTrue(select.select([process.stderr], [], [], 10)[0])
                        self.assertIn('waiting for .scratch/proj.lock', process.stderr.readline())
                        self.assertIsNone(process.poll())
                    _, stderr = process.communicate(timeout=30)
                self.assertEqual(process.returncode, 0, stderr)
                self.assertTrue(json.loads(output.read_text())['input_sha256'])
        finally:
            if process is not None and process.poll() is None:
                process.kill()
                process.communicate()

    def test_inline_declarations_arrays_and_locals(self):
        source = """
            type TRow = array[First..Last] of Word;
              TView = packed record X, Y: Word; Rows: array[0..3] of TRow end;
              TCallback = procedure(var Payload; const Size: Word);
            const Defaults: TView = (X: 1; Y: 2);
            procedure TView.Update(const Left,
              Right: Word; var Destination; Enabled: Boolean);
            var I, J: Integer; Buffer: TRow;
            begin
              I := Left; J := Right;
              Update(Left, Right, Destination, Enabled);
              case I of DefaultRow: J := First end;
            end;
        """
        self.assertEqual(names(source), [
            ('type', 'trow'), ('type', 'tview'), ('field', 'x'), ('field', 'y'),
            ('field', 'rows'), ('type', 'tcallback'), ('parameter', 'payload'),
            ('parameter', 'size'), ('constant', 'defaults'), ('routine', 'update'),
            ('parameter', 'left'), ('parameter', 'right'), ('parameter', 'destination'),
            ('parameter', 'enabled'), ('variable', 'i'), ('variable', 'j'), ('variable', 'buffer'),
        ])

    def test_enum_variant_record_and_sdk_class(self):
        source = """
            type TChoice = (FirstArm, SecondArm);
              TData = record case Choice: TChoice of
                FirstArm: (WordValue: Word);
                SecondArm: (ByteValue: Byte)
              end;
              TForward = class;
              EAlias = class(Exception);
              TWidget = class(TObject)
              private FName: TName;
              published property Values[X, Y: Integer]: Word read GetValue;
                procedure Click(Sender: TObject);
              end;
            var Widget: TWidget;
        """
        self.assertEqual(names(source), [
            ('type', 'tchoice'), ('enum_member', 'firstarm'), ('enum_member', 'secondarm'),
            ('type', 'tdata'), ('field', 'choice'), ('field', 'wordvalue'), ('field', 'bytevalue'),
            ('type', 'tforward'), ('type', 'ealias'), ('type', 'twidget'), ('field', 'fname'),
            ('property', 'values'), ('parameter', 'x'), ('parameter', 'y'),
            ('routine', 'click'), ('parameter', 'sender'), ('variable', 'widget'),
        ])

    def test_conditional_tokens_inside_declarations(self):
        source = """
            {$IFNDEF ENGLISH} {$DEFINE GERMAN} {$ENDIF}
            var Shared: Word;
            procedure FormatName(
              Common, {$IFDEF ENGLISH} EnglishName {$ELSE} GermanName {$ENDIF}: String
              (*$IFDEF GERMAN*); Month: Integer(*$ENDIF*)
            );
        """
        german = set(declarations(source))
        english = set(declarations(source, english=True))
        self.assertEqual({name for _, _, name in german & english}, {'shared', 'formatname', 'common'})
        self.assertEqual({name for _, _, name in german - english}, {'germanname', 'month'})
        self.assertEqual({name for _, _, name in english - german}, {'englishname'})

    def test_comments_literals_keywords_and_assembly(self):
        source = """
            { procedure Fake; }
            (* var Hidden: Integer; *)
            // type Phantom = Word;
            const MessageText = 'Don''t parse {this} (* or this *) {$IFDEF ENGLISH} var FalseName: Word;';
              Mask = $FACE;
            var Known: Integer;
            procedure Run; assembler;
            asm
              DataWord: dw $FFFF
            end;
            procedure RepeatName; forward;
            procedure RepeatName; begin goto Targets; Targets: end;
        """
        self.assertEqual(names(source), [
            ('constant', 'messagetext'), ('constant', 'mask'), ('variable', 'known'),
            ('routine', 'run'), ('routine', 'repeatname'), ('routine', 'repeatname'),
        ])

    def test_placeholders_layout_conventions_and_candidates(self):
        categories = {
            'placeholder': ('Proc6_0000d', 'Far22C6', 'G1330', 'GFACE', 'W1BA', 'D6054',
                            'A0', 'F0', 'F0C', 'FEA1', 'HD92', 'TRec9', 'TRecE16Arr', 'PRecArr9', 'TView32C0',
                            'TItem412F', 'PThing412F', 'Item3460', 'PPointer0D92', 'PInteger1984',
                            'PLongInt0FA2', 'M2C71', 'C138', 'R1654', 'V19A', 'Arr1134', 'Tbl199E',
                            'Pair0060_L0000', 'Set1358', 'Field4', 'FieldE', 'Field10',
                            'Value352', 'Value0C', 'ValueEE', 'ValueA', 'Cost16', 'Percent15', 'N0C'),
            'explicit_unknown_or_layout': ('UnknownLeader', 'UnrecoveredState', 'OpaqueTail',
                                           'Reserved', 'Pad1B', 'Data0000_0040', 'PadBeforeScenario9Text',
                                           'PadData1200_00CA', 'PadItemScenario10'),
            'conventional': ('I', 'j', 'X', 'y', 'X1', 'DX'),
            'descriptive_candidate': ('TRect', 'Draw', 'ProcessMessages', 'PlayerNames', 'TileY',
                                      'Head1', 'Head2', 'Padlock', 'Scenario10Toggle', 'CopyMode16',
                                      'ValueAdded', 'FieldCount', 'CostFactor', 'PercentBase'),
        }
        for expected, spellings in categories.items():
            for spelling in spellings:
                with self.subTest(spelling=spelling):
                    self.assertEqual(category(spelling), expected)


if __name__ == '__main__':
    unittest.main()
