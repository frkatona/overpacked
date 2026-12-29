"""python tools/traps.py   Looks for two ways GDScript misreads a line without saying so: an elif or else that belongs to a one-line if before it, and a one-line lambda that swallows the rest of its line."""
import re, glob, os
bad = 0; os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
for f in sorted(glob.glob('scripts/*.gd') + glob.glob('tools/*.gd')):
    L = open(f, encoding='utf8').read().split('\n')
    for i, l in enumerate(L[:-1]):
        s = re.sub(r'"(\\.|[^"\\])*"', '""', l).split('#')[0]; t = s.lstrip('\t'); d = len(s) - len(t); n = L[i + 1]; m = n.lstrip('\t'); dn = len(n) - len(m)
        if dn == d and re.match(r'(elif|else)\b', m) and re.match(r'(if|elif|else|for|while)\b', t) and re.search(r'[:;] *if .*?:', ':' + t.split(':', 1)[1] if ':' in t else '') and not t.rstrip().endswith(':'): bad += 1; print('TRAP %s:%d the %s below belongs to the inner line: %s' % (f, i + 2, m.split()[0].rstrip(':'), t[:90]))
        q = re.search(r'(= |\()func\([^)]*\)( -> \w+)?: (.*)$', s)
        if q and q.group(1) == '= ' and ';' in q.group(3) and '{' not in s[:q.start()]: print('LOOK %s:%d a lambda takes the rest of its line: %s' % (f, i + 1, t[:110]))
print('TRAPS', 'none' if not bad else bad)
