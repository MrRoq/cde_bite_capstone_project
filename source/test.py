import os

folder = os.getcwd()
files = os.listdir()
print(files)
path = os.path.join(folder, "data", "sales.csv")
print(path)