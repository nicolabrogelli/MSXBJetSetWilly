with open("DATA.BIN", "rb") as f:
    data_bin = f.read()

# Vecchia is guardian 34
r = 385 + 34 * 4
mcol = data_bin[r] + data_bin[r+1] * 256
print(f"Vecchia guardian 34 mcol={mcol}")
if mcol < 7168:
    print(f"In Bank 4, offset {mcol}")
else:
    print(f"In Bank 5, offset {mcol - 7168}")
