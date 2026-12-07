# M6 T30 closure audit

The preceding README Td closed at 0d4ee28. The owner admitted T30 to audit scripts across all nine maintained DOS versions.

## Script dispositions

The frozen universe contains 78 CMD/BAT scripts. The [per-file ledger](../etc/T30-script-audit.tsv) records the path, role, disposition and before/after hashes.

| Disposition | Scripts |
| --- | ---: |
| Deleted | 5 |
| Modified | 6 |
| Retained byte-identical | 67 |
| Remaining | 73 |

Four deleted CMD files duplicated the private-desktop launch around registry regression BAT files. Their launch instructions are [shared](../../../../v7.10.1111/extras/tests/README.md); the probe BAT files, extractors and fixtures remain. The fifth deletion is Me cfglinkraw.bat, whose only caller belonged to the retired 2222 baseline experiment.

The Me IO helper now stages the source, builds the native objects, links, packs, compares and publishes the two Me IO files. The retired baseline decode/re-encode path and component-only modes were removed. Six production scripts changed. Seven tool manifests and three frozen-manifest consumers resolve the moved tool directory at O:/repos.external/ms-dos-archaeology. All 224 manifest records passed their existing tool hashes.

## Verification

All 73 retained scripts were reviewed for roles and calls. Label references resolve. No alternate language runtime invocation was found. File extension scans included hidden and ignored build directories and found zero Python, PowerShell, JavaScript, TypeScript, shell, Perl, Ruby or VBScript files. The tracked textual file scan found no script shebang under another extension. No migration or JavaScript fallback was needed.

All nine versions were rebuilt. Windows Me uses two build commands. Every command returned zero, retained a PASS result, and performed the target comparisons before publication.

| Build | Ignored stage | Result |
| --- | --- | --- |
| v5.0 | `cmd-7368-16022` | PASS |
| v6.2 | `cmd-7152-27524` | PASS |
| v6.21 | `cmd-7410-24680` | PASS |
| v6.22 | `cmd-7453-569` | PASS |
| v7.00.950 | `cmd-7678-21313` | PASS |
| v7.10.1111 | `cmd-7678-21313` | PASS |
| v7.10.1998 | `cmd-7678-21313` | PASS |
| v7.10.2222 | `cmd-7978-27126` | PASS |
| v8.00.3000 | `cmd-7982-5107` | PASS |
| v8-io | `io-7155-5504` | PASS |

The published files were independently compared with the frozen targets after the builds. All 27 compare exactly.

| Version | File | Bytes | SHA-256 |
| --- | --- | ---: | --- |
| v5.0 | IO.SYS | 33430 | `dd0915ed366b3f640284df4be30ed35f413dfd5b6966c1f25eee9598a5bf53e0` |
| v5.0 | MSDOS.SYS | 37394 | `4e41ca4e5893d4cf293f81ad01adbdbd12f7039534f59148214a9cca309529a2` |
| v5.0 | COMMAND.COM | 47845 | `74ad25067e7d9f5c3a0ac2f2967347defb0ffef9e6ed60b60e6499f0b1a8cc89` |
| v6.2 | IO.SYS | 40566 | `a96905f6a7358dbddafbe1128e49e9996e7d416e007801b007573c1f0acf9bbf` |
| v6.2 | MSDOS.SYS | 38138 | `1ff320e7fdb3de707370e18d48d52b724b6f40f86ae7b70469bb130d754a904f` |
| v6.2 | COMMAND.COM | 54619 | `9b1d77119ac6fe4f949f574db1445b2848683c3a5aaa2bb09f52d0b538df3541` |
| v6.21 | IO.SYS | 40566 | `a96905f6a7358dbddafbe1128e49e9996e7d416e007801b007573c1f0acf9bbf` |
| v6.21 | MSDOS.SYS | 38138 | `1ff320e7fdb3de707370e18d48d52b724b6f40f86ae7b70469bb130d754a904f` |
| v6.21 | COMMAND.COM | 54619 | `d8a0777930d8ded8a3e8bca732f32360c3bd6896394d5f938b1a0d85287d11dd` |
| v6.22 | IO.SYS | 40774 | `e443d6fb7303cd341d59a260262ae2aa20029a54d8e8daac83c1d4efa9042d75` |
| v6.22 | MSDOS.SYS | 38138 | `6db133420bf04ddbafe310a720fab934db3e7dc9f5a53fc6692d5a01cbbc0d4e` |
| v6.22 | COMMAND.COM | 54645 | `65fa71b0a34e91feffc31297fb5e24d40767c72fb513e46aaac721bda7836110` |
| v7.00.950 | IO.SYS | 223148 | `477eb53a2b3b81cefe58bcad409c682044e4ee4bf35dad678f80e1c5afbf35a5` |
| v7.00.950 | MSDOS.SYS | 6 | `d28c3a421236bb61081f706193f51f32b9f8b957598d94b6b3b143ae52b1ea03` |
| v7.00.950 | COMMAND.COM | 92870 | `a74c700063cd6b1c91523952bfc80e9393c125d39ada0164d48b5098089fcef3` |
| v7.10.1111 | IO.SYS | 214836 | `1a6ca94a7f3e5012e1bdcf696f5b48f644a7b64ab74b0a6693f971cff8769730` |
| v7.10.1111 | MSDOS.SYS | 9 | `472fb39f336892336c6f34a0929d8c77dde16a98324ee9aff2118bab36a65852` |
| v7.10.1111 | COMMAND.COM | 93812 | `b4ba73da07374d504c426098566f4fc559580c84ae2465a827de57df4e23fddd` |
| v7.10.1998 | IO.SYS | 222390 | `1c4b40d1743e3149d414fc8ee0ddf098686b74bda8f6fd2bf14b0def489b458a` |
| v7.10.1998 | MSDOS.SYS | 4 | `6f79be296fea04639aeb6c1d62657e4c9ee87ebfaf433548a23e2e022d9739f0` |
| v7.10.1998 | COMMAND.COM | 93880 | `48485a9b5d1e736edc46b896de6726160811aeee02d50e5a4df3c2a1c5a69bd7` |
| v7.10.2222 | IO.SYS | 222390 | `2db8f238742c374f264ead1c44f87d69af42c24688a3a80f7d9657bc952d5d20` |
| v7.10.2222 | MSDOS.SYS | 4 | `6f79be296fea04639aeb6c1d62657e4c9ee87ebfaf433548a23e2e022d9739f0` |
| v7.10.2222 | COMMAND.COM | 93890 | `c3b5899620d6c58b90727b640bb7bb6a723f6013629c9459c241e9dc9e7ff20b` |
| v8.00.3000 | IO.SYS | 116736 | `e587b10cb2239ce76675a79b7ee25daf44435a0feff2bd51fc962d865eb959b3` |
| v8.00.3000 | MSDOS.SYS | 4 | `6f79be296fea04639aeb6c1d62657e4c9ee87ebfaf433548a23e2e022d9739f0` |
| v8.00.3000 | COMMAND.COM | 93040 | `1a098dd8a6b8d2bc288e199ad73da46a4cea1e23e5d2882691f277dd4abe0ece` |

## Completion

P1 is 35f2696, pushed to main. P2 records the full verification and current build instructions. All 78 dispositions are implemented. All nine releases pass their original byte gates. T30 S1 and T30 are closed.
