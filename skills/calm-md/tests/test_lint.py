def test_two_blank_lines_above_a_heading_are_no_issue(tmp_path, calm_md):
    doc = tmp_path / "doc.md"
    doc.write_bytes(b"# Doc\n\nText.\n\n\n## Chapter\n\nMore.\n")
    exit_code, answer = calm_md("toc", doc)
    assert exit_code == 0
    assert "## Chapter" in answer


def test_a_heading_without_a_blank_line_above_keeps_its_issue(tmp_path, calm_md):
    doc = tmp_path / "doc.md"
    doc.write_bytes(b"# Doc\n\nText.\n## Chapter\n\nMore.\n")
    exit_code, answer = calm_md("toc", doc)
    assert exit_code == 1
    assert "MD022" in answer and "Actual: 0; Above" in answer


def test_two_blank_lines_below_a_heading_keep_their_issue(tmp_path, calm_md):
    doc = tmp_path / "doc.md"
    doc.write_bytes(b"# Doc\n\n\nText.\n")
    exit_code, answer = calm_md("toc", doc)
    assert exit_code == 1
    assert "MD022" in answer and "Actual: 2; Below" in answer
