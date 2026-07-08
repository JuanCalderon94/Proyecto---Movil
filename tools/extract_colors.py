from PIL import Image
import sys
from collections import Counter

path = sys.argv[1] if len(sys.argv) > 1 else 'assets/img/image.png'
try:
    img = Image.open(path).convert('RGBA')
except Exception as e:
    print({'error': str(e)})
    sys.exit(1)

# resize for speed
img = img.resize((120, 120))

pixels = list(img.getdata())
# ignore fully transparent
pixels = [p for p in pixels if p[3] > 40]

# convert to hex
def rgb_to_hex(r,g,b):
    return '#{0:02X}{1:02X}{2:02X}'.format(r,g,b)

# reduce colors by quantizing
img_small = img.convert('P', palette=Image.ADAPTIVE, colors=8).convert('RGBA')
colors = list(img_small.getdata())
colors = [c for c in colors if c[3] > 40]

cnt = Counter(colors)
most = cnt.most_common(6)

result = [rgb_to_hex(r,g,b) for (r,g,b,a),_ in most]
import json
print(json.dumps({'colors': result}))
