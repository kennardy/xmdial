#!/usr/bin/env python3
"""Проверка каталогов переводов и литералов в Swift без зависимости от Xcode."""
import pathlib, json, re, subprocess, sys
root = pathlib.Path('Sources/Resources')
def parse(path):
    subprocess.run(['plutil','-lint',str(path)],check=True)
    records = {}
    for i,line in enumerate(path.read_text().splitlines(),1):
        if not line.strip() or line.startswith('//'): continue
        match = re.fullmatch(r'("(?:[^"\\]|\\.)*") = ("(?:[^"\\]|\\.)*");',line)
        if not match: sys.exit(f'{path}:{i} неверный формат')
        key, value = map(json.loads,match.groups())
        if key in records or not value.strip(): sys.exit(f'{path}:{i} дубль или пустая строка')
        records[key] = value
    return records
for name in ['Localizable.strings','InfoPlist.strings']:
    base = parse(root/'en.lproj'/name)
    if not (root/'ru.lproj'/name).is_file():sys.exit('Нет русского перевода')
    for folder in root.glob('*.lproj'):
        strings = parse(folder/name)
        if base.keys() != strings.keys():sys.exit(f'{folder}: {base.keys() ^ strings.keys()}')
        for k,v in strings.items():
            tokens = lambda x: sorted(re.findall(r'\{[0-9]+\}',x))
            if tokens(v) != tokens(base[k]):sys.exit(f'{folder}: {k}')
    if name.startswith('Localizable'):
        used = set()
        for p in pathlib.Path('Sources').rglob('*.swift'):
            for line in p.read_text().splitlines():
                if line.strip().startswith('//'):continue
                if re.search(r'"[^"]*[а-яА-ЯёЁ]',line):sys.exit(f'Строка вне каталога {p}: {line}')
                used.update(json.loads(x) for x in re.findall(r'\b[LK]\(("(?:[^"\\]|\\.)*")',line))
                if re.match(r'enum (Mode|ListeningMode|AppPage):',line):continue
        if used-base.keys():sys.exit(f'Пропущенные ключи: {used-base.keys()}')
        print('Сверены строки:',len(base))
