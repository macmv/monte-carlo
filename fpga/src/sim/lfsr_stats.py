import sys

values = []

for line in sys.stdin:
    if line.startswith("VCD") or line.startswith("sim"):
        continue

    values.append(int(line.strip(), 16))

print(values)
