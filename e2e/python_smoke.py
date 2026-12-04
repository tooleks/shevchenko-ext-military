"""Checks the Python example from the README.

Usage: python e2e/python_smoke.py <path to military-extension.mjs>

shevchenko_wasm.py and shevchenko.wasm must be importable (on PYTHONPATH or in the current directory).
"""

import sys

from shevchenko_wasm import in_genitive, load_extension

extension_path = sys.argv[1] if len(sys.argv) > 1 else "military-extension.mjs"

field_names = load_extension(extension_path)
assert list(field_names) == ["military_rank", "military_appointment"], field_names

output = in_genitive(
    gender="masculine",
    military_appointment="помічник гранатометника",
    military_rank="солдат",
    family_name="Шевченко",
    given_name="Тарас",
    patronymic_name="Григорович",
)

print(output.given_name, output.patronymic_name, output.family_name)
print(output.extra_fields)

assert (output.given_name, output.patronymic_name, output.family_name) == (
    "Тараса",
    "Григоровича",
    "Шевченка",
), output
assert output.extra_fields == {
    "military_rank": "солдата",
    "military_appointment": "помічника гранатометника",
}, output.extra_fields

print("Python example: OK")
