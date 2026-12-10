"""Regression tests for the distinction between preparing and detecting a mutation."""
import os
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import Mock

import z3
from controls import check_mutation
from proof_runtime import ContractMismatch, require_unsat


class MutationTest(unittest.TestCase):
    ir = "define i32 @sample() {\n  ret i32 1\n}\n"
    before = "ret i32 1"
    after = "ret i32 2"

    def test_missing_duplicate_or_ineffective_edit(self):
        for before, after in (("absent", self.after), ("i32", "i64"), (self.before, self.before)):
            with self.subTest(before=before, after=after):
                verify = Mock()
                with self.assertRaisesRegex(ValueError, "one effective edit"):
                    check_mutation(self.ir, "sample", before, after, verify)
                verify.assert_not_called()

    def test_invalid_baseline(self):
        verify = Mock(side_effect=ContractMismatch("baseline failed"))
        with self.assertRaisesRegex(ContractMismatch, "baseline failed"):
            check_mutation(self.ir, "sample", self.before, self.after, verify)
        verify.assert_called_once_with(self.ir)

    def test_accepted_mutant(self):
        with self.assertRaisesRegex(ValueError, "verifier accepted"):
            check_mutation(self.ir, "sample", self.before, self.after, lambda ir: None)

    def test_verifier_error_is_not_detection(self):
        for error in (ValueError("malformed IR"), AssertionError("invalid checker state")):
            with self.subTest(error=error):
                with self.assertRaises(type(error)):
                    check_mutation(self.ir, "sample", self.before, self.after, Mock(side_effect=[None, error]))

    def test_unknown_solver_result_is_not_a_counterexample(self):
        solver = Mock()
        solver.check.return_value = z3.unknown
        solver.reason_unknown.return_value = "timeout"
        with self.assertRaisesRegex(RuntimeError, "timeout"):
            require_unsat(solver, "mutant")

    def test_rejected_mutant(self):
        verify = Mock(side_effect=[None, ContractMismatch("unexpected return value")])
        result = check_mutation(self.ir, "sample", self.before, self.after, verify)
        self.assertEqual([call.args[0] for call in verify.call_args_list],
                         [self.ir, self.ir.replace(self.before, self.after)])
        self.assertNotEqual(result['original_function_sha256'], result['mutated_function_sha256'])
        self.assertEqual(result['rejection'], 'ContractMismatch')

    def test_standalone_checks_require_assertions(self):
        script = Path(__file__).with_name('examples.py')
        for flags, env in [(['-O'], {}), (['-OO'], {}), ([], {'PYTHONOPTIMIZE': '1'})]:
            with self.subTest(flags=flags, env=env):
                run = subprocess.run([sys.executable, *flags, script, '--help'], env=os.environ | env,
                                     capture_output=True, text=True)
                self.assertNotEqual(run.returncode, 0)
                self.assertIn('require Python assertions', run.stderr)


if __name__ == '__main__':
    unittest.main()
