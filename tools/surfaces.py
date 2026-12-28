"""Generate seamless fur fibres and tangent-space normals from a seeded height field."""

import numpy as np
from PIL import Image

rng = np.random.default_rng(413)
a = rng.normal(size=(192, 192))
fibres = sum(np.roll(a, j, 0) for j in range(8)) / 8
detail = np.clip(226 + fibres * 67, 0, 255)
Image.fromarray(detail.astype("uint8")).save("assets/fibres.png")
n = np.stack(
    [
        (np.roll(fibres, 1, 1) - fibres) * 0.42,
        (np.roll(fibres, 1, 0) - fibres) * 0.42,
        np.ones_like(fibres),
    ],
    axis=-1,
)
n /= np.linalg.norm(n, axis=-1, keepdims=True)
Image.fromarray(((n + 1) * 127.5).astype("uint8")).save("assets/fur_normal.png")
roughness = np.clip(201 + fibres * 58, 95, 254)
Image.fromarray(roughness.astype("uint8")).save("assets/coat_roughness.png")
