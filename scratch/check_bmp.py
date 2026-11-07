import os
from PIL import Image

im = Image.open("documentation/errori/errore.bmp")
print(f"Format: {im.format}, Size: {im.size}, Mode: {im.mode}")
im.save("scratch/errore.png")
print("Saved scratch/errore.png")
