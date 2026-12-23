import csv
import random
import subprocess

h = [-3, 5, 29, 64, 64, 29, 5, -3]
delay = 4


def expected_output(en, x):
    taken = []
    y = []
    for i in range(len(x)):
        if en[i] == 1:
            taken.append(x[i])
        total = 0
        for k in range(8):
            n = len(taken) - 1 - delay - k
            if n >= 0:
                total = total + h[k] * taken[n]
        y.append(total)
    return y


def run_test(name, en, x):
    en = en + [1] * 12
    x = x + [0] * 12

    f = open("samples.txt", "w")
    for i in range(len(x)):
        f.write(str(en[i]) + " " + str(x[i]) + "\n")
    f.close()

    subprocess.run(["vvp", "firtest_file.vvp"], check=True, capture_output=True)

    f = open("output.txt")
    out = f.read().split()
    f.close()

    y = expected_output(en, x)
    errors = abs(len(y) - len(out))
    for i in range(min(len(y), len(out))):
        if out[i] != str(y[i]):
            if errors == 0:
                print("first error in", name, "at clock", i, "expected", y[i], "got", out[i])
            errors = errors + 1

    if errors == 0:
        result = "PASS"
    else:
        result = "FAIL"
    print(name, result, "errors:", errors)
    return [name, len(x), errors, result]


subprocess.run(["iverilog", "-o", "firtest_file.vvp", "fir8_v2.v", "fir8_v2_file_tb.v"], check=True)

random.seed(1)
results = []

results.append(run_test("impulse", [1], [1]))

x = []
for i in range(1000):
    x.append(random.randint(-128, 127))
results.append(run_test("random", [1] * 1000, x))

biggest = [-128, 127, 127, 127, 127, 127, 127, -128]
smallest = [127, -128, -128, -128, -128, -128, -128, 127]
x = [127] * 16 + [-128] * 16 + biggest + smallest
results.append(run_test("full_scale", [1] * len(x), x))

en = []
x = []
for i in range(1000):
    en.append(random.choice([1, 1, 0]))
    x.append(random.randint(-128, 127))
results.append(run_test("en_low", en, x))

f = open("results.csv", "w", newline="")
writer = csv.writer(f)
writer.writerow(["test", "clocks", "errors", "result"])
writer.writerows(results)
f.close()
