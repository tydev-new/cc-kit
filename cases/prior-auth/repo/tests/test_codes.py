from priorauth.codes import cpt, icd10, npi


def test_icd10_dotted_ok():
    assert icd10.is_valid("M54.16")
    assert icd10.is_valid("E11.9")


def test_icd10_rejects_garbage():
    assert not icd10.is_valid("")
    assert not icd10.is_valid("hello")


def test_cpt_and_hcpcs():
    assert cpt.is_valid("72148")
    assert cpt.is_valid("J0585")
    assert not cpt.is_valid("7214")


def test_npi_luhn():
    assert npi.luhn_ok("1234567893")
    assert not npi.luhn_ok("1234567890")
