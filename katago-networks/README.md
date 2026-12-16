# katago-networks

Neural networks for KataGo, by David J Wu ("lightvector") and the KataGo training runs. The
version of a network is in its file name.

## Files

### kata1-b10c128-s1141046784-d204142634.txt.gz

- Use: small and fast
- Original page: <https://katagotraining.org/networks/>
- Original address:
  <https://media.katagotraining.org/uploaded/networks/models/kata1/kata1-b10c128-s1141046784-d204142634.txt.gz>
- Licence: [CC0 1.0](LICENSES.txt), as a network of the older "g170" run
- Size: 14466254 bytes
- SHA-256: `3d8a24697ba25fe4da39af4c2b6bd405907b0ad8295322f5a550fa2d8fe4a2f4`, the same
  as in the [site's record](https://katagotraining.org/api/networks/kata1-b10c128-s1141046784-d204142634/)
- Our release: `katago-networks-2026-12-16`

### kata1-b18c384nbt-s9996604416-d4316597426.bin.gz

- Use: strong play and analysis
- Original page: <https://katagotraining.org/networks/>
- Original address:
  <https://media.katagotraining.org/uploaded/networks/models/kata1/kata1-b18c384nbt-s9996604416-d4316597426.bin.gz>
- Licence: [KataGo Neural Network License](LICENSES.txt)
- Size: 97898094 bytes
- SHA-256: `9d7a6afed8ff5b74894727e156f04f0cd36060a24824892008fbb6e0cba51f1d`, the same
  as in the [site's record](https://katagotraining.org/api/networks/kata1-b18c384nbt-s9996604416-d4316597426/)
- Our release: `katago-networks-2026-12-16`

### b18c384nbt-humanv0.bin.gz

- Use: the moves a person of a given rank would play
- Original page: <https://katagotraining.org/extra_networks/>
- Original address:
  <https://media.katagotraining.org/uploaded/networks/models_extra/b18c384nbt-humanv0.bin.gz>
- Licence: [KataGo Neural Network License](LICENSES.txt)
- Size: 99066230 bytes
- SHA-256: `637746e44f0efe00ad1245a50aa9bbf0716efe364c43965ead97bd6835d84ab5`, the same
  as the author's second copy, on [KataGo v1.15.0](https://github.com/lightvector/KataGo/releases/tag/v1.15.0);
  no hash is published
- Our release: `katago-networks-2026-12-16`

## Where to look

The original page of each network above. A newer network is not a better one for every use: it may be
several times larger, or need a newer KataGo.

The [licence page](https://katagotraining.org/network_license/) says which licence each network has.
Two kinds have their own: those of the "g170" run (CC0) and the "zhizi" ones. Those by outside
contributors may have no stated terms; such a network stays out.

A new release holds only the new networks; the others stay in the release named with them.

Last looked: 2026-12-16. There are newer and larger networks; the apps were tested with these three.
