"""Shared failure modes for the Marshal proof checks."""
if not __debug__:
    raise SystemExit("The proof checks require Python assertions. Disable -O, -OO and PYTHONOPTIMIZE.")


class ContractMismatch(ValueError):
    """The observed IR or a solver counterexample contradicts the contract."""


def require_unsat(solver, label):
    import z3

    status = solver.check()
    if status == z3.sat:
        raise ContractMismatch((label, str(status), str(solver.model())))
    if status != z3.unsat:
        raise RuntimeError((label, str(status), solver.reason_unknown()))
