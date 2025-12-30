data = open("calc.bin", "rb").read()

with open("program.hex", "w") as f:
    for b in data:
        f.write("%02X\n" % b)
