import unittest

import reformat_templates

TEMPLATE = '(\n "procedure P;",\n r"""procedure P;\nbegin X:=1;Y:={ keep }2;end;""",\n "note",\n)\n'


class TestReformatTemplates(unittest.TestCase):
    def test_layout_only_change_becomes_a_replacement(self):
        new = "procedure P;\nbegin\n  X := 1;\n  Y := { keep } 2;\nend;"
        patch = reformat_templates.replacement(TEMPLATE, new)
        self.assertEqual(patch, {"anchor": "procedure P;\nbegin X:=1;Y:={ keep }2;end;", "replacement": new})

    def test_changed_literal_is_refused(self):
        with self.assertRaisesRegex(ValueError, r"token 6 differs"):
            reformat_templates.replacement(TEMPLATE, "procedure P;\nbegin\n  X := 2;\n  Y := { keep } 2;\nend;")

    def test_changed_directive_is_refused(self):
        with self.assertRaisesRegex(ValueError, "differs"):
            reformat_templates.replacement(TEMPLATE, "procedure P;\nbegin X:=1;Y:={ kept }2;end;")

    def test_string_spacing_is_a_token_change(self):
        template = TEMPLATE.replace("X:=1", "X:='a b'")
        with self.assertRaisesRegex(ValueError, "differs"):
            reformat_templates.replacement(template, "procedure P;\nbegin X:='a  b';Y:={ keep }2;end;")

    def test_unknown_header_is_refused(self):
        with self.assertRaisesRegex(ValueError, "occurs 0 times"):
            reformat_templates.replacement(TEMPLATE, "procedure Q;\nbegin end;")

    def test_tokens_split_symbols_and_numbers(self):
        self.assertEqual(reformat_templates.tokens("A[1..$1F]:=#0#2+'it''s'"),
                         ["A", "[", "1", "..", "$1F", "]", ":=", "#0", "#2", "+", "'it''s'"])


if __name__ == "__main__":
    unittest.main()
