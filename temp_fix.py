from pathlib import Path
p = Path('lib/presentation/pages/edit_profile_screen.dart')
text = p.read_text(encoding='utf-8')
old = "if (phone.isNotEmpty && !RegExp(r'^\\d{10,15}" + "\x00').hasMatch(phone)) {"
# try with literal NUL in the file support
if old in text:
    text = text.replace(old, "if (phone.isNotEmpty && !RegExp(r'^\\d{10,15}$').hasMatch(phone)) {")
else:
    # fallback: re.sub a pattern containing chars between regex end and hasMatch
    import re
    text = re.sub(r"if \(phone\.isNotEmpty && !RegExp\(r'\\d\{10,15\}.*'\).hasMatch\(phone\)\) \{", "if (phone.isNotEmpty && !RegExp(r'^\\d{10,15}$').hasMatch(phone)) {", text)
p.write_text(text, encoding='utf-8')
print('done')
