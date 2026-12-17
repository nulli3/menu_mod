# Game code the native library depends on

Written by `native\signatures.py` from the installed game. Do not edit it: run the script again.

| | |
|---|---|
| Game build | 3.0.88.65183 |
| `Cyberpunk2077.exe` | linked on 2026-11-30 (time stamp `6B0DCF48`), 87607760 bytes |
| Address list | linker map of `6b0dcf48 (Mon Nov 30 20:32:24 2026)` |

The library finds this code by RED4ext address hashes, which RED4ext resolves through the address list that ships with the game (`bin\x64\cyberpunk2077_addresses.json`). This document records what the hashes lead to in the build above: after a game update, the code of a function can be compared with what is here, and a function whose hash is gone can be found again by its signature.

- **RVA** is the offset from the address the executable is loaded at. `0001:0097c1fc` in the address list is that many bytes into the first section: RVA `0x1000 + 0x97c1fc`.
- **Signature** is the code's bytes with `??` in place of what a new build is likely to change: 32-bit displacements (addresses relative to the instruction, offsets of fields and of stack variables), the targets of near calls and jumps, and 64-bit addresses. One-byte displacements, short jumps and constants are kept. A signature is the shortest run of whole instructions which is in the code of this build exactly once and has at least 16 fixed bytes.
- In the listings, the comment of a call or a jump out of the function tells what is at its target, and the comment of an operand relative to the instruction tells its section and RVA: `hash N` is a hash of the address list, a `k...Hash` name is one of the library's own constants.
- After a game update, `python native\signatures.py --check <this file>` looks every signature up in the installed game and tells whether each hash still leads to the same code.

| Constant | Hash | RVA | Size | Signature |
|---|---|---|---|---|
| [kIsProxyThereHash](#kisproxytherehash) | 3901166127 | `0x6A3BD0` | 134 bytes | 18 bytes |
| [kGetProxyHash](#kgetproxyhash) | 1570510966 | `0x6B3E80` | 93 bytes | 17 bytes |
| [kTakeProxyHash](#ktakeproxyhash) | 4224462602 | `0x6A3B20` | 172 bytes | 21 bytes |
| [kDropProxyHash](#kdropproxyhash) | 2816742918 | `0x2A20E0` | 91 bytes | 18 bytes |
| [kFreeProxyHash](#kfreeproxyhash) | 2704938429 | `0x65B150` | 139 bytes | none |
| [kOpenProxyHash](#kopenproxyhash) | 1210388152 | `0x69F560` | 343 bytes | 19 bytes |
| [kCommitProxyHash](#kcommitproxyhash) | 1157372833 | `0x6B3EE0` | 119 bytes | 17 bytes |
| [kSetProxyStateHash](#ksetproxystatehash) | 1403400784 | `0x69ECD0` | 237 bytes | 18 bytes |
| [kSetPlacedTransformHash](#ksetplacedtransformhash) | 1828854026 | `0x180F7B0` | 256 bytes | 29 bytes |
| [kEnableVehiclePhysicsHash](#kenablevehiclephysicshash) | 2793083181 | `0x261DEC0` | 93 bytes | 28 bytes |
| [kLeaveTrafficHash](#kleavetraffichash) | 2725384453 | `0x263B9A0` | 100 bytes | 26 bytes |
| [kToggleVehiclePhysicsHash](#ktogglevehiclephysicshash) | 2592348558 | `0x261DF20` | 560 bytes | 17 bytes |
| [kRotateCameraHash](#krotatecamerahash) | 2531201123 | `0x20EF960` | 2218 bytes | 21 bytes |
| [kUpdateLookHash](#kupdatelookhash) | 4250476093 | `0x36BD060` | 3326 bytes | 22 bytes |
| [kSetWeatherHash](#ksetweatherhash) | 2334794340 | `0x17575F0` | 800 bytes | 20 bytes |
| [kWeatherTickHash](#kweathertickhash) | 3840414342 | `0x1756670` | 636 bytes | 25 bytes |
| [kKeepTimeHash](#kkeeptimehash) | 989664331 | `0xEA6BB0` | 221 bytes | 23 bytes |
| [kTimeUpdateHash](#ktimeupdatehash) | 4103279179 | `0x1F90C40` | 2291 bytes | 20 bytes |
| [kFillEnvironmentHash](#kfillenvironmenthash) | 4266402138 | `0xEA6A50` | 340 bytes | 17 bytes |
| [kEnvironmentVtableHash](#kenvironmentvtablehash) | 705695411 | `0x456A988` | table | 25 bytes, in the function at 0xEA6290 |
| [kWeatherVtableHash](#kweathervtablehash) | 112137041 | `0x4693BA0` | table | 25 bytes, in the function at 0x17562E0 |
| [kTimeSystemVtableHash](#ktimesystemvtablehash) | 1763051579 | `0x4784338` | table | 23 bytes, in the function at 0x1F8F2E0 |

## Functions

### kIsProxyThereHash

`bool (manager, id)`: tells whether the physics proxy manager has a proxy with this id.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:47` |
| Hash | 3901166127 |
| Secondary hash | `dfbf81dd19ea78920c1375a7238dd899c84a0cc510252512c5d0617683af9d2a` |
| Address list | `0001:006a2bd0` |
| RVA | `0x6A3BD0` (`0x1406A3BD0` at the preferred base) |
| Size | 134 bytes, 38 instructions |

Signature, at the function's start + 0x0:

```
48 89 74 24 10 57 48 83 EC 20 8B FA 48 8B F1 83 FA FF
```

```asm
006A3BD0  48 89 74 24 10                   mov     qword ptr [rsp + 0x10], rsi
006A3BD5  57                               push    rdi
006A3BD6  48 83 EC 20                      sub     rsp, 0x20
006A3BDA  8B FA                            mov     edi, edx
006A3BDC  48 8B F1                         mov     rsi, rcx
006A3BDF  83 FA FF                         cmp     edx, -1
006A3BE2  74 65                            je      0x6a3c49
006A3BE4  B8 FF FF 00 00                   mov     eax, 0xffff
006A3BE9  66 3B F8                         cmp     di, ax
006A3BEC  73 5B                            jae     0x6a3c49
006A3BEE  0F B7 D7                         movzx   edx, di
006A3BF1  8B C7                            mov     eax, edi
006A3BF3  C1 E8 10                         shr     eax, 0x10
006A3BF6  66 3B 84 51 10 20 10 00          cmp     ax, word ptr [rcx + rdx*2 + 0x102010]
006A3BFE  75 49                            jne     0x6a3c49
006A3C00  48 81 C1 54 20 2E 00             add     rcx, 0x2e2054
006A3C07  48 89 5C 24 30                   mov     qword ptr [rsp + 0x30], rbx
006A3C0C  E8 2F 7C 0F 03                   call    0x379b840                                 ; hash 1301483273
006A3C11  0F B7 CF                         movzx   ecx, di
006A3C14  8B C1                            mov     eax, ecx
006A3C16  8B D1                            mov     edx, ecx
006A3C18  48 C1 E8 05                      shr     rax, 5
006A3C1C  83 E2 1F                         and     edx, 0x1f
006A3C1F  B9 FF FF FF FF                   mov     ecx, 0xffffffff
006A3C24  8B 84 86 68 20 2E 00             mov     eax, dword ptr [rsi + rax*4 + 0x2e2068]
006A3C2B  0F A3 D0                         bt      eax, edx
006A3C2E  0F 93 C0                         setae   al
006A3C31  F0 0F C0 8E 54 20 2E 00          lock xadd byte ptr [rsi + 0x2e2054], cl
006A3C39  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
006A3C3E  48 8B 74 24 38                   mov     rsi, qword ptr [rsp + 0x38]
006A3C43  48 83 C4 20                      add     rsp, 0x20
006A3C47  5F                               pop     rdi
006A3C48  C3                               ret
006A3C49  48 8B 74 24 38                   mov     rsi, qword ptr [rsp + 0x38]
006A3C4E  32 C0                            xor     al, al
006A3C50  48 83 C4 20                      add     rsp, 0x20
006A3C54  5F                               pop     rdi
006A3C55  C3                               ret
```

### kGetProxyHash

`void* (id)`: returns the physics proxy with this id. Never called: the library reads the location of the proxy manager pointer out of its code.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:48` |
| Hash | 1570510966 |
| Secondary hash | `d2466fa006ec3488c4e4d0f47857f2efa25481de79727d85f9c8619a79ef6446` |
| Address list | `0001:006b2e80` |
| RVA | `0x6B3E80` (`0x1406B3E80` at the preferred base) |
| Size | 93 bytes, 26 instructions |

Signature, at the function's start + 0x0:

```
40 57 48 83 EC 30 44 8B C1 48 8D 54 24 20 48 8B 0D
```

```asm
006B3E80  40 57                            push    rdi
006B3E82  48 83 EC 30                      sub     rsp, 0x30
006B3E86  44 8B C1                         mov     r8d, ecx
006B3E89  48 8D 54 24 20                   lea     rdx, [rsp + 0x20]
006B3E8E  48 8B 0D F3 15 B5 04             mov     rcx, qword ptr [rip + 0x4b515f3]          ; .data 0x5205488, hash 37956006
006B3E95  E8 86 FC FE FF                   call    0x6a3b20                                  ; kTakeProxyHash
006B3E9A  48 8B 7C 24 20                   mov     rdi, qword ptr [rsp + 0x20]
006B3E9F  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
006B3EA4  E8 37 E2 BE FF                   call    0x2a20e0                                  ; kDropProxyHash
006B3EA9  84 C0                            test    al, al
006B3EAB  74 27                            je      0x6b3ed4
006B3EAD  48 89 5C 24 40                   mov     qword ptr [rsp + 0x40], rbx
006B3EB2  48 8B 5C 24 20                   mov     rbx, qword ptr [rsp + 0x20]
006B3EB7  48 85 DB                         test    rbx, rbx
006B3EBA  74 13                            je      0x6b3ecf
006B3EBC  4C 8B 03                         mov     r8, qword ptr [rbx]
006B3EBF  33 D2                            xor     edx, edx
006B3EC1  48 8B CB                         mov     rcx, rbx
006B3EC4  41 FF 10                         call    qword ptr [r8]
006B3EC7  48 8B CB                         mov     rcx, rbx
006B3ECA  E8 81 72 FA FF                   call    0x65b150                                  ; kFreeProxyHash
006B3ECF  48 8B 5C 24 40                   mov     rbx, qword ptr [rsp + 0x40]
006B3ED4  48 8B C7                         mov     rax, rdi
006B3ED7  48 83 C4 30                      add     rsp, 0x30
006B3EDB  5F                               pop     rdi
006B3EDC  C3                               ret
```

### kTakeProxyHash

`(manager, out, id)`: acquires a reference to a physics proxy.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:49` |
| Hash | 4224462602 |
| Secondary hash | `df71f3a16e057fc4610164575f02e085c08eb486efd49101c3a7fcfdd54f6013` |
| Address list | `0001:006a2b20` |
| RVA | `0x6A3B20` (`0x1406A3B20` at the preferred base) |
| Size | 172 bytes, 50 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 48 89 74 24 10 57 48 83 EC 30 48 8B FA 41 8B D8
```

```asm
006A3B20  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
006A3B25  48 89 74 24 10                   mov     qword ptr [rsp + 0x10], rsi
006A3B2A  57                               push    rdi
006A3B2B  48 83 EC 30                      sub     rsp, 0x30
006A3B2F  48 8B FA                         mov     rdi, rdx
006A3B32  41 8B D8                         mov     ebx, r8d
006A3B35  41 8B D0                         mov     edx, r8d
006A3B38  48 8B F1                         mov     rsi, rcx
006A3B3B  E8 90 00 00 00                   call    0x6a3bd0                                  ; kIsProxyThereHash
006A3B40  84 C0                            test    al, al
006A3B42  74 39                            je      0x6a3b7d
006A3B44  0F B7 C3                         movzx   eax, bx
006A3B47  48 03 C0                         add     rax, rax
006A3B4A  48 8B 8C C6 20 20 00 00          mov     rcx, qword ptr [rsi + rax*8 + 0x2020]
006A3B52  48 8B 94 C6 18 20 00 00          mov     rdx, qword ptr [rsi + rax*8 + 0x2018]
006A3B5A  48 89 54 24 20                   mov     qword ptr [rsp + 0x20], rdx
006A3B5F  48 89 4C 24 28                   mov     qword ptr [rsp + 0x28], rcx
006A3B64  48 85 C9                         test    rcx, rcx
006A3B67  74 03                            je      0x6a3b6c
006A3B69  F0 FF 01                         lock inc dword ptr [rcx]
006A3B6C  48 89 17                         mov     qword ptr [rdi], rdx
006A3B6F  48 89 4F 08                      mov     qword ptr [rdi + 8], rcx
006A3B73  48 85 C9                         test    rcx, rcx
006A3B76  74 17                            je      0x6a3b8f
006A3B78  F0 FF 01                         lock inc dword ptr [rcx]
006A3B7B  EB 12                            jmp     0x6a3b8f
006A3B7D  33 C0                            xor     eax, eax
006A3B7F  0F 57 C0                         xorps   xmm0, xmm0
006A3B82  F3 0F 7F 44 24 20                movdqu  xmmword ptr [rsp + 0x20], xmm0
006A3B88  48 89 07                         mov     qword ptr [rdi], rax
006A3B8B  48 89 47 08                      mov     qword ptr [rdi + 8], rax
006A3B8F  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
006A3B94  E8 47 E5 BF FF                   call    0x2a20e0                                  ; kDropProxyHash
006A3B99  84 C0                            test    al, al
006A3B9B  74 1C                            je      0x6a3bb9
006A3B9D  48 8B 5C 24 20                   mov     rbx, qword ptr [rsp + 0x20]
006A3BA2  48 85 DB                         test    rbx, rbx
006A3BA5  74 12                            je      0x6a3bb9
006A3BA7  48 8B 03                         mov     rax, qword ptr [rbx]
006A3BAA  33 D2                            xor     edx, edx
006A3BAC  48 8B CB                         mov     rcx, rbx
006A3BAF  FF 10                            call    qword ptr [rax]
006A3BB1  48 8B CB                         mov     rcx, rbx
006A3BB4  E8 97 75 FB FF                   call    0x65b150                                  ; kFreeProxyHash
006A3BB9  48 8B 5C 24 40                   mov     rbx, qword ptr [rsp + 0x40]
006A3BBE  48 8B C7                         mov     rax, rdi
006A3BC1  48 8B 74 24 48                   mov     rsi, qword ptr [rsp + 0x48]
006A3BC6  48 83 C4 30                      add     rsp, 0x30
006A3BCA  5F                               pop     rdi
006A3BCB  C3                               ret
```

### kDropProxyHash

`bool (taken)`: drops a reference acquired by kTakeProxyHash, and returns true if it was the last one. The game uses it for every reference of this kind, not only for proxies.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:50` |
| Hash | 2816742918 |
| Secondary hash | `c6757cb680130f38fbb96669eb38d06e25248c0e70041bfbb186f0b905015545` |
| Address list | `0001:002a10e0` |
| RVA | `0x2A20E0` (`0x1402A20E0` at the preferred base) |
| Size | 91 bytes, 30 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 20 48 8B 51 08 48 8B D9 48 85 D2 74 41
```

```asm
002A20E0  40 53                            push    rbx
002A20E2  48 83 EC 20                      sub     rsp, 0x20
002A20E6  48 8B 51 08                      mov     rdx, qword ptr [rcx + 8]
002A20EA  48 8B D9                         mov     rbx, rcx
002A20ED  48 85 D2                         test    rdx, rdx
002A20F0  74 41                            je      0x2a2133
002A20F2  B9 FF FF FF FF                   mov     ecx, 0xffffffff
002A20F7  8B C1                            mov     eax, ecx
002A20F9  F0 0F C1 02                      lock xadd dword ptr [rdx], eax
002A20FD  83 F8 01                         cmp     eax, 1
002A2100  75 31                            jne     0x2a2133
002A2102  48 8B 43 08                      mov     rax, qword ptr [rbx + 8]
002A2106  48 85 C0                         test    rax, rax
002A2109  74 20                            je      0x2a212b
002A210B  F0 0F C1 48 04                   lock xadd dword ptr [rax + 4], ecx
002A2110  83 F9 01                         cmp     ecx, 1
002A2113  75 16                            jne     0x2a212b
002A2115  48 8B 4B 08                      mov     rcx, qword ptr [rbx + 8]
002A2119  48 85 C9                         test    rcx, rcx
002A211C  74 05                            je      0x2a2123
002A211E  E8 4D B9 FE FF                   call    0x28da70                                  ; hash 3174633806
002A2123  48 C7 43 08 00 00 00 00          mov     qword ptr [rbx + 8], 0
002A212B  B0 01                            mov     al, 1
002A212D  48 83 C4 20                      add     rsp, 0x20
002A2131  5B                               pop     rbx
002A2132  C3                               ret
002A2133  32 C0                            xor     al, al
002A2135  48 83 C4 20                      add     rsp, 0x20
002A2139  5B                               pop     rbx
002A213A  C3                               ret
```

### kFreeProxyHash

`(proxy)`: returns the memory of a physics proxy which has been destroyed.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:51` |
| Hash | 2704938429 |
| Secondary hash | `9f9f581cf915387f78cdb64966a99967aff607bbd7aa4dde4bb980e4a22bb4ad` |
| Address list | `0001:0065a150` |
| RVA | `0x65B150` (`0x14065B150` at the preferred base) |
| Size | 139 bytes, 32 instructions |

**No signature**: no run of its instructions is in the code only once.

```asm
0065B150  48 83 EC 38                      sub     rsp, 0x38
0065B154  4C 8B C9                         mov     r9, rcx
0065B157  48 89 4C 24 20                   mov     qword ptr [rsp + 0x20], rcx
0065B15C  48 8B 0D 55 21 71 04             mov     rcx, qword ptr [rip + 0x4712155]          ; .data 0x4d6d2b8, hash 4235469151
0065B163  49 8B C1                         mov     rax, r9
0065B166  48 83 E1 F8                      and     rcx, 0xfffffffffffffff8
0065B16A  48 C7 44 24 28 00 00 00 00       mov     qword ptr [rsp + 0x28], 0
0065B173  48 8B 91 00 C9 00 00             mov     rdx, qword ptr [rcx + 0xc900]
0065B17A  4C 8B 81 08 C9 00 00             mov     r8, qword ptr [rcx + 0xc908]
0065B181  48 2B C2                         sub     rax, rdx
0065B184  4C 2B C2                         sub     r8, rdx
0065B187  49 3B C0                         cmp     rax, r8
0065B18A  73 0F                            jae     0x65b19b
0065B18C  48 8D 54 24 20                   lea     rdx, [rsp + 0x20]
0065B191  E8 6A 38 C3 FF                   call    0x28ea00                                  ; hash 2770670895
0065B196  48 83 C4 38                      add     rsp, 0x38
0065B19A  C3                               ret
0065B19B  48 8B 81 A8 CD 00 00             mov     rax, qword ptr [rcx + 0xcda8]
0065B1A2  48 8B 91 B0 CD 00 00             mov     rdx, qword ptr [rcx + 0xcdb0]
0065B1A9  4C 2B C8                         sub     r9, rax
0065B1AC  48 2B D0                         sub     rdx, rax
0065B1AF  4C 3B CA                         cmp     r9, rdx
0065B1B2  48 8D 54 24 20                   lea     rdx, [rsp + 0x20]
0065B1B7  73 11                            jae     0x65b1ca
0065B1B9  48 81 C1 80 CD 00 00             add     rcx, 0xcd80
0065B1C0  E8 9B 3C C3 FF                   call    0x28ee60                                  ; hash 694163250
0065B1C5  48 83 C4 38                      add     rsp, 0x38
0065B1C9  C3                               ret
0065B1CA  48 81 C1 40 CE 00 00             add     rcx, 0xce40
0065B1D1  E8 2A 41 C3 FF                   call    0x28f300                                  ; hash 789713690
0065B1D6  48 83 C4 38                      add     rsp, 0x38
0065B1DA  C3                               ret
```

### kOpenProxyHash

`(out, id)`: called before a body is changed; determines whether the change is applied at once or queued until the physics step is over.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:52` |
| Hash | 1210388152 |
| Secondary hash | `03a0205d973e9956250a7e13506d8eff5deeea7b07bb81f17b8db4f4aad3c577` |
| Address list | `0001:0069e560` |
| RVA | `0x69F560` (`0x14069F560` at the preferred base) |
| Size | 343 bytes, 83 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 48 89 74 24 10 57 48 83 EC 20 8B DA 33 F6
```

```asm
0069F560  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
0069F565  48 89 74 24 10                   mov     qword ptr [rsp + 0x10], rsi
0069F56A  57                               push    rdi
0069F56B  48 83 EC 20                      sub     rsp, 0x20
0069F56F  8B DA                            mov     ebx, edx
0069F571  33 F6                            xor     esi, esi
0069F573  48 89 31                         mov     qword ptr [rcx], rsi
0069F576  48 8B F9                         mov     rdi, rcx
0069F579  48 89 71 08                      mov     qword ptr [rcx + 8], rsi
0069F57D  89 59 10                         mov     dword ptr [rcx + 0x10], ebx
0069F580  48 8B 0D 01 5F B6 04             mov     rcx, qword ptr [rip + 0x4b65f01]          ; .data 0x5205488, hash 37956006
0069F587  E8 44 46 00 00                   call    0x6a3bd0                                  ; kIsProxyThereHash
0069F58C  84 C0                            test    al, al
0069F58E  0F 84 10 01 00 00                je      0x69f6a4
0069F594  48 8B 0D ED 5E B6 04             mov     rcx, qword ptr [rip + 0x4b65eed]          ; .data 0x5205488, hash 37956006
0069F59B  8B D3                            mov     edx, ebx
0069F59D  E8 6E 47 00 00                   call    0x6a3d10                                  ; hash 3183549718
0069F5A2  48 89 07                         mov     qword ptr [rdi], rax
0069F5A5  4C 8B C0                         mov     r8, rax
0069F5A8  48 85 C0                         test    rax, rax
0069F5AB  0F 84 F3 00 00 00                je      0x69f6a4
0069F5B1  B9 01 00 00 00                   mov     ecx, 1
0069F5B6  F0 0F C1 48 40                   lock xadd dword ptr [rax + 0x40], ecx
0069F5BB  4C 8D 88 88 00 00 00             lea     r9, [rax + 0x88]
0069F5C2  8B C9                            mov     ecx, ecx
0069F5C4  48 8D 14 49                      lea     rdx, [rcx + rcx*2]
0069F5C8  0F B7 CB                         movzx   ecx, bx
0069F5CB  48 C1 E2 04                      shl     rdx, 4
0069F5CF  4C 03 CA                         add     r9, rdx
0069F5D2  41 C7 01 FF FF FF FF             mov     dword ptr [r9], 0xffffffff
0069F5D9  41 89 71 04                      mov     dword ptr [r9 + 4], esi
0069F5DD  49 89 71 08                      mov     qword ptr [r9 + 8], rsi
0069F5E1  8B 80 84 00 00 00                mov     eax, dword ptr [rax + 0x84]
0069F5E7  41 89 41 10                      mov     dword ptr [r9 + 0x10], eax
0069F5EB  41 89 19                         mov     dword ptr [r9], ebx
0069F5EE  41 80 49 06 01                   or      byte ptr [r9 + 6], 1
0069F5F3  48 8B 05 8E 5E B6 04             mov     rax, qword ptr [rip + 0x4b65e8e]          ; .data 0x5205488, hash 37956006
0069F5FA  4C 8B 94 C8 18 20 12 00          mov     r10, qword ptr [rax + rcx*8 + 0x122018]
0069F602  4D 85 D2                         test    r10, r10
0069F605  0F 84 95 00 00 00                je      0x69f6a0
0069F60B  41 39 1A                         cmp     dword ptr [r10], ebx
0069F60E  0F 85 8C 00 00 00                jne     0x69f6a0
0069F614  41 0F 10 02                      movups  xmm0, xmmword ptr [r10]
0069F618  4D 8B D9                         mov     r11, r9
0069F61B  41 0F 11 01                      movups  xmmword ptr [r9], xmm0
0069F61F  41 0F 10 4A 10                   movups  xmm1, xmmword ptr [r10 + 0x10]
0069F624  41 0F 11 49 10                   movups  xmmword ptr [r9 + 0x10], xmm1
0069F629  41 0F 10 42 20                   movups  xmm0, xmmword ptr [r10 + 0x20]
0069F62E  41 0F 11 41 20                   movups  xmmword ptr [r9 + 0x20], xmm0
0069F633  41 C6 41 06 01                   mov     byte ptr [r9 + 6], 1
0069F638  4D 8B 52 08                      mov     r10, qword ptr [r10 + 8]
0069F63C  4D 85 D2                         test    r10, r10
0069F63F  74 5F                            je      0x69f6a0
0069F641  B8 01 00 00 00                   mov     eax, 1
0069F646  F0 41 0F C1 40 40                lock xadd dword ptr [r8 + 0x40], eax
0069F64C  8B C0                            mov     eax, eax
0069F64E  49 8D 90 88 00 00 00             lea     rdx, [r8 + 0x88]
0069F655  48 8D 0C 40                      lea     rcx, [rax + rax*2]
0069F659  48 C1 E1 04                      shl     rcx, 4
0069F65D  48 03 D1                         add     rdx, rcx
0069F660  C7 02 FF FF FF FF                mov     dword ptr [rdx], 0xffffffff
0069F666  89 72 04                         mov     dword ptr [rdx + 4], esi
0069F669  48 89 72 08                      mov     qword ptr [rdx + 8], rsi
0069F66D  41 8B 80 84 00 00 00             mov     eax, dword ptr [r8 + 0x84]
0069F674  89 42 10                         mov     dword ptr [rdx + 0x10], eax
0069F677  49 89 53 08                      mov     qword ptr [r11 + 8], rdx
0069F67B  4C 8B DA                         mov     r11, rdx
0069F67E  41 0F 10 02                      movups  xmm0, xmmword ptr [r10]
0069F682  0F 11 02                         movups  xmmword ptr [rdx], xmm0
0069F685  41 0F 10 4A 10                   movups  xmm1, xmmword ptr [r10 + 0x10]
0069F68A  0F 11 4A 10                      movups  xmmword ptr [rdx + 0x10], xmm1
0069F68E  41 0F 10 42 20                   movups  xmm0, xmmword ptr [r10 + 0x20]
0069F693  0F 11 42 20                      movups  xmmword ptr [rdx + 0x20], xmm0
0069F697  4C 8B 52 08                      mov     r10, qword ptr [rdx + 8]
0069F69B  4D 85 D2                         test    r10, r10
0069F69E  75 A1                            jne     0x69f641
0069F6A0  4C 89 4F 08                      mov     qword ptr [rdi + 8], r9
0069F6A4  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
0069F6A9  48 8B C7                         mov     rax, rdi
0069F6AC  48 8B 74 24 38                   mov     rsi, qword ptr [rsp + 0x38]
0069F6B1  48 83 C4 20                      add     rsp, 0x20
0069F6B5  5F                               pop     rdi
0069F6B6  C3                               ret
```

### kCommitProxyHash

`(id, block)`: hands a block of queued changes over to the proxy manager, after a body is changed.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:53` |
| Hash | 1157372833 |
| Secondary hash | `69642229a95d2dfe290c38ec7f2a4a31e26d6c1790d0fdbeb8df6e43ab3fffa8` |
| Address list | `0001:006b2ee0` |
| RVA | `0x6B3EE0` (`0x1406B3EE0` at the preferred base) |
| Size | 119 bytes, 31 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 57 48 83 EC 20 48 8B FA 8B D9 8B D1
```

```asm
006B3EE0  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
006B3EE5  57                               push    rdi
006B3EE6  48 83 EC 20                      sub     rsp, 0x20
006B3EEA  48 8B FA                         mov     rdi, rdx
006B3EED  8B D9                            mov     ebx, ecx
006B3EEF  8B D1                            mov     edx, ecx
006B3EF1  48 8B 0D 90 15 B5 04             mov     rcx, qword ptr [rip + 0x4b51590]          ; .data 0x5205488, hash 37956006
006B3EF8  E8 D3 FC FE FF                   call    0x6a3bd0                                  ; kIsProxyThereHash
006B3EFD  84 C0                            test    al, al
006B3EFF  74 4B                            je      0x6b3f4c
006B3F01  48 8B 05 80 15 B5 04             mov     rax, qword ptr [rip + 0x4b51580]          ; .data 0x5205488, hash 37956006
006B3F08  0F B7 D3                         movzx   edx, bx
006B3F0B  48 8B 8C D0 18 20 12 00          mov     rcx, qword ptr [rax + rdx*8 + 0x122018]
006B3F13  48 85 C9                         test    rcx, rcx
006B3F16  74 25                            je      0x6b3f3d
006B3F18  39 19                            cmp     dword ptr [rcx], ebx
006B3F1A  75 30                            jne     0x6b3f4c
006B3F1C  80 49 06 04                      or      byte ptr [rcx + 6], 4
006B3F20  48 8B 05 61 15 B5 04             mov     rax, qword ptr [rip + 0x4b51561]          ; .data 0x5205488, hash 37956006
006B3F27  0F B7 CB                         movzx   ecx, bx
006B3F2A  48 87 BC C8 18 20 12 00          xchg    qword ptr [rax + rcx*8 + 0x122018], rdi
006B3F32  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
006B3F37  48 83 C4 20                      add     rsp, 0x20
006B3F3B  5F                               pop     rdi
006B3F3C  C3                               ret
006B3F3D  48 8B 05 44 15 B5 04             mov     rax, qword ptr [rip + 0x4b51544]          ; .data 0x5205488, hash 37956006
006B3F44  48 87 BC D0 18 20 12 00          xchg    qword ptr [rax + rdx*8 + 0x122018], rdi
006B3F4C  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
006B3F51  48 83 C4 20                      add     rsp, 0x20
006B3F55  5F                               pop     rdi
006B3F56  C3                               ret
```

### kSetProxyStateHash

`(id, queue, block, body, shape, what, value, value size, flags)`: changes the state of a physics body.

| | |
|---|---|
| Source | `native\src\Bodies.cpp:54` |
| Hash | 1403400784 |
| Secondary hash | `1c7f78cca4af237c39bdfbffafffda528a3a972c91d2498a4e82334e3fa1f6c0` |
| Address list | `0001:0069dcd0` |
| RVA | `0x69ECD0` (`0x14069ECD0` at the preferred base) |
| Size | 237 bytes, 56 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 50 41 8B D9 4D 8B D8 4C 8B D2 48 85 D2
```

```asm
0069ECD0  40 53                            push    rbx
0069ECD2  48 83 EC 50                      sub     rsp, 0x50
0069ECD6  41 8B D9                         mov     ebx, r9d
0069ECD9  4D 8B D8                         mov     r11, r8
0069ECDC  4C 8B D2                         mov     r10, rdx
0069ECDF  48 85 D2                         test    rdx, rdx
0069ECE2  0F 85 8A 00 00 00                jne     0x69ed72
0069ECE8  44 8B C1                         mov     r8d, ecx
0069ECEB  48 8D 54 24 40                   lea     rdx, [rsp + 0x40]
0069ECF0  48 8B 0D 91 67 B6 04             mov     rcx, qword ptr [rip + 0x4b66791]          ; .data 0x5205488, hash 37956006
0069ECF7  E8 24 4E 00 00                   call    0x6a3b20                                  ; kTakeProxyHash
0069ECFC  48 8B 4C 24 40                   mov     rcx, qword ptr [rsp + 0x40]
0069ED01  48 85 C9                         test    rcx, rcx
0069ED04  74 3D                            je      0x69ed43
0069ED06  0F B6 84 24 A0 00 00 00          movzx   eax, byte ptr [rsp + 0xa0]
0069ED0E  8B D3                            mov     edx, ebx
0069ED10  4C 8B 11                         mov     r10, qword ptr [rcx]
0069ED13  44 8B 8C 24 88 00 00 00          mov     r9d, dword ptr [rsp + 0x88]
0069ED1B  44 8B 84 24 80 00 00 00          mov     r8d, dword ptr [rsp + 0x80]
0069ED23  88 44 24 30                      mov     byte ptr [rsp + 0x30], al
0069ED27  8B 84 24 98 00 00 00             mov     eax, dword ptr [rsp + 0x98]
0069ED2E  89 44 24 28                      mov     dword ptr [rsp + 0x28], eax
0069ED32  48 8B 84 24 90 00 00 00          mov     rax, qword ptr [rsp + 0x90]
0069ED3A  48 89 44 24 20                   mov     qword ptr [rsp + 0x20], rax
0069ED3F  41 FF 52 58                      call    qword ptr [r10 + 0x58]
0069ED43  48 8D 4C 24 40                   lea     rcx, [rsp + 0x40]
0069ED48  E8 93 33 C0 FF                   call    0x2a20e0                                  ; kDropProxyHash
0069ED4D  84 C0                            test    al, al
0069ED4F  74 66                            je      0x69edb7
0069ED51  48 8B 5C 24 40                   mov     rbx, qword ptr [rsp + 0x40]
0069ED56  48 85 DB                         test    rbx, rbx
0069ED59  74 5C                            je      0x69edb7
0069ED5B  48 8B 03                         mov     rax, qword ptr [rbx]
0069ED5E  33 D2                            xor     edx, edx
0069ED60  48 8B CB                         mov     rcx, rbx
0069ED63  FF 10                            call    qword ptr [rax]
0069ED65  48 8B CB                         mov     rcx, rbx
0069ED68  48 83 C4 50                      add     rsp, 0x50
0069ED6C  5B                               pop     rbx
0069ED6D  E9 DE C3 FB FF                   jmp     0x65b150                                  ; kFreeProxyHash
0069ED72  0F B6 84 24 A0 00 00 00          movzx   eax, byte ptr [rsp + 0xa0]
0069ED7A  44 8B C3                         mov     r8d, ebx
0069ED7D  44 8B 8C 24 80 00 00 00          mov     r9d, dword ptr [rsp + 0x80]
0069ED85  49 8B D3                         mov     rdx, r11
0069ED88  88 44 24 38                      mov     byte ptr [rsp + 0x38], al
0069ED8C  49 8B CA                         mov     rcx, r10
0069ED8F  8B 84 24 98 00 00 00             mov     eax, dword ptr [rsp + 0x98]
0069ED96  89 44 24 30                      mov     dword ptr [rsp + 0x30], eax
0069ED9A  48 8B 84 24 90 00 00 00          mov     rax, qword ptr [rsp + 0x90]
0069EDA2  48 89 44 24 28                   mov     qword ptr [rsp + 0x28], rax
0069EDA7  8B 84 24 88 00 00 00             mov     eax, dword ptr [rsp + 0x88]
0069EDAE  89 44 24 20                      mov     dword ptr [rsp + 0x20], eax
0069EDB2  E8 69 55 01 00                   call    0x6b4320                                  ; hash 356723770
0069EDB7  48 83 C4 50                      add     rsp, 0x50
0069EDBB  5B                               pop     rbx
0069EDBC  C3                               ret
```

### kSetPlacedTransformHash

`void (ent::IPlacedComponent*, const WorldTransform&)`: sets the world transform of a placed component.

| | |
|---|---|
| Source | `native\src\Placement.cpp:22` |
| Hash | 1828854026 |
| Secondary hash | `f6799427bc261c8dbe0cf7890fcc7c898054b04ead1ee206f79075f4fd92f552` |
| Address list | `0001:0180e7b0` |
| RVA | `0x180F7B0` (`0x14180F7B0` at the preferred base) |
| Size | 256 bytes, 72 instructions |

The exception directory has no function which starts here, so its end is not known: the listing is the first 256 bytes.

Signature, at the function's start + 0x0:

```
F3 0F 10 0D ?? ?? ?? ?? 8B 81 ?? ?? ?? ?? 2B 42 04 F3 0F 10 25 ?? ?? ?? ?? 66 0F 6E D8
```

```asm
0180F7B0  F3 0F 10 0D 14 F7 1E 03          movss   xmm1, dword ptr [rip + 0x31ef714]         ; .rdata 0x49feecc, hash 654574637
0180F7B8  8B 81 C4 00 00 00                mov     eax, dword ptr [rcx + 0xc4]
0180F7BE  2B 42 04                         sub     eax, dword ptr [rdx + 4]
0180F7C1  F3 0F 10 25 D7 29 1F 03          movss   xmm4, dword ptr [rip + 0x31f29d7]         ; .rdata 0x4a021a0, hash 372969045
0180F7C9  66 0F 6E D8                      movd    xmm3, eax
0180F7CD  8B 81 C8 00 00 00                mov     eax, dword ptr [rcx + 0xc8]
0180F7D3  2B 42 08                         sub     eax, dword ptr [rdx + 8]
0180F7D6  0F 5B DB                         cvtdq2ps xmm3, xmm3
0180F7D9  66 0F 6E D0                      movd    xmm2, eax
0180F7DD  8B 81 C0 00 00 00                mov     eax, dword ptr [rcx + 0xc0]
0180F7E3  2B 02                            sub     eax, dword ptr [rdx]
0180F7E5  0F 5B D2                         cvtdq2ps xmm2, xmm2
0180F7E8  66 0F 6E C0                      movd    xmm0, eax
0180F7EC  0F 5B C0                         cvtdq2ps xmm0, xmm0
0180F7EF  F3 0F 59 D9                      mulss   xmm3, xmm1
0180F7F3  F3 0F 59 C1                      mulss   xmm0, xmm1
0180F7F7  F3 0F 59 D1                      mulss   xmm2, xmm1
0180F7FB  F3 0F 10 0D A5 F6 1E 03          movss   xmm1, dword ptr [rip + 0x31ef6a5]         ; .rdata 0x49feea8, hash 670893225
0180F803  0F 54 C4                         andps   xmm0, xmm4
0180F806  0F 2F C1                         comiss  xmm0, xmm1
0180F809  73 48                            jae     0x180f853
0180F80B  0F 54 DC                         andps   xmm3, xmm4
0180F80E  0F 2F D9                         comiss  xmm3, xmm1
0180F811  73 40                            jae     0x180f853
0180F813  0F 54 D4                         andps   xmm2, xmm4
0180F816  0F 2F D1                         comiss  xmm2, xmm1
0180F819  73 38                            jae     0x180f853
0180F81B  F3 0F 10 42 1C                   movss   xmm0, dword ptr [rdx + 0x1c]
0180F820  0F 2E 81 DC 00 00 00             ucomiss xmm0, dword ptr [rcx + 0xdc]
0180F827  75 2A                            jne     0x180f853
0180F829  F3 0F 10 42 10                   movss   xmm0, dword ptr [rdx + 0x10]
0180F82E  0F 2E 81 D0 00 00 00             ucomiss xmm0, dword ptr [rcx + 0xd0]
0180F835  75 1C                            jne     0x180f853
0180F837  F3 0F 10 42 14                   movss   xmm0, dword ptr [rdx + 0x14]
0180F83C  0F 2E 81 D4 00 00 00             ucomiss xmm0, dword ptr [rcx + 0xd4]
0180F843  75 0E                            jne     0x180f853
0180F845  F3 0F 10 42 18                   movss   xmm0, dword ptr [rdx + 0x18]
0180F84A  0F 2E 81 D8 00 00 00             ucomiss xmm0, dword ptr [rcx + 0xd8]
0180F851  74 2D                            je      0x180f880
0180F853  F2 0F 10 02                      movsd   xmm0, qword ptr [rdx]
0180F857  F2 0F 11 81 C0 00 00 00          movsd   qword ptr [rcx + 0xc0], xmm0
0180F85F  8B 42 08                         mov     eax, dword ptr [rdx + 8]
0180F862  89 81 C8 00 00 00                mov     dword ptr [rcx + 0xc8], eax
0180F868  0F 10 42 10                      movups  xmm0, xmmword ptr [rdx + 0x10]
0180F86C  0F 11 81 D0 00 00 00             movups  xmmword ptr [rcx + 0xd0], xmm0
0180F873  48 8B 49 50                      mov     rcx, qword ptr [rcx + 0x50]
0180F877  48 85 C9                         test    rcx, rcx
0180F87A  0F 85 90 7D F9 FF                jne     0x17a7610                                 ; hash 2122649714
0180F880  C3                               ret
0180F881  CC                               int3
0180F882  CC                               int3
0180F883  CC                               int3
0180F884  CC                               int3
0180F885  CC                               int3
0180F886  CC                               int3
0180F887  CC                               int3
0180F888  CC                               int3
0180F889  CC                               int3
0180F88A  CC                               int3
0180F88B  CC                               int3
0180F88C  CC                               int3
0180F88D  CC                               int3
0180F88E  CC                               int3
0180F88F  CC                               int3
0180F890  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
0180F895  48 89 7C 24 10                   mov     qword ptr [rsp + 0x10], rdi
0180F89A  55                               push    rbp
0180F89B  48 8B EC                         mov     rbp, rsp
0180F89E  48 83 EC 70                      sub     rsp, 0x70
0180F8A2  48 8B 41 10                      mov     rax, qword ptr [rcx + 0x10]
0180F8A6  0F 57 C0                         xorps   xmm0, xmm0
0180F8A9  66 0F 7F 45 B0                   movdqa  xmmword ptr [rbp - 0x50], xmm0
0180F8AE  49 8B
; the last 2 bytes are not code
```

### kEnableVehiclePhysicsHash

`vehicle::BaseObject::ForceEnablePhysics`: makes the physics simulate a vehicle again, whatever was suppressing it.

| | |
|---|---|
| Source | `native\src\Vehicles.cpp:19` |
| Hash | 2793083181 |
| Secondary hash | `ecb2ede159a893508373bf9b8a90ac570352eacaa1848840f9ccdcac84271d4c` |
| Address list | `0001:0261cec0` |
| RVA | `0x261DEC0` (`0x14261DEC0` at the preferred base) |
| Size | 93 bytes, 25 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 08 48 89 74 24 10 57 48 83 EC 20 48 8B 81 ?? ?? ?? ?? 48 8B F9 48 85 C0
```

```asm
0261DEC0  48 89 5C 24 08                   mov     qword ptr [rsp + 8], rbx
0261DEC5  48 89 74 24 10                   mov     qword ptr [rsp + 0x10], rsi
0261DECA  57                               push    rdi
0261DECB  48 83 EC 20                      sub     rsp, 0x20
0261DECF  48 8B 81 D0 02 00 00             mov     rax, qword ptr [rcx + 0x2d0]
0261DED6  48 8B F9                         mov     rdi, rcx
0261DED9  48 85 C0                         test    rax, rax
0261DEDC  74 0A                            je      0x261dee8
0261DEDE  C7 80 A0 00 00 00 00 00 80 3F    mov     dword ptr [rax + 0xa0], 0x3f800000
0261DEE8  BB 01 00 00 00                   mov     ebx, 1
0261DEED  8D 73 1F                         lea     esi, [rbx + 0x1f]
0261DEF0  85 9F 60 02 00 00                test    dword ptr [rdi + 0x260], ebx
0261DEF6  74 0D                            je      0x261df05
0261DEF8  41 B0 01                         mov     r8b, 1
0261DEFB  8B D3                            mov     edx, ebx
0261DEFD  48 8B CF                         mov     rcx, rdi
0261DF00  E8 1B 00 00 00                   call    0x261df20                                 ; kToggleVehiclePhysicsHash
0261DF05  D1 C3                            rol     ebx, 1
0261DF07  48 83 EE 01                      sub     rsi, 1
0261DF0B  75 E3                            jne     0x261def0
0261DF0D  48 8B 5C 24 30                   mov     rbx, qword ptr [rsp + 0x30]
0261DF12  48 8B 74 24 38                   mov     rsi, qword ptr [rsp + 0x38]
0261DF17  48 83 C4 20                      add     rsp, 0x20
0261DF1B  5F                               pop     rdi
0261DF1C  C3                               ret
```

### kLeaveTrafficHash

`bool (vehicle::BaseObject*)`: detaches a vehicle from traffic and hands it over to the physics.

| | |
|---|---|
| Source | `native\src\Vehicles.cpp:27` |
| Hash | 2725384453 |
| Secondary hash | `e76dce5b08b2d6cd651d44010cf0d3d40532ea74cd755c89e9d225f0236ec448` |
| Address list | `0001:0263a9a0` |
| RVA | `0x263B9A0` (`0x14263B9A0` at the preferred base) |
| Size | 100 bytes, 28 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 20 48 8B 81 ?? ?? ?? ?? 48 8B D9 48 8B 15 ?? ?? ?? ?? 48 8B 08
```

```asm
0263B9A0  40 53                            push    rbx
0263B9A2  48 83 EC 20                      sub     rsp, 0x20
0263B9A6  48 8B 81 C0 00 00 00             mov     rax, qword ptr [rcx + 0xc0]
0263B9AD  48 8B D9                         mov     rbx, rcx
0263B9B0  48 8B 15 79 F0 98 02             mov     rdx, qword ptr [rip + 0x298f079]          ; .data 0x4fcaa30, hash 3066041920
0263B9B7  48 8B 08                         mov     rcx, qword ptr [rax]
0263B9BA  48 8B 01                         mov     rax, qword ptr [rcx]
0263B9BD  FF 50 08                         call    qword ptr [rax + 8]
0263B9C0  48 8B C8                         mov     rcx, rax
0263B9C3  48 8B 10                         mov     rdx, qword ptr [rax]
0263B9C6  FF 92 80 02 00 00                call    qword ptr [rdx + 0x280]
0263B9CC  48 8B 53 48                      mov     rdx, qword ptr [rbx + 0x48]
0263B9D0  48 8B C8                         mov     rcx, rax
0263B9D3  4C 8B 00                         mov     r8, qword ptr [rax]
0263B9D6  41 FF 50 08                      call    qword ptr [r8 + 8]
0263B9DA  41 B0 01                         mov     r8b, 1
0263B9DD  BA 01 00 00 00                   mov     edx, 1
0263B9E2  48 8B CB                         mov     rcx, rbx
0263B9E5  E8 36 25 FE FF                   call    0x261df20                                 ; kToggleVehiclePhysicsHash
0263B9EA  48 8B 8B D0 02 00 00             mov     rcx, qword ptr [rbx + 0x2d0]
0263B9F1  48 85 C9                         test    rcx, rcx
0263B9F4  74 06                            je      0x263b9fc
0263B9F6  48 8B 01                         mov     rax, qword ptr [rcx]
0263B9F9  FF 50 78                         call    qword ptr [rax + 0x78]
0263B9FC  B0 01                            mov     al, 1
0263B9FE  48 83 C4 20                      add     rsp, 0x20
0263BA02  5B                               pop     rbx
0263BA03  C3                               ret
```

### kToggleVehiclePhysicsHash

`void (vehicle::BaseObject*, why, isMoved)`: sets or clears one reason for the physics not to simulate a vehicle.

| | |
|---|---|
| Source | `native\src\Vehicles.cpp:35` |
| Hash | 2592348558 |
| Secondary hash | `99bbce8c9cb636ddf00ed1af9c021c3cac3206244cafb79c2b08f4102bd3f10e` |
| Address list | `0001:0261cf20` |
| RVA | `0x261DF20` (`0x14261DF20` at the preferred base) |
| Size | 560 bytes, 157 instructions |

Signature, at the function's start + 0x0:

```
48 89 6C 24 18 56 41 56 41 57 48 83 EC 30 44 8B B9
```

```asm
0261DF20  48 89 6C 24 18                   mov     qword ptr [rsp + 0x18], rbp
0261DF25  56                               push    rsi
0261DF26  41 56                            push    r14
0261DF28  41 57                            push    r15
0261DF2A  48 83 EC 30                      sub     rsp, 0x30
0261DF2E  44 8B B9 60 02 00 00             mov     r15d, dword ptr [rcx + 0x260]
0261DF35  45 0F B6 F0                      movzx   r14d, r8b
0261DF39  8B EA                            mov     ebp, edx
0261DF3B  48 8B F1                         mov     rsi, rcx
0261DF3E  45 84 C0                         test    r8b, r8b
0261DF41  74 09                            je      0x261df4c
0261DF43  8B C2                            mov     eax, edx
0261DF45  F7 D0                            not     eax
0261DF47  41 23 C7                         and     eax, r15d
0261DF4A  EB 05                            jmp     0x261df51
0261DF4C  41 8B C7                         mov     eax, r15d
0261DF4F  0B C5                            or      eax, ebp
0261DF51  89 81 60 02 00 00                mov     dword ptr [rcx + 0x260], eax
0261DF57  44 3B F8                         cmp     r15d, eax
0261DF5A  0F 84 A5 01 00 00                je      0x261e105
0261DF60  48 8B 89 D0 02 00 00             mov     rcx, qword ptr [rcx + 0x2d0]
0261DF67  48 89 5C 24 50                   mov     qword ptr [rsp + 0x50], rbx
0261DF6C  48 89 7C 24 58                   mov     qword ptr [rsp + 0x58], rdi
0261DF71  48 85 C9                         test    rcx, rcx
0261DF74  74 29                            je      0x261df9f
0261DF76  48 8B 01                         mov     rax, qword ptr [rcx]
0261DF79  FF 50 70                         call    qword ptr [rax + 0x70]
0261DF7C  48 8B 86 D0 02 00 00             mov     rax, qword ptr [rsi + 0x2d0]
0261DF83  0F 57 C9                         xorps   xmm1, xmm1
0261DF86  83 BE 60 02 00 00 00             cmp     dword ptr [rsi + 0x260], 0
0261DF8D  0F 94 C3                         sete    bl
0261DF90  48 8B 78 68                      mov     rdi, qword ptr [rax + 0x68]
0261DF94  48 8B CF                         mov     rcx, rdi
0261DF97  E8 74 41 0E 00                   call    0x2702110                                 ; hash 3526693378
0261DF9C  88 5F 08                         mov     byte ptr [rdi + 8], bl
0261DF9F  48 8B 86 F8 02 00 00             mov     rax, qword ptr [rsi + 0x2f8]
0261DFA6  0F 57 C0                         xorps   xmm0, xmm0
0261DFA9  F3 0F 7F 44 24 20                movdqu  xmmword ptr [rsp + 0x20], xmm0
0261DFAF  48 85 C0                         test    rax, rax
0261DFB2  74 4C                            je      0x261e000
0261DFB4  8B 00                            mov     eax, dword ptr [rax]
0261DFB6  85 C0                            test    eax, eax
0261DFB8  74 46                            je      0x261e000
0261DFBA  66 0F 1F 44 00 00                nop     word ptr [rax + rax]
0261DFC0  48 8B 96 F8 02 00 00             mov     rdx, qword ptr [rsi + 0x2f8]
0261DFC7  8D 48 01                         lea     ecx, [rax + 1]
0261DFCA  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
0261DFCE  48 8B 86 F8 02 00 00             mov     rax, qword ptr [rsi + 0x2f8]
0261DFD5  74 08                            je      0x261dfdf
0261DFD7  8B 00                            mov     eax, dword ptr [rax]
0261DFD9  85 C0                            test    eax, eax
0261DFDB  75 E3                            jne     0x261dfc0
0261DFDD  EB 21                            jmp     0x261e000
0261DFDF  48 8B 8E F0 02 00 00             mov     rcx, qword ptr [rsi + 0x2f0]
0261DFE6  48 89 44 24 28                   mov     qword ptr [rsp + 0x28], rax
0261DFEB  48 89 4C 24 20                   mov     qword ptr [rsp + 0x20], rcx
0261DFF0  48 85 C9                         test    rcx, rcx
0261DFF3  74 0B                            je      0x261e000
0261DFF5  45 0F B6 C6                      movzx   r8d, r14b
0261DFF9  8B D5                            mov     edx, ebp
0261DFFB  E8 A0 B7 07 00                   call    0x26997a0                                 ; hash 2421431546
0261E000  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
0261E005  E8 D6 AD C6 FD                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
0261E00A  48 8B BE 38 05 00 00             mov     rdi, qword ptr [rsi + 0x538]
0261E011  48 85 FF                         test    rdi, rdi
0261E014  74 6F                            je      0x261e085
0261E016  83 FD 10                         cmp     ebp, 0x10
0261E019  75 2B                            jne     0x261e046
0261E01B  48 8B 07                         mov     rax, qword ptr [rdi]
0261E01E  48 8B CF                         mov     rcx, rdi
0261E021  8B 9E 60 02 00 00                mov     ebx, dword ptr [rsi + 0x260]
0261E027  FF 90 F0 00 00 00                call    qword ptr [rax + 0xf0]
0261E02D  8B 4F 68                         mov     ecx, dword ptr [rdi + 0x68]
0261E030  8B C1                            mov     eax, ecx
0261E032  83 E0 FD                         and     eax, 0xfffffffd
0261E035  C1 EB 04                         shr     ebx, 4
0261E038  83 C9 02                         or      ecx, 2
0261E03B  80 E3 01                         and     bl, 1
0261E03E  0F 44 C8                         cmove   ecx, eax
0261E041  89 4F 68                         mov     dword ptr [rdi + 0x68], ecx
0261E044  EB 33                            jmp     0x261e079
0261E046  81 FD 80 00 00 00                cmp     ebp, 0x80
0261E04C  75 37                            jne     0x261e085
0261E04E  48 8B 07                         mov     rax, qword ptr [rdi]
0261E051  48 8B CF                         mov     rcx, rdi
0261E054  8B 9E 60 02 00 00                mov     ebx, dword ptr [rsi + 0x260]
0261E05A  FF 90 F0 00 00 00                call    qword ptr [rax + 0xf0]
0261E060  8B 57 68                         mov     edx, dword ptr [rdi + 0x68]
0261E063  8B C2                            mov     eax, edx
0261E065  0F BA F0 11                      btr     eax, 0x11
0261E069  C1 EB 07                         shr     ebx, 7
0261E06C  0F BA EA 11                      bts     edx, 0x11
0261E070  80 E3 01                         and     bl, 1
0261E073  0F 44 D0                         cmove   edx, eax
0261E076  89 57 68                         mov     dword ptr [rdi + 0x68], edx
0261E079  48 8B 07                         mov     rax, qword ptr [rdi]
0261E07C  48 8B CF                         mov     rcx, rdi
0261E07F  FF 90 F8 00 00 00                call    qword ptr [rax + 0xf8]
0261E085  48 8B 7C 24 58                   mov     rdi, qword ptr [rsp + 0x58]
0261E08A  48 8B 5C 24 50                   mov     rbx, qword ptr [rsp + 0x50]
0261E08F  45 85 FF                         test    r15d, r15d
0261E092  74 3D                            je      0x261e0d1
0261E094  8B 86 60 02 00 00                mov     eax, dword ptr [rsi + 0x260]
0261E09A  85 C0                            test    eax, eax
0261E09C  75 76                            jne     0x261e114
0261E09E  83 FD 08                         cmp     ebp, 8
0261E0A1  75 2E                            jne     0x261e0d1
0261E0A3  48 8B 8E D0 02 00 00             mov     rcx, qword ptr [rsi + 0x2d0]
0261E0AA  48 85 C9                         test    rcx, rcx
0261E0AD  74 13                            je      0x261e0c2
0261E0AF  48 8B 01                         mov     rax, qword ptr [rcx]
0261E0B2  8D 55 F9                         lea     edx, [rbp - 7]
0261E0B5  0F 57 D2                         xorps   xmm2, xmm2
0261E0B8  FF 90 B0 00 00 00                call    qword ptr [rax + 0xb0]
0261E0BE  84 C0                            test    al, al
0261E0C0  75 0F                            jne     0x261e0d1
0261E0C2  45 33 C0                         xor     r8d, r8d
0261E0C5  48 8B CE                         mov     rcx, rsi
0261E0C8  41 8D 50 20                      lea     edx, [r8 + 0x20]
0261E0CC  E8 4F FE FF FF                   call    0x261df20
0261E0D1  45 84 F6                         test    r14b, r14b
0261E0D4  75 2F                            jne     0x261e105
0261E0D6  8D 45 E0                         lea     eax, [rbp - 0x20]
0261E0D9  A9 DF FF FF FF                   test    eax, 0xffffffdf
0261E0DE  75 25                            jne     0x261e105
0261E0E0  48 8B 8E D8 02 00 00             mov     rcx, qword ptr [rsi + 0x2d8]
0261E0E7  33 C0                            xor     eax, eax
0261E0E9  48 89 01                         mov     qword ptr [rcx], rax
0261E0EC  48 89 41 08                      mov     qword ptr [rcx + 8], rax
0261E0F0  48 89 41 10                      mov     qword ptr [rcx + 0x10], rax
0261E0F4  48 89 41 18                      mov     qword ptr [rcx + 0x18], rax
0261E0F8  48 89 41 20                      mov     qword ptr [rcx + 0x20], rax
0261E0FC  48 89 41 28                      mov     qword ptr [rcx + 0x28], rax
0261E100  E8 EB FA 0C 00                   call    0x26edbf0                                 ; hash 593628708
0261E105  48 8B 6C 24 60                   mov     rbp, qword ptr [rsp + 0x60]
0261E10A  48 83 C4 30                      add     rsp, 0x30
0261E10E  41 5F                            pop     r15
0261E110  41 5E                            pop     r14
0261E112  5E                               pop     rsi
0261E113  C3                               ret
0261E114  48 83 BE D0 02 00 00 00          cmp     qword ptr [rsi + 0x2d0], 0
0261E11C  74 B3                            je      0x261e0d1
0261E11E  45 84 F6                         test    r14b, r14b
0261E121  75 E2                            jne     0x261e105
0261E123  A8 60                            test    al, 0x60
0261E125  74 AF                            je      0x261e0d6
0261E127  83 FD 08                         cmp     ebp, 8
0261E12A  74 08                            je      0x261e134
0261E12C  81 FD 80 00 00 00                cmp     ebp, 0x80
0261E132  75 A2                            jne     0x261e0d6
0261E134  BA 20 00 00 00                   mov     edx, 0x20
0261E139  48 8B CE                         mov     rcx, rsi
0261E13C  E8 5F B2 FE FF                   call    0x26093a0                                 ; hash 1620777158
0261E141  BA 40 00 00 00                   mov     edx, 0x40
0261E146  48 8B CE                         mov     rcx, rsi
0261E149  E8 52 B2 FE FF                   call    0x26093a0                                 ; hash 1620777158
0261E14E  EB 86                            jmp     0x261e0d6
```

### kRotateCameraHash

`game::FPPCameraComponent::Rotate(float, float, float, float, float, bool)`: rotates the first-person camera. Hooked.

| | |
|---|---|
| Source | `native\src\View.cpp:23` |
| Hash | 2531201123 |
| Secondary hash | `b48659572bf3a0d33cb13d3b5d9f708a9baed93464fee8d3ab92d9c304850f77` |
| Address list | `0001:020ee960` |
| RVA | `0x20EF960` (`0x1420EF960` at the preferred base) |
| Size | 2218 bytes, 447 instructions |

Signature, at the function's start + 0x0:

```
48 8B C4 F3 0F 11 48 10 55 57 48 8D 68 88 48 81 EC 68 01 00 00
```

```asm
020EF960  48 8B C4                         mov     rax, rsp
020EF963  F3 0F 11 48 10                   movss   dword ptr [rax + 0x10], xmm1
020EF968  55                               push    rbp
020EF969  57                               push    rdi
020EF96A  48 8D 68 88                      lea     rbp, [rax - 0x78]
020EF96E  48 81 EC 68 01 00 00             sub     rsp, 0x168
020EF975  80 B9 D8 04 00 00 00             cmp     byte ptr [rcx + 0x4d8], 0
020EF97C  48 8B F9                         mov     rdi, rcx
020EF97F  0F 29 78 C8                      movaps  xmmword ptr [rax - 0x38], xmm7
020EF983  0F 28 FB                         movaps  xmm7, xmm3
020EF986  44 0F 29 40 B8                   movaps  xmmword ptr [rax - 0x48], xmm8
020EF98B  44 0F 28 C2                      movaps  xmm8, xmm2
020EF98F  44 0F 29 A8 68 FF FF FF          movaps  xmmword ptr [rax - 0x98], xmm13
020EF997  44 0F 28 E9                      movaps  xmm13, xmm1
020EF99B  0F 85 49 08 00 00                jne     0x20f01ea
020EF9A1  48 89 58 18                      mov     qword ptr [rax + 0x18], rbx
020EF9A5  4C 8D 81 30 04 00 00             lea     r8, [rcx + 0x430]
020EF9AC  48 89 70 20                      mov     qword ptr [rax + 0x20], rsi
020EF9B0  48 8D 91 2C 04 00 00             lea     rdx, [rcx + 0x42c]
020EF9B7  4C 89 78 E8                      mov     qword ptr [rax - 0x18], r15
020EF9BB  45 33 FF                         xor     r15d, r15d
020EF9BE  0F 29 70 D8                      movaps  xmmword ptr [rax - 0x28], xmm6
020EF9C2  44 0F 29 48 A8                   movaps  xmmword ptr [rax - 0x58], xmm9
020EF9C7  44 0F 29 50 98                   movaps  xmmword ptr [rax - 0x68], xmm10
020EF9CC  44 0F 29 58 88                   movaps  xmmword ptr [rax - 0x78], xmm11
020EF9D1  44 0F 29 A0 78 FF FF FF          movaps  xmmword ptr [rax - 0x88], xmm12
020EF9D9  44 89 B9 3C 04 00 00             mov     dword ptr [rcx + 0x43c], r15d
020EF9E0  E8 5B 61 00 00                   call    0x20f5b40                                 ; hash 2397508840
020EF9E5  F3 0F 10 35 B3 27 91 02          movss   xmm6, dword ptr [rip + 0x29127b3]         ; .rdata 0x4a021a0, hash 372969045
020EF9ED  F3 44 0F 10 15 9E FA 90 02       movss   xmm10, dword ptr [rip + 0x290fa9e]        ; .rdata 0x49ff494, hash 679281764
020EF9F6  44 38 BF F5 03 00 00             cmp     byte ptr [rdi + 0x3f5], r15b
020EF9FD  74 3D                            je      0x20efa3c
020EF9FF  41 0F 28 C0                      movaps  xmm0, xmm8
020EFA03  0F 54 C6                         andps   xmm0, xmm6
020EFA06  41 0F 2F C2                      comiss  xmm0, xmm10
020EFA0A  77 0C                            ja      0x20efa18
020EFA0C  0F 28 C7                         movaps  xmm0, xmm7
020EFA0F  0F 54 C6                         andps   xmm0, xmm6
020EFA12  41 0F 2F C2                      comiss  xmm0, xmm10
020EFA16  76 24                            jbe     0x20efa3c
020EFA18  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFA1F  48 8B CF                         mov     rcx, rdi
020EFA22  44 88 BF F4 03 00 00             mov     byte ptr [rdi + 0x3f4], r15b
020EFA29  44 88 B8 98 00 00 00             mov     byte ptr [rax + 0x98], r15b
020EFA30  C6 87 0A 04 00 00 01             mov     byte ptr [rdi + 0x40a], 1
020EFA37  E8 D4 53 00 00                   call    0x20f4e10                                 ; hash 3956150870
020EFA3C  45 0F 57 C9                      xorps   xmm9, xmm9
020EFA40  44 38 BF F4 03 00 00             cmp     byte ptr [rdi + 0x3f4], r15b
020EFA47  0F 84 77 01 00 00                je      0x20efbc4
020EFA4D  F3 0F 10 AF 30 04 00 00          movss   xmm5, dword ptr [rdi + 0x430]
020EFA55  F3 0F 10 A7 38 04 00 00          movss   xmm4, dword ptr [rdi + 0x438]
020EFA5D  0F 28 C5                         movaps  xmm0, xmm5
020EFA60  F3 0F 10 15 24 F5 90 02          movss   xmm2, dword ptr [rip + 0x290f524]         ; .rdata 0x49fef8c, hash 682951841
020EFA68  F3 0F 5C C4                      subss   xmm0, xmm4
020EFA6C  F3 0F 10 0D D4 F6 90 02          movss   xmm1, dword ptr [rip + 0x290f6d4]         ; .rdata 0x49ff148, hash 745473421
020EFA74  0F 54 C6                         andps   xmm0, xmm6
020EFA77  0F 2F C2                         comiss  xmm0, xmm2
020EFA7A  77 4E                            ja      0x20efaca
020EFA7C  F3 0F 10 87 2C 04 00 00          movss   xmm0, dword ptr [rdi + 0x42c]
020EFA84  F3 0F 5C 87 34 04 00 00          subss   xmm0, dword ptr [rdi + 0x434]
020EFA8C  0F 54 C6                         andps   xmm0, xmm6
020EFA8F  0F 2F C2                         comiss  xmm0, xmm2
020EFA92  77 3B                            ja      0x20efacf
020EFA94  44 88 BF F4 03 00 00             mov     byte ptr [rdi + 0x3f4], r15b
020EFA9B  44 38 BF F5 03 00 00             cmp     byte ptr [rdi + 0x3f5], r15b
020EFAA2  0F 84 1C 01 00 00                je      0x20efbc4
020EFAA8  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFAAF  48 8B CF                         mov     rcx, rdi
020EFAB2  44 88 B8 98 00 00 00             mov     byte ptr [rax + 0x98], r15b
020EFAB9  C6 87 0A 04 00 00 01             mov     byte ptr [rdi + 0x40a], 1
020EFAC0  E8 4B 53 00 00                   call    0x20f4e10                                 ; hash 3956150870
020EFAC5  E9 FA 00 00 00                   jmp     0x20efbc4
020EFACA  0F 2F C1                         comiss  xmm0, xmm1
020EFACD  77 28                            ja      0x20efaf7
020EFACF  F3 0F 10 97 34 04 00 00          movss   xmm2, dword ptr [rdi + 0x434]
020EFAD7  F3 0F 10 87 2C 04 00 00          movss   xmm0, dword ptr [rdi + 0x42c]
020EFADF  F3 0F 5C C2                      subss   xmm0, xmm2
020EFAE3  0F 54 C6                         andps   xmm0, xmm6
020EFAE6  0F 2F C1                         comiss  xmm0, xmm1
020EFAE9  77 0C                            ja      0x20efaf7
020EFAEB  C7 87 3C 04 00 00 00 00 80 3F    mov     dword ptr [rdi + 0x43c], 0x3f800000
020EFAF5  EB 54                            jmp     0x20efb4b
020EFAF7  41 0F 28 DD                      movaps  xmm3, xmm13
020EFAFB  41 0F 28 CA                      movaps  xmm1, xmm10
020EFAFF  F3 0F 59 9F F0 03 00 00          mulss   xmm3, dword ptr [rdi + 0x3f0]
020EFB07  F3 0F 58 9F 3C 04 00 00          addss   xmm3, dword ptr [rdi + 0x43c]
020EFB0F  F3 41 0F 5F D9                   maxss   xmm3, xmm9
020EFB14  F3 41 0F 5D DA                   minss   xmm3, xmm10
020EFB19  F3 0F 5C CB                      subss   xmm1, xmm3
020EFB1D  F3 0F 59 E3                      mulss   xmm4, xmm3
020EFB21  0F 28 D3                         movaps  xmm2, xmm3
020EFB24  F3 0F 11 9F 3C 04 00 00          movss   dword ptr [rdi + 0x43c], xmm3
020EFB2C  F3 0F 59 97 34 04 00 00          mulss   xmm2, dword ptr [rdi + 0x434]
020EFB34  0F 28 C1                         movaps  xmm0, xmm1
020EFB37  F3 0F 59 CD                      mulss   xmm1, xmm5
020EFB3B  F3 0F 59 87 2C 04 00 00          mulss   xmm0, dword ptr [rdi + 0x42c]
020EFB43  F3 0F 58 E1                      addss   xmm4, xmm1
020EFB47  F3 0F 58 D0                      addss   xmm2, xmm0
020EFB4B  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFB52  F3 0F 11 A0 8C 00 00 00          movss   dword ptr [rax + 0x8c], xmm4
020EFB5A  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFB61  F3 0F 11 90 90 00 00 00          movss   dword ptr [rax + 0x90], xmm2
020EFB69  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFB70  44 89 B8 94 00 00 00             mov     dword ptr [rax + 0x94], r15d
020EFB77  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFB7E  C6 80 98 00 00 00 01             mov     byte ptr [rax + 0x98], 1
020EFB85  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFB8C  C7 40 54 00 00 34 43             mov     dword ptr [rax + 0x54], 0x43340000
020EFB93  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFB9A  C7 40 58 00 00 34 C3             mov     dword ptr [rax + 0x58], 0xc3340000
020EFBA1  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFBA8  C7 40 70 00 00 34 C3             mov     dword ptr [rax + 0x70], 0xc3340000
020EFBAF  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020EFBB6  C7 40 74 00 00 34 43             mov     dword ptr [rax + 0x74], 0x43340000
020EFBBD  C6 87 0A 04 00 00 01             mov     byte ptr [rdi + 0x40a], 1
020EFBC4  44 38 BF F6 03 00 00             cmp     byte ptr [rdi + 0x3f6], r15b
020EFBCB  74 1D                            je      0x20efbea
020EFBCD  44 0F 2F 8F F8 03 00 00          comiss  xmm9, dword ptr [rdi + 0x3f8]
020EFBD5  73 13                            jae     0x20efbea
020EFBD7  0F 28 DF                         movaps  xmm3, xmm7
020EFBDA  41 0F 28 D0                      movaps  xmm2, xmm8
020EFBDE  41 0F 28 CD                      movaps  xmm1, xmm13
020EFBE2  48 8B CF                         mov     rcx, rdi
020EFBE5  E8 C6 3C 00 00                   call    0x20f38b0                                 ; hash 910037916
020EFBEA  45 0F 57 DB                      xorps   xmm11, xmm11
020EFBEE  45 0F 57 E4                      xorps   xmm12, xmm12
020EFBF2  44 38 BD B0 00 00 00             cmp     byte ptr [rbp + 0xb0], r15b
020EFBF9  74 56                            je      0x20efc51
020EFBFB  F3 0F 10 85 A0 00 00 00          movss   xmm0, dword ptr [rbp + 0xa0]
020EFC03  41 0F 2E C1                      ucomiss xmm0, xmm9
020EFC07  75 0E                            jne     0x20efc17
020EFC09  F3 0F 10 85 A8 00 00 00          movss   xmm0, dword ptr [rbp + 0xa8]
020EFC11  41 0F 2E C1                      ucomiss xmm0, xmm9
020EFC15  74 3A                            je      0x20efc51
020EFC17  44 38 BF 09 04 00 00             cmp     byte ptr [rdi + 0x409], r15b
020EFC1E  0F 84 38 03 00 00                je      0x20eff5c
020EFC24  48 8B 47 50                      mov     rax, qword ptr [rdi + 0x50]
020EFC28  48 8B 88 B0 00 00 00             mov     rcx, qword ptr [rax + 0xb0]
020EFC2F  48 85 C9                         test    rcx, rcx
020EFC32  74 11                            je      0x20efc45
020EFC34  0F 10 81 F0 00 00 00             movups  xmm0, xmmword ptr [rcx + 0xf0]
020EFC3B  0F 29 44 24 60                   movaps  xmmword ptr [rsp + 0x60], xmm0
020EFC40  E9 10 03 00 00                   jmp     0x20eff55
020EFC45  0F 28 05 24 17 91 02             movaps  xmm0, xmmword ptr [rip + 0x2911724]       ; .rdata 0x4a01370, hash 3176532114
020EFC4C  E9 04 03 00 00                   jmp     0x20eff55
020EFC51  45 0F 28 D8                      movaps  xmm11, xmm8
020EFC55  44 0F 28 E7                      movaps  xmm12, xmm7
020EFC59  F3 44 0F 59 9F 98 04 00 00       mulss   xmm11, dword ptr [rdi + 0x498]
020EFC62  F3 44 0F 59 A7 9C 04 00 00       mulss   xmm12, dword ptr [rdi + 0x49c]
020EFC6B  44 38 BF 09 04 00 00             cmp     byte ptr [rdi + 0x409], r15b
020EFC72  0F 84 E4 02 00 00                je      0x20eff5c
020EFC78  48 8B 47 50                      mov     rax, qword ptr [rdi + 0x50]
020EFC7C  44 0F 29 B4 24 D0 00 00 00       movaps  xmmword ptr [rsp + 0xd0], xmm14
020EFC85  44 0F 29 BC 24 C0 00 00 00       movaps  xmmword ptr [rsp + 0xc0], xmm15
020EFC8E  48 8B 88 B0 00 00 00             mov     rcx, qword ptr [rax + 0xb0]
020EFC95  48 85 C9                         test    rcx, rcx
020EFC98  74 25                            je      0x20efcbf
020EFC9A  F3 44 0F 10 A9 F0 00 00 00       movss   xmm13, dword ptr [rcx + 0xf0]
020EFCA3  F3 44 0F 10 B1 F4 00 00 00       movss   xmm14, dword ptr [rcx + 0xf4]
020EFCAC  F3 44 0F 10 B9 F8 00 00 00       movss   xmm15, dword ptr [rcx + 0xf8]
020EFCB5  F3 0F 10 A1 FC 00 00 00          movss   xmm4, dword ptr [rcx + 0xfc]
020EFCBD  EB 10                            jmp     0x20efccf
020EFCBF  41 0F 28 E2                      movaps  xmm4, xmm10
020EFCC3  45 0F 57 ED                      xorps   xmm13, xmm13
020EFCC7  45 0F 57 F6                      xorps   xmm14, xmm14
020EFCCB  45 0F 57 FF                      xorps   xmm15, xmm15
020EFCCF  0F 10 87 B0 03 00 00             movups  xmm0, xmmword ptr [rdi + 0x3b0]
020EFCD6  66 0F 3A 40 C0 FF                dpps    xmm0, xmm0, 0xff
020EFCDC  0F 2F 05 95 F1 90 02             comiss  xmm0, dword ptr [rip + 0x290f195]         ; .rdata 0x49fee78, hash 653198378
020EFCE3  F3 44 0F 11 7C 24 38             movss   dword ptr [rsp + 0x38], xmm15
020EFCEA  F3 44 0F 11 74 24 34             movss   dword ptr [rsp + 0x34], xmm14
020EFCF1  F3 44 0F 11 6C 24 30             movss   dword ptr [rsp + 0x30], xmm13
020EFCF8  F3 0F 11 64 24 3C                movss   dword ptr [rsp + 0x3c], xmm4
020EFCFE  76 0A                            jbe     0x20efd0a
020EFD00  41 0F 28 EA                      movaps  xmm5, xmm10
020EFD04  F3 0F 5E E8                      divss   xmm5, xmm0
020EFD08  EB 03                            jmp     0x20efd0d
020EFD0A  0F 57 ED                         xorps   xmm5, xmm5
020EFD0D  F3 0F 10 15 EB 24 91 02          movss   xmm2, dword ptr [rip + 0x29124eb]         ; .rdata 0x4a02200, hash 3086747761
020EFD15  48 8D 8F 20 01 00 00             lea     rcx, [rdi + 0x120]
020EFD1C  F3 0F 10 9F B0 03 00 00          movss   xmm3, dword ptr [rdi + 0x3b0]
020EFD24  48 8D 54 24 60                   lea     rdx, [rsp + 0x60]
020EFD29  F3 0F 10 87 B4 03 00 00          movss   xmm0, dword ptr [rdi + 0x3b4]
020EFD31  0F 57 DA                         xorps   xmm3, xmm2
020EFD34  F3 0F 10 8F B8 03 00 00          movss   xmm1, dword ptr [rdi + 0x3b8]
020EFD3C  0F 57 C2                         xorps   xmm0, xmm2
020EFD3F  48 8B 01                         mov     rax, qword ptr [rcx]
020EFD42  0F 57 CA                         xorps   xmm1, xmm2
020EFD45  F3 0F 10 97 BC 03 00 00          movss   xmm2, dword ptr [rdi + 0x3bc]
020EFD4D  44 0F 28 C5                      movaps  xmm8, xmm5
020EFD51  0F C6 DB E1                      shufps  xmm3, xmm3, 0xe1
020EFD55  F3 0F 10 D8                      movss   xmm3, xmm0
020EFD59  45 0F C6 C0 00                   shufps  xmm8, xmm8, 0
020EFD5E  0F C6 DB C6                      shufps  xmm3, xmm3, 0xc6
020EFD62  F3 0F 10 D9                      movss   xmm3, xmm1
020EFD66  0F C6 DB 27                      shufps  xmm3, xmm3, 0x27
020EFD6A  F3 0F 10 DA                      movss   xmm3, xmm2
020EFD6E  0F C6 DB 39                      shufps  xmm3, xmm3, 0x39
020EFD72  44 0F 59 C3                      mulps   xmm8, xmm3
020EFD76  0F 29 5C 24 40                   movaps  xmmword ptr [rsp + 0x40], xmm3
020EFD7B  41 0F 28 C8                      movaps  xmm1, xmm8
020EFD7F  41 0F 28 E8                      movaps  xmm5, xmm8
020EFD83  F3 0F 59 EC                      mulss   xmm5, xmm4
020EFD87  41 0F 28 F8                      movaps  xmm7, xmm8
020EFD8B  41 0F C6 F8 FF                   shufps  xmm7, xmm8, 0xff
020EFD90  41 0F 28 E0                      movaps  xmm4, xmm8
020EFD94  0F 28 C7                         movaps  xmm0, xmm7
020EFD97  41 0F C6 E0 55                   shufps  xmm4, xmm8, 0x55
020EFD9C  F3 41 0F 59 C5                   mulss   xmm0, xmm13
020EFDA1  0F 28 D7                         movaps  xmm2, xmm7
020EFDA4  F3 41 0F 59 CF                   mulss   xmm1, xmm15
020EFDA9  0F 28 DC                         movaps  xmm3, xmm4
020EFDAC  F3 0F 59 5C 24 3C                mulss   xmm3, dword ptr [rsp + 0x3c]
020EFDB2  F3 0F 58 E8                      addss   xmm5, xmm0
020EFDB6  F3 41 0F 59 D7                   mulss   xmm2, xmm15
020EFDBB  41 0F 28 F0                      movaps  xmm6, xmm8
020EFDBF  41 0F C6 F0 AA                   shufps  xmm6, xmm8, 0xaa
020EFDC4  0F 28 C6                         movaps  xmm0, xmm6
020EFDC7  F3 41 0F 59 C6                   mulss   xmm0, xmm14
020EFDCC  F3 0F 58 E8                      addss   xmm5, xmm0
020EFDD0  0F 28 C4                         movaps  xmm0, xmm4
020EFDD3  F3 41 0F 59 C7                   mulss   xmm0, xmm15
020EFDD8  F3 0F 5C E8                      subss   xmm5, xmm0
020EFDDC  0F 28 C7                         movaps  xmm0, xmm7
020EFDDF  F3 0F 59 7C 24 3C                mulss   xmm7, dword ptr [rsp + 0x3c]
020EFDE5  F3 41 0F 59 C6                   mulss   xmm0, xmm14
020EFDEA  F3 0F 11 6C 24 50                movss   dword ptr [rsp + 0x50], xmm5
020EFDF0  F3 0F 58 D8                      addss   xmm3, xmm0
020EFDF4  0F 28 C6                         movaps  xmm0, xmm6
020EFDF7  F3 41 0F 59 C5                   mulss   xmm0, xmm13
020EFDFC  F3 0F 58 D9                      addss   xmm3, xmm1
020EFE00  0F 28 CC                         movaps  xmm1, xmm4
020EFE03  F3 41 0F 59 CD                   mulss   xmm1, xmm13
020EFE08  F3 41 0F 59 E6                   mulss   xmm4, xmm14
020EFE0D  F3 0F 5C D8                      subss   xmm3, xmm0
020EFE11  0F 28 C6                         movaps  xmm0, xmm6
020EFE14  F3 0F 59 44 24 3C                mulss   xmm0, dword ptr [rsp + 0x3c]
020EFE1A  F3 41 0F 59 F7                   mulss   xmm6, xmm15
020EFE1F  F3 0F 58 D0                      addss   xmm2, xmm0
020EFE23  F3 0F 11 5C 24 54                movss   dword ptr [rsp + 0x54], xmm3
020EFE29  41 0F 28 C0                      movaps  xmm0, xmm8
020EFE2D  F3 45 0F 59 C5                   mulss   xmm8, xmm13
020EFE32  F3 41 0F 59 C6                   mulss   xmm0, xmm14
020EFE37  F3 41 0F 5C F8                   subss   xmm7, xmm8
020EFE3C  F3 0F 58 D1                      addss   xmm2, xmm1
020EFE40  F3 0F 5C FC                      subss   xmm7, xmm4
020EFE44  F3 0F 5C D0                      subss   xmm2, xmm0
020EFE48  F3 0F 5C FE                      subss   xmm7, xmm6
020EFE4C  F3 0F 11 54 24 58                movss   dword ptr [rsp + 0x58], xmm2
020EFE52  F3 0F 11 7C 24 5C                movss   dword ptr [rsp + 0x5c], xmm7
020EFE58  FF 50 30                         call    qword ptr [rax + 0x30]
020EFE5B  0F 28 44 24 60                   movaps  xmm0, xmmword ptr [rsp + 0x60]
020EFE60  44 0F 28 BC 24 C0 00 00 00       movaps  xmm15, xmmword ptr [rsp + 0xc0]
020EFE69  44 0F 28 B4 24 D0 00 00 00       movaps  xmm14, xmmword ptr [rsp + 0xd0]
020EFE72  66 0F 3A 40 C0 FF                dpps    xmm0, xmm0, 0xff
020EFE78  0F 2F 05 F9 EF 90 02             comiss  xmm0, dword ptr [rip + 0x290eff9]         ; .rdata 0x49fee78, hash 653198378
020EFE7F  76 07                            jbe     0x20efe88
020EFE81  F3 44 0F 5E D0                   divss   xmm10, xmm0
020EFE86  EB 04                            jmp     0x20efe8c
020EFE88  45 0F 57 D2                      xorps   xmm10, xmm10
020EFE8C  F3 0F 10 15 6C 23 91 02          movss   xmm2, dword ptr [rip + 0x291236c]         ; .rdata 0x4a02200, hash 3086747761
020EFE94  4C 8D 44 24 50                   lea     r8, [rsp + 0x50]
020EFE99  F3 0F 10 64 24 60                movss   xmm4, dword ptr [rsp + 0x60]
020EFE9F  48 8D 54 24 70                   lea     rdx, [rsp + 0x70]
020EFEA4  F3 0F 10 44 24 64                movss   xmm0, dword ptr [rsp + 0x64]
020EFEAA  48 8D 4C 24 40                   lea     rcx, [rsp + 0x40]
020EFEAF  F3 0F 10 4C 24 68                movss   xmm1, dword ptr [rsp + 0x68]
020EFEB5  0F 57 E2                         xorps   xmm4, xmm2
020EFEB8  0F C6 E4 E1                      shufps  xmm4, xmm4, 0xe1
020EFEBC  0F 57 C2                         xorps   xmm0, xmm2
020EFEBF  F3 0F 10 E0                      movss   xmm4, xmm0
020EFEC3  0F 57 CA                         xorps   xmm1, xmm2
020EFEC6  F3 0F 10 54 24 6C                movss   xmm2, dword ptr [rsp + 0x6c]
020EFECC  41 0F 28 DA                      movaps  xmm3, xmm10
020EFED0  0F C6 E4 C6                      shufps  xmm4, xmm4, 0xc6
020EFED4  F3 0F 10 E1                      movss   xmm4, xmm1
020EFED8  0F C6 DB 00                      shufps  xmm3, xmm3, 0
020EFEDC  0F C6 E4 27                      shufps  xmm4, xmm4, 0x27
020EFEE0  F3 0F 10 E2                      movss   xmm4, xmm2
020EFEE4  0F C6 E4 39                      shufps  xmm4, xmm4, 0x39
020EFEE8  0F 59 DC                         mulps   xmm3, xmm4
020EFEEB  0F 29 64 24 40                   movaps  xmmword ptr [rsp + 0x40], xmm4
020EFEF0  0F 29 5C 24 40                   movaps  xmmword ptr [rsp + 0x40], xmm3
020EFEF5  E8 16 5A 1E FE                   call    0x2d5910                                  ; hash 139004986, 3674475275
020EFEFA  48 8B C8                         mov     rcx, rax
020EFEFD  4C 8D 44 24 60                   lea     r8, [rsp + 0x60]
020EFF02  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
020EFF07  E8 04 5A 1E FE                   call    0x2d5910                                  ; hash 139004986, 3674475275
020EFF0C  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
020EFF11  48 8D 4C 24 40                   lea     rcx, [rsp + 0x40]
020EFF16  0F 10 00                         movups  xmm0, xmmword ptr [rax]
020EFF19  0F 29 44 24 40                   movaps  xmmword ptr [rsp + 0x40], xmm0
020EFF1E  E8 0D 58 1F FE                   call    0x2e5730                                  ; hash 971707347
020EFF23  F3 44 0F 10 AD 88 00 00 00       movss   xmm13, dword ptr [rbp + 0x88]
020EFF2C  F3 0F 10 40 08                   movss   xmm0, dword ptr [rax + 8]
020EFF31  F3 0F 59 87 98 04 00 00          mulss   xmm0, dword ptr [rdi + 0x498]
020EFF39  F3 0F 10 48 04                   movss   xmm1, dword ptr [rax + 4]
020EFF3E  F3 0F 59 8F 9C 04 00 00          mulss   xmm1, dword ptr [rdi + 0x49c]
020EFF46  F3 44 0F 5C D8                   subss   xmm11, xmm0
020EFF4B  0F 28 44 24 30                   movaps  xmm0, xmmword ptr [rsp + 0x30]
020EFF50  F3 44 0F 5C E1                   subss   xmm12, xmm1
020EFF55  0F 11 87 B0 03 00 00             movups  xmmword ptr [rdi + 0x3b0], xmm0
020EFF5C  4C 8B 47 50                      mov     r8, qword ptr [rdi + 0x50]
020EFF60  44 0F 28 94 24 10 01 00 00       movaps  xmm10, xmmword ptr [rsp + 0x110]
020EFF69  0F 28 B4 24 50 01 00 00          movaps  xmm6, xmmword ptr [rsp + 0x150]
020EFF71  49 8B 80 B8 00 00 00             mov     rax, qword ptr [r8 + 0xb8]
020EFF78  48 8B 48 10                      mov     rcx, qword ptr [rax + 0x10]
020EFF7C  0F B6 41 40                      movzx   eax, byte ptr [rcx + 0x40]
020EFF80  2C 02                            sub     al, 2
020EFF82  3C 01                            cmp     al, 1
020EFF84  0F 87 96 01 00 00                ja      0x20f0120
020EFF8A  49 8B 40 30                      mov     rax, qword ptr [r8 + 0x30]
020EFF8E  48 8B 77 58                      mov     rsi, qword ptr [rdi + 0x58]
020EFF92  48 85 C0                         test    rax, rax
020EFF95  75 0C                            jne     0x20effa3
020EFF97  49 8B 00                         mov     rax, qword ptr [r8]
020EFF9A  49 8B C8                         mov     rcx, r8
020EFF9D  FF 10                            call    qword ptr [rax]
020EFF9F  4C 8B 47 50                      mov     r8, qword ptr [rdi + 0x50]
020EFFA3  48 8B 15 D6 D2 ED 02             mov     rdx, qword ptr [rip + 0x2edd2d6]          ; .data 0x4fcd280, hash 3650425387
020EFFAA  48 8B C8                         mov     rcx, rax
020EFFAD  4D 8B 88 B8 00 00 00             mov     r9, qword ptr [r8 + 0xb8]
020EFFB4  E8 17 56 21 FE                   call    0x3055d0                                  ; hash 3847883720
020EFFB9  84 C0                            test    al, al
020EFFBB  0F 84 49 01 00 00                je      0x20f010a
020EFFC1  49 8B 49 10                      mov     rcx, qword ptr [r9 + 0x10]
020EFFC5  0F B6 41 40                      movzx   eax, byte ptr [rcx + 0x40]
020EFFC9  3C 03                            cmp     al, 3
020EFFCB  75 1A                            jne     0x20effe7
020EFFCD  0F 10 46 20                      movups  xmm0, xmmword ptr [rsi + 0x20]
020EFFD1  C7 87 94 04 00 00 00 00 80 3F    mov     dword ptr [rdi + 0x494], 0x3f800000
020EFFDB  0F 11 87 84 04 00 00             movups  xmmword ptr [rdi + 0x484], xmm0
020EFFE2  E9 39 01 00 00                   jmp     0x20f0120
020EFFE7  3C 02                            cmp     al, 2
020EFFE9  0F 85 31 01 00 00                jne     0x20f0120
020EFFEF  0F B6 41 41                      movzx   eax, byte ptr [rcx + 0x41]
020EFFF3  41 38 80 55 01 00 00             cmp     byte ptr [r8 + 0x155], al
020EFFFA  0F 85 20 01 00 00                jne     0x20f0120
020F0000  48 8D 56 20                      lea     rdx, [rsi + 0x20]
020F0004  48 8B CF                         mov     rcx, rdi
020F0007  E8 A4 51 00 00                   call    0x20f51b0                                 ; hash 2815957340
020F000C  44 38 3D F1 13 55 03             cmp     byte ptr [rip + 0x35513f1], r15b          ; .data 0x5641404, hash 1923158871
020F0013  48 BB C3 D3 BC EB EA 25 B9 94    movabs  rbx, 0x94b925eaebbcd3c3
020F001D  F3 0F 10 46 24                   movss   xmm0, dword ptr [rsi + 0x24]
020F0022  F3 0F 10 4E 2C                   movss   xmm1, dword ptr [rsi + 0x2c]
020F0027  F3 0F 11 44 24 30                movss   dword ptr [rsp + 0x30], xmm0
020F002D  F3 0F 10 46 20                   movss   xmm0, dword ptr [rsi + 0x20]
020F0032  F3 0F 11 4C 24 34                movss   dword ptr [rsp + 0x34], xmm1
020F0038  F3 0F 10 4E 28                   movss   xmm1, dword ptr [rsi + 0x28]
020F003D  F3 0F 11 85 80 00 00 00          movss   dword ptr [rbp + 0x80], xmm0
020F0045  F3 0F 11 8D 84 00 00 00          movss   dword ptr [rbp + 0x84], xmm1
020F004D  75 3E                            jne     0x20f008d
020F004F  48 8D 0D CA C8 6F 02             lea     rcx, [rip + 0x26fc8ca]                    ; .rdata 0x47ec920, hash 618729096
020F0056  49 8B C7                         mov     rax, r15
020F0059  48 89 4C 24 50                   mov     qword ptr [rsp + 0x50], rcx
020F005E  66 90                            nop
020F0060  48 FF C0                         inc     rax
020F0063  44 38 3C 08                      cmp     byte ptr [rax + rcx], r15b
020F0067  75 F7                            jne     0x20f0060
020F0069  F2 0F 10 44 24 50                movsd   xmm0, qword ptr [rsp + 0x50]
020F006F  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
020F0074  48 8B CB                         mov     rcx, rbx
020F0077  F2 0F 11 44 24 50                movsd   qword ptr [rsp + 0x50], xmm0
020F007D  89 44 24 58                      mov     dword ptr [rsp + 0x58], eax
020F0081  E8 BA C5 1A FE                   call    0x29c640                                  ; hash 90379021
020F0086  C6 05 77 13 55 03 01             mov     byte ptr [rip + 0x3551377], 1             ; .data 0x5641404, hash 1923158871
020F008D  E8 EE 53 4C FE                   call    0x5b5480                                  ; hash 2751140061
020F0092  48 89 44 24 70                   mov     qword ptr [rsp + 0x70], rax
020F0097  48 8D 85 80 00 00 00             lea     rax, [rbp + 0x80]
020F009E  48 89 44 24 78                   mov     qword ptr [rsp + 0x78], rax
020F00A3  E8 D8 53 4C FE                   call    0x5b5480                                  ; hash 2751140061
020F00A8  48 89 45 80                      mov     qword ptr [rbp - 0x80], rax
020F00AC  48 8B CE                         mov     rcx, rsi
020F00AF  44 89 7C 24 58                   mov     dword ptr [rsp + 0x58], r15d
020F00B4  48 8D 44 24 30                   lea     rax, [rsp + 0x30]
020F00B9  48 89 45 88                      mov     qword ptr [rbp - 0x78], rax
020F00BD  48 8B 46 08                      mov     rax, qword ptr [rsi + 8]
020F00C1  48 8B 50 10                      mov     rdx, qword ptr [rax + 0x10]
020F00C5  48 8B 42 08                      mov     rax, qword ptr [rdx + 8]
020F00C9  48 8B 50 68                      mov     rdx, qword ptr [rax + 0x68]
020F00CD  48 8B 06                         mov     rax, qword ptr [rsi]
020F00D0  48 89 55 90                      mov     qword ptr [rbp - 0x70], rdx
020F00D4  44 89 7D B0                      mov     dword ptr [rbp - 0x50], r15d
020F00D8  48 89 75 98                      mov     qword ptr [rbp - 0x68], rsi
020F00DC  FF 50 08                         call    qword ptr [rax + 8]
020F00DF  48 8D 54 24 50                   lea     rdx, [rsp + 0x50]
020F00E4  48 89 45 A0                      mov     qword ptr [rbp - 0x60], rax
020F00E8  48 8D 4D A8                      lea     rcx, [rbp - 0x58]
020F00EC  E8 6F 81 36 FE                   call    0x458260                                  ; hash 909840872
020F00F1  41 B9 02 00 00 00                mov     r9d, 2
020F00F7  4C 8D 44 24 70                   lea     r8, [rsp + 0x70]
020F00FC  48 8B D3                         mov     rdx, rbx
020F00FF  48 8D 4D 90                      lea     rcx, [rbp - 0x70]
020F0103  E8 78 A1 37 FE                   call    0x46a280                                  ; hash 2152670476
020F0108  EB 16                            jmp     0x20f0120
020F010A  49 8B 41 10                      mov     rax, qword ptr [r9 + 0x10]
020F010E  80 78 40 03                      cmp     byte ptr [rax + 0x40], 3
020F0112  75 0C                            jne     0x20f0120
020F0114  48 8D 56 20                      lea     rdx, [rsi + 0x20]
020F0118  48 8B CF                         mov     rcx, rdi
020F011B  E8 90 50 00 00                   call    0x20f51b0                                 ; hash 2815957340
020F0120  48 8B 4F 50                      mov     rcx, qword ptr [rdi + 0x50]
020F0124  4C 8B BC 24 60 01 00 00          mov     r15, qword ptr [rsp + 0x160]
020F012C  48 8B B4 24 98 01 00 00          mov     rsi, qword ptr [rsp + 0x198]
020F0134  48 8B 9C 24 90 01 00 00          mov     rbx, qword ptr [rsp + 0x190]
020F013C  48 8B 81 B8 00 00 00             mov     rax, qword ptr [rcx + 0xb8]
020F0143  48 8B 50 10                      mov     rdx, qword ptr [rax + 0x10]
020F0147  80 7A 40 02                      cmp     byte ptr [rdx + 0x40], 2
020F014B  75 10                            jne     0x20f015d
020F014D  0F B6 81 55 01 00 00             movzx   eax, byte ptr [rcx + 0x155]
020F0154  3C FF                            cmp     al, 0xff
020F0156  74 05                            je      0x20f015d
020F0158  3A 42 41                         cmp     al, byte ptr [rdx + 0x41]
020F015B  75 72                            jne     0x20f01cf
020F015D  44 0F 2F 8F B8 04 00 00          comiss  xmm9, dword ptr [rdi + 0x4b8]
020F0165  72 68                            jb      0x20f01cf
020F0167  80 BD B0 00 00 00 00             cmp     byte ptr [rbp + 0xb0], 0
020F016E  F3 0F 10 8D A0 00 00 00          movss   xmm1, dword ptr [rbp + 0xa0]
020F0176  F3 0F 10 85 A8 00 00 00          movss   xmm0, dword ptr [rbp + 0xa8]
020F017E  74 15                            je      0x20f0195
020F0180  41 0F 2E C9                      ucomiss xmm1, xmm9
020F0184  75 06                            jne     0x20f018c
020F0186  41 0F 2E C1                      ucomiss xmm0, xmm9
020F018A  74 09                            je      0x20f0195
020F018C  F3 44 0F 10 0D C7 F6 90 02       movss   xmm9, dword ptr [rip + 0x290f6c7]         ; .rdata 0x49ff85c, hash 653132842
020F0195  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020F019C  41 0F 28 DC                      movaps  xmm3, xmm12
020F01A0  F3 0F 11 44 24 28                movss   dword ptr [rsp + 0x28], xmm0
020F01A6  41 0F 28 D3                      movaps  xmm2, xmm11
020F01AA  F3 0F 11 4C 24 20                movss   dword ptr [rsp + 0x20], xmm1
020F01B0  48 8B CF                         mov     rcx, rdi
020F01B3  41 0F 28 CD                      movaps  xmm1, xmm13
020F01B7  F3 44 0F 11 48 78                movss   dword ptr [rax + 0x78], xmm9
020F01BD  48 8B 87 60 03 00 00             mov     rax, qword ptr [rdi + 0x360]
020F01C4  F3 44 0F 11 48 7C                movss   dword ptr [rax + 0x7c], xmm9
020F01CA  E8 31 3D 00 00                   call    0x20f3f00                                 ; hash 3206811957
020F01CF  44 0F 28 9C 24 00 01 00 00       movaps  xmm11, xmmword ptr [rsp + 0x100]
020F01D8  44 0F 28 8C 24 20 01 00 00       movaps  xmm9, xmmword ptr [rsp + 0x120]
020F01E1  44 0F 28 A4 24 F0 00 00 00       movaps  xmm12, xmmword ptr [rsp + 0xf0]
020F01EA  4C 8D 9C 24 68 01 00 00          lea     r11, [rsp + 0x168]
020F01F2  41 0F 28 7B D8                   movaps  xmm7, xmmword ptr [r11 - 0x28]
020F01F7  45 0F 28 43 C8                   movaps  xmm8, xmmword ptr [r11 - 0x38]
020F01FC  45 0F 28 AB 78 FF FF FF          movaps  xmm13, xmmword ptr [r11 - 0x88]
020F0204  49 8B E3                         mov     rsp, r11
020F0207  5F                               pop     rdi
020F0208  5D                               pop     rbp
020F0209  C3                               ret
```

### kUpdateLookHash

The caller of Rotate for the player: applies the look input of the current frame. Hooked.

| | |
|---|---|
| Source | `native\src\View.cpp:27` |
| Hash | 4250476093 |
| Secondary hash | `fa9818b46f1c817c50548266f6227a05921f81082323020eb11834d94768f463` |
| Address list | `0001:036bc060` |
| RVA | `0x36BD060` (`0x1436BD060` at the preferred base) |
| Size | 3326 bytes, 767 instructions |

Signature, at the function's start + 0x0:

```
40 55 53 56 57 41 57 48 8D AC 24 ?? ?? ?? ?? 48 81 EC F0 02 00 00
```

```asm
036BD060  40 55                            push    rbp
036BD062  53                               push    rbx
036BD063  56                               push    rsi
036BD064  57                               push    rdi
036BD065  41 57                            push    r15
036BD067  48 8D AC 24 10 FE FF FF          lea     rbp, [rsp - 0x1f0]
036BD06F  48 81 EC F0 02 00 00             sub     rsp, 0x2f0
036BD076  33 FF                            xor     edi, edi
036BD078  4C 8B FA                         mov     r15, rdx
036BD07B  48 8B F1                         mov     rsi, rcx
036BD07E  48 39 79 50                      cmp     qword ptr [rcx + 0x50], rdi
036BD082  75 41                            jne     0x36bd0c5
036BD084  48 8B 5A 10                      mov     rbx, qword ptr [rdx + 0x10]
036BD088  B9 B0 00 00 00                   mov     ecx, 0xb0
036BD08D  E8 FE 6D CD FE                   call    0x2393e90                                 ; hash 568794752
036BD092  48 8B D3                         mov     rdx, rbx
036BD095  48 8B C8                         mov     rcx, rax
036BD098  E8 E3 4F E8 FE                   call    0x2542080                                 ; hash 3730968990
036BD09D  48 8B 4E 50                      mov     rcx, qword ptr [rsi + 0x50]
036BD0A1  48 89 8D 38 02 00 00             mov     qword ptr [rbp + 0x238], rcx
036BD0A8  48 8D 8D 38 02 00 00             lea     rcx, [rbp + 0x238]
036BD0AF  48 89 7D 70                      mov     qword ptr [rbp + 0x70], rdi
036BD0B3  48 89 46 50                      mov     qword ptr [rsi + 0x50], rax
036BD0B7  E8 54 6D CD FE                   call    0x2393e10                                 ; hash 982790216
036BD0BC  48 8D 4D 70                      lea     rcx, [rbp + 0x70]
036BD0C0  E8 4B 6D CD FE                   call    0x2393e10                                 ; hash 982790216
036BD0C5  48 39 7E 78                      cmp     qword ptr [rsi + 0x78], rdi
036BD0C9  0F 85 DD 00 00 00                jne     0x36bd1ac
036BD0CF  49 8B 4F 18                      mov     rcx, qword ptr [r15 + 0x18]
036BD0D3  48 8B 15 16 D6 90 01             mov     rdx, qword ptr [rip + 0x190d616]          ; .data 0x4fca6f0, hash 4202043212
036BD0DA  48 8B 01                         mov     rax, qword ptr [rcx]
036BD0DD  FF 50 08                         call    qword ptr [rax + 8]
036BD0E0  4C 8B C0                         mov     r8, rax
036BD0E3  0F 57 C0                         xorps   xmm0, xmm0
036BD0E6  48 85 C0                         test    rax, rax
036BD0E9  74 73                            je      0x36bd15e
036BD0EB  48 8B 40 10                      mov     rax, qword ptr [rax + 0x10]
036BD0EF  66 0F 7F 45 D0                   movdqa  xmmword ptr [rbp - 0x30], xmm0
036BD0F4  48 85 C0                         test    rax, rax
036BD0F7  74 49                            je      0x36bd142
036BD0F9  8B 00                            mov     eax, dword ptr [rax]
036BD0FB  85 C0                            test    eax, eax
036BD0FD  74 18                            je      0x36bd117
036BD0FF  90                               nop
036BD100  49 8B 50 10                      mov     rdx, qword ptr [r8 + 0x10]
036BD104  8D 48 01                         lea     ecx, [rax + 1]
036BD107  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BD10B  74 1E                            je      0x36bd12b
036BD10D  49 8B 40 10                      mov     rax, qword ptr [r8 + 0x10]
036BD111  8B 00                            mov     eax, dword ptr [rax]
036BD113  85 C0                            test    eax, eax
036BD115  75 E9                            jne     0x36bd100
036BD117  0F 28 45 D0                      movaps  xmm0, xmmword ptr [rbp - 0x30]
036BD11B  48 8D 4D D0                      lea     rcx, [rbp - 0x30]
036BD11F  66 0F 7F 45 90                   movdqa  xmmword ptr [rbp - 0x70], xmm0
036BD124  E8 B7 BC BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD129  EB 38                            jmp     0x36bd163
036BD12B  49 8B 48 10                      mov     rcx, qword ptr [r8 + 0x10]
036BD12F  49 8B 40 08                      mov     rax, qword ptr [r8 + 8]
036BD133  48 89 4D D8                      mov     qword ptr [rbp - 0x28], rcx
036BD137  48 89 45 D0                      mov     qword ptr [rbp - 0x30], rax
036BD13B  66 0F 6F 45 D0                   movdqa  xmm0, xmmword ptr [rbp - 0x30]
036BD140  EB 04                            jmp     0x36bd146
036BD142  48 8B 4D D8                      mov     rcx, qword ptr [rbp - 0x28]
036BD146  66 0F 7F 45 90                   movdqa  xmmword ptr [rbp - 0x70], xmm0
036BD14B  48 85 C9                         test    rcx, rcx
036BD14E  74 03                            je      0x36bd153
036BD150  F0 FF 01                         lock inc dword ptr [rcx]
036BD153  48 8D 4D D0                      lea     rcx, [rbp - 0x30]
036BD157  E8 84 BC BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD15C  EB 05                            jmp     0x36bd163
036BD15E  66 0F 7F 45 90                   movdqa  xmmword ptr [rbp - 0x70], xmm0
036BD163  48 8B 86 80 00 00 00             mov     rax, qword ptr [rsi + 0x80]
036BD16A  48 8B 4D 98                      mov     rcx, qword ptr [rbp - 0x68]
036BD16E  48 8B 55 90                      mov     rdx, qword ptr [rbp - 0x70]
036BD172  48 89 85 B0 00 00 00             mov     qword ptr [rbp + 0xb0], rax
036BD179  48 8B 46 78                      mov     rax, qword ptr [rsi + 0x78]
036BD17D  48 89 8E 80 00 00 00             mov     qword ptr [rsi + 0x80], rcx
036BD184  48 8D 8D A8 00 00 00             lea     rcx, [rbp + 0xa8]
036BD18B  48 89 85 A8 00 00 00             mov     qword ptr [rbp + 0xa8], rax
036BD192  48 89 7D 98                      mov     qword ptr [rbp - 0x68], rdi
036BD196  48 89 7D 90                      mov     qword ptr [rbp - 0x70], rdi
036BD19A  48 89 56 78                      mov     qword ptr [rsi + 0x78], rdx
036BD19E  E8 3D BC BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD1A3  48 8D 4D 90                      lea     rcx, [rbp - 0x70]
036BD1A7  E8 34 BC BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD1AC  48 8B 4E 68                      mov     rcx, qword ptr [rsi + 0x68]
036BD1B0  48 85 C9                         test    rcx, rcx
036BD1B3  0F 85 E1 00 00 00                jne     0x36bd29a
036BD1B9  49 8B 4F 18                      mov     rcx, qword ptr [r15 + 0x18]
036BD1BD  48 8B 15 6C 90 90 01             mov     rdx, qword ptr [rip + 0x190906c]          ; .data 0x4fc6230, hash 1713312964
036BD1C4  48 8B 01                         mov     rax, qword ptr [rcx]
036BD1C7  FF 50 08                         call    qword ptr [rax + 8]
036BD1CA  4C 8B C0                         mov     r8, rax
036BD1CD  0F 57 C0                         xorps   xmm0, xmm0
036BD1D0  48 85 C0                         test    rax, rax
036BD1D3  74 79                            je      0x36bd24e
036BD1D5  48 8B 40 10                      mov     rax, qword ptr [rax + 0x10]
036BD1D9  66 0F 7F 45 E0                   movdqa  xmmword ptr [rbp - 0x20], xmm0
036BD1DE  48 85 C0                         test    rax, rax
036BD1E1  74 4F                            je      0x36bd232
036BD1E3  8B 00                            mov     eax, dword ptr [rax]
036BD1E5  85 C0                            test    eax, eax
036BD1E7  74 1E                            je      0x36bd207
036BD1E9  0F 1F 80 00 00 00 00             nop     dword ptr [rax]
036BD1F0  49 8B 50 10                      mov     rdx, qword ptr [r8 + 0x10]
036BD1F4  8D 48 01                         lea     ecx, [rax + 1]
036BD1F7  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BD1FB  74 1E                            je      0x36bd21b
036BD1FD  49 8B 40 10                      mov     rax, qword ptr [r8 + 0x10]
036BD201  8B 00                            mov     eax, dword ptr [rax]
036BD203  85 C0                            test    eax, eax
036BD205  75 E9                            jne     0x36bd1f0
036BD207  0F 28 45 E0                      movaps  xmm0, xmmword ptr [rbp - 0x20]
036BD20B  48 8D 4D E0                      lea     rcx, [rbp - 0x20]
036BD20F  66 0F 7F 45 A0                   movdqa  xmmword ptr [rbp - 0x60], xmm0
036BD214  E8 C7 BB BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD219  EB 38                            jmp     0x36bd253
036BD21B  49 8B 48 10                      mov     rcx, qword ptr [r8 + 0x10]
036BD21F  49 8B 40 08                      mov     rax, qword ptr [r8 + 8]
036BD223  48 89 4D E8                      mov     qword ptr [rbp - 0x18], rcx
036BD227  48 89 45 E0                      mov     qword ptr [rbp - 0x20], rax
036BD22B  66 0F 6F 45 E0                   movdqa  xmm0, xmmword ptr [rbp - 0x20]
036BD230  EB 04                            jmp     0x36bd236
036BD232  48 8B 4D E8                      mov     rcx, qword ptr [rbp - 0x18]
036BD236  66 0F 7F 45 A0                   movdqa  xmmword ptr [rbp - 0x60], xmm0
036BD23B  48 85 C9                         test    rcx, rcx
036BD23E  74 03                            je      0x36bd243
036BD240  F0 FF 01                         lock inc dword ptr [rcx]
036BD243  48 8D 4D E0                      lea     rcx, [rbp - 0x20]
036BD247  E8 94 BB BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD24C  EB 05                            jmp     0x36bd253
036BD24E  66 0F 7F 45 A0                   movdqa  xmmword ptr [rbp - 0x60], xmm0
036BD253  48 8B 46 70                      mov     rax, qword ptr [rsi + 0x70]
036BD257  48 8B 4D A8                      mov     rcx, qword ptr [rbp - 0x58]
036BD25B  48 8B 55 A0                      mov     rdx, qword ptr [rbp - 0x60]
036BD25F  48 89 85 C0 00 00 00             mov     qword ptr [rbp + 0xc0], rax
036BD266  48 8B 46 68                      mov     rax, qword ptr [rsi + 0x68]
036BD26A  48 89 4E 70                      mov     qword ptr [rsi + 0x70], rcx
036BD26E  48 8D 8D B8 00 00 00             lea     rcx, [rbp + 0xb8]
036BD275  48 89 85 B8 00 00 00             mov     qword ptr [rbp + 0xb8], rax
036BD27C  48 89 7D A8                      mov     qword ptr [rbp - 0x58], rdi
036BD280  48 89 7D A0                      mov     qword ptr [rbp - 0x60], rdi
036BD284  48 89 56 68                      mov     qword ptr [rsi + 0x68], rdx
036BD288  E8 53 BB BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD28D  48 8D 4D A0                      lea     rcx, [rbp - 0x60]
036BD291  E8 4A BB BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD296  48 8B 4E 68                      mov     rcx, qword ptr [rsi + 0x68]
036BD29A  48 8B 01                         mov     rax, qword ptr [rcx]
036BD29D  FF 90 40 03 00 00                call    qword ptr [rax + 0x340]
036BD2A3  48 39 7E 58                      cmp     qword ptr [rsi + 0x58], rdi
036BD2A7  0F 85 D9 00 00 00                jne     0x36bd386
036BD2AD  49 8B 4F 18                      mov     rcx, qword ptr [r15 + 0x18]
036BD2B1  48 8B 15 00 D4 90 01             mov     rdx, qword ptr [rip + 0x190d400]          ; .data 0x4fca6b8, hash 2987529760
036BD2B8  48 8B 01                         mov     rax, qword ptr [rcx]
036BD2BB  FF 50 08                         call    qword ptr [rax + 8]
036BD2BE  4C 8B C0                         mov     r8, rax
036BD2C1  0F 57 C0                         xorps   xmm0, xmm0
036BD2C4  48 85 C0                         test    rax, rax
036BD2C7  74 75                            je      0x36bd33e
036BD2C9  48 8B 40 10                      mov     rax, qword ptr [rax + 0x10]
036BD2CD  66 0F 7F 45 F0                   movdqa  xmmword ptr [rbp - 0x10], xmm0
036BD2D2  48 85 C0                         test    rax, rax
036BD2D5  74 4B                            je      0x36bd322
036BD2D7  8B 00                            mov     eax, dword ptr [rax]
036BD2D9  85 C0                            test    eax, eax
036BD2DB  74 1A                            je      0x36bd2f7
036BD2DD  0F 1F 00                         nop     dword ptr [rax]
036BD2E0  49 8B 50 10                      mov     rdx, qword ptr [r8 + 0x10]
036BD2E4  8D 48 01                         lea     ecx, [rax + 1]
036BD2E7  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BD2EB  74 1E                            je      0x36bd30b
036BD2ED  49 8B 40 10                      mov     rax, qword ptr [r8 + 0x10]
036BD2F1  8B 00                            mov     eax, dword ptr [rax]
036BD2F3  85 C0                            test    eax, eax
036BD2F5  75 E9                            jne     0x36bd2e0
036BD2F7  0F 28 45 F0                      movaps  xmm0, xmmword ptr [rbp - 0x10]
036BD2FB  48 8D 4D F0                      lea     rcx, [rbp - 0x10]
036BD2FF  66 0F 7F 45 B0                   movdqa  xmmword ptr [rbp - 0x50], xmm0
036BD304  E8 D7 BA BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD309  EB 38                            jmp     0x36bd343
036BD30B  49 8B 48 10                      mov     rcx, qword ptr [r8 + 0x10]
036BD30F  49 8B 40 08                      mov     rax, qword ptr [r8 + 8]
036BD313  48 89 4D F8                      mov     qword ptr [rbp - 8], rcx
036BD317  48 89 45 F0                      mov     qword ptr [rbp - 0x10], rax
036BD31B  66 0F 6F 45 F0                   movdqa  xmm0, xmmword ptr [rbp - 0x10]
036BD320  EB 04                            jmp     0x36bd326
036BD322  48 8B 4D F8                      mov     rcx, qword ptr [rbp - 8]
036BD326  66 0F 7F 45 B0                   movdqa  xmmword ptr [rbp - 0x50], xmm0
036BD32B  48 85 C9                         test    rcx, rcx
036BD32E  74 03                            je      0x36bd333
036BD330  F0 FF 01                         lock inc dword ptr [rcx]
036BD333  48 8D 4D F0                      lea     rcx, [rbp - 0x10]
036BD337  E8 A4 BA BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD33C  EB 05                            jmp     0x36bd343
036BD33E  66 0F 7F 45 B0                   movdqa  xmmword ptr [rbp - 0x50], xmm0
036BD343  48 8B 46 60                      mov     rax, qword ptr [rsi + 0x60]
036BD347  48 8B 4D B8                      mov     rcx, qword ptr [rbp - 0x48]
036BD34B  48 8B 55 B0                      mov     rdx, qword ptr [rbp - 0x50]
036BD34F  48 89 85 D0 00 00 00             mov     qword ptr [rbp + 0xd0], rax
036BD356  48 8B 46 58                      mov     rax, qword ptr [rsi + 0x58]
036BD35A  48 89 4E 60                      mov     qword ptr [rsi + 0x60], rcx
036BD35E  48 8D 8D C8 00 00 00             lea     rcx, [rbp + 0xc8]
036BD365  48 89 85 C8 00 00 00             mov     qword ptr [rbp + 0xc8], rax
036BD36C  48 89 7D B8                      mov     qword ptr [rbp - 0x48], rdi
036BD370  48 89 7D B0                      mov     qword ptr [rbp - 0x50], rdi
036BD374  48 89 56 58                      mov     qword ptr [rsi + 0x58], rdx
036BD378  E8 63 BA BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD37D  48 8D 4D B0                      lea     rcx, [rbp - 0x50]
036BD381  E8 5A BA BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD386  48 39 BE A8 00 00 00             cmp     qword ptr [rsi + 0xa8], rdi
036BD38D  75 69                            jne     0x36bd3f8
036BD38F  49 8B 4F 18                      mov     rcx, qword ptr [r15 + 0x18]
036BD393  48 8D 95 10 01 00 00             lea     rdx, [rbp + 0x110]
036BD39A  E8 61 0A 00 00                   call    0x36bde00                                 ; hash 4266798268
036BD39F  4C 8D 45 78                      lea     r8, [rbp + 0x78]
036BD3A3  48 8B CF                         mov     rcx, rdi
036BD3A6  48 8B D7                         mov     rdx, rdi
036BD3A9  49 3B C0                         cmp     rax, r8
036BD3AC  74 0E                            je      0x36bd3bc
036BD3AE  48 8B 48 08                      mov     rcx, qword ptr [rax + 8]
036BD3B2  48 8B 10                         mov     rdx, qword ptr [rax]
036BD3B5  48 89 78 08                      mov     qword ptr [rax + 8], rdi
036BD3B9  48 89 38                         mov     qword ptr [rax], rdi
036BD3BC  48 8B 86 B0 00 00 00             mov     rax, qword ptr [rsi + 0xb0]
036BD3C3  48 89 85 80 00 00 00             mov     qword ptr [rbp + 0x80], rax
036BD3CA  48 8B 86 A8 00 00 00             mov     rax, qword ptr [rsi + 0xa8]
036BD3D1  48 89 8E B0 00 00 00             mov     qword ptr [rsi + 0xb0], rcx
036BD3D8  48 8D 4D 78                      lea     rcx, [rbp + 0x78]
036BD3DC  48 89 45 78                      mov     qword ptr [rbp + 0x78], rax
036BD3E0  48 89 96 A8 00 00 00             mov     qword ptr [rsi + 0xa8], rdx
036BD3E7  E8 F4 B9 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD3EC  48 8D 8D 10 01 00 00             lea     rcx, [rbp + 0x110]
036BD3F3  E8 E8 B9 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD3F8  48 8B 8E 88 00 00 00             mov     rcx, qword ptr [rsi + 0x88]
036BD3FF  48 85 C9                         test    rcx, rcx
036BD402  75 7E                            jne     0x36bd482
036BD404  49 8B 4F 18                      mov     rcx, qword ptr [r15 + 0x18]
036BD408  48 8D 95 20 01 00 00             lea     rdx, [rbp + 0x120]
036BD40F  E8 8C B2 48 FE                   call    0x1b486a0                                 ; hash 4176160206
036BD414  4C 8D 85 88 00 00 00             lea     r8, [rbp + 0x88]
036BD41B  48 8B CF                         mov     rcx, rdi
036BD41E  48 8B D7                         mov     rdx, rdi
036BD421  49 3B C0                         cmp     rax, r8
036BD424  74 0E                            je      0x36bd434
036BD426  48 8B 48 08                      mov     rcx, qword ptr [rax + 8]
036BD42A  48 8B 10                         mov     rdx, qword ptr [rax]
036BD42D  48 89 78 08                      mov     qword ptr [rax + 8], rdi
036BD431  48 89 38                         mov     qword ptr [rax], rdi
036BD434  48 8B 86 90 00 00 00             mov     rax, qword ptr [rsi + 0x90]
036BD43B  48 89 85 90 00 00 00             mov     qword ptr [rbp + 0x90], rax
036BD442  48 8B 86 88 00 00 00             mov     rax, qword ptr [rsi + 0x88]
036BD449  48 89 8E 90 00 00 00             mov     qword ptr [rsi + 0x90], rcx
036BD450  48 8D 8D 88 00 00 00             lea     rcx, [rbp + 0x88]
036BD457  48 89 85 88 00 00 00             mov     qword ptr [rbp + 0x88], rax
036BD45E  48 89 96 88 00 00 00             mov     qword ptr [rsi + 0x88], rdx
036BD465  E8 76 B9 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD46A  48 8D 8D 20 01 00 00             lea     rcx, [rbp + 0x120]
036BD471  E8 6A B9 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD476  48 8B 8E 88 00 00 00             mov     rcx, qword ptr [rsi + 0x88]
036BD47D  48 85 C9                         test    rcx, rcx
036BD480  74 11                            je      0x36bd493
036BD482  48 8B 01                         mov     rax, qword ptr [rcx]
036BD485  FF 90 D0 01 00 00                call    qword ptr [rax + 0x1d0]
036BD48B  84 C0                            test    al, al
036BD48D  0F 85 BD 08 00 00                jne     0x36bdd50
036BD493  48 8B 4E 78                      mov     rcx, qword ptr [rsi + 0x78]
036BD497  48 85 C9                         test    rcx, rcx
036BD49A  74 20                            je      0x36bd4bc
036BD49C  49 8B 57 10                      mov     rdx, qword ptr [r15 + 0x10]
036BD4A0  48 8B 01                         mov     rax, qword ptr [rcx]
036BD4A3  4C 8B 05 B6 7B DD 01             mov     r8, qword ptr [rip + 0x1dd7bb6]           ; .data 0x5495060, hash 2455181486
036BD4AA  48 8B 52 48                      mov     rdx, qword ptr [rdx + 0x48]
036BD4AE  FF 90 18 02 00 00                call    qword ptr [rax + 0x218]
036BD4B4  84 C0                            test    al, al
036BD4B6  0F 85 94 08 00 00                jne     0x36bdd50
036BD4BC  48 8B 86 C0 00 00 00             mov     rax, qword ptr [rsi + 0xc0]
036BD4C3  0F 57 C0                         xorps   xmm0, xmm0
036BD4C6  4C 89 A4 24 28 03 00 00          mov     qword ptr [rsp + 0x328], r12
036BD4CE  4C 89 AC 24 E8 02 00 00          mov     qword ptr [rsp + 0x2e8], r13
036BD4D6  4C 89 B4 24 E0 02 00 00          mov     qword ptr [rsp + 0x2e0], r14
036BD4DE  0F 29 B4 24 D0 02 00 00          movaps  xmmword ptr [rsp + 0x2d0], xmm6
036BD4E6  0F 29 BC 24 C0 02 00 00          movaps  xmmword ptr [rsp + 0x2c0], xmm7
036BD4EE  44 0F 29 84 24 B0 02 00 00       movaps  xmmword ptr [rsp + 0x2b0], xmm8
036BD4F7  44 0F 29 8C 24 A0 02 00 00       movaps  xmmword ptr [rsp + 0x2a0], xmm9
036BD500  44 0F 29 9C 24 90 02 00 00       movaps  xmmword ptr [rsp + 0x290], xmm11
036BD509  F3 0F 7F 45 C0                   movdqu  xmmword ptr [rbp - 0x40], xmm0
036BD50E  48 85 C0                         test    rax, rax
036BD511  74 3B                            je      0x36bd54e
036BD513  8B 00                            mov     eax, dword ptr [rax]
036BD515  85 C0                            test    eax, eax
036BD517  74 35                            je      0x36bd54e
036BD519  0F 1F 80 00 00 00 00             nop     dword ptr [rax]
036BD520  48 8B 96 C0 00 00 00             mov     rdx, qword ptr [rsi + 0xc0]
036BD527  8D 48 01                         lea     ecx, [rax + 1]
036BD52A  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BD52E  48 8B 86 C0 00 00 00             mov     rax, qword ptr [rsi + 0xc0]
036BD535  74 08                            je      0x36bd53f
036BD537  8B 00                            mov     eax, dword ptr [rax]
036BD539  85 C0                            test    eax, eax
036BD53B  75 E3                            jne     0x36bd520
036BD53D  EB 0F                            jmp     0x36bd54e
036BD53F  48 89 45 C8                      mov     qword ptr [rbp - 0x38], rax
036BD543  48 8B 86 B8 00 00 00             mov     rax, qword ptr [rsi + 0xb8]
036BD54A  48 89 45 C0                      mov     qword ptr [rbp - 0x40], rax
036BD54E  49 8B 47 08                      mov     rax, qword ptr [r15 + 8]
036BD552  45 0F 57 DB                      xorps   xmm11, xmm11
036BD556  49 8B 4F 18                      mov     rcx, qword ptr [r15 + 0x18]
036BD55A  48 8B 15 CF 8C 90 01             mov     rdx, qword ptr [rip + 0x1908ccf]          ; .data 0x4fc6230, hash 1713312964
036BD561  4D 8B 6F 10                      mov     r13, qword ptr [r15 + 0x10]
036BD565  F3 44 0F 10 00                   movss   xmm8, dword ptr [rax]
036BD56A  89 7C 24 70                      mov     dword ptr [rsp + 0x70], edi
036BD56E  48 89 7C 24 40                   mov     qword ptr [rsp + 0x40], rdi
036BD573  89 7C 24 48                      mov     dword ptr [rsp + 0x48], edi
036BD577  48 89 7D 80                      mov     qword ptr [rbp - 0x80], rdi
036BD57B  89 7D 88                         mov     dword ptr [rbp - 0x78], edi
036BD57E  48 89 7C 24 50                   mov     qword ptr [rsp + 0x50], rdi
036BD583  89 7C 24 58                      mov     dword ptr [rsp + 0x58], edi
036BD587  48 8B 01                         mov     rax, qword ptr [rcx]
036BD58A  FF 50 08                         call    qword ptr [rax + 8]
036BD58D  4C 8B C0                         mov     r8, rax
036BD590  0F 57 C0                         xorps   xmm0, xmm0
036BD593  48 85 C0                         test    rax, rax
036BD596  74 76                            je      0x36bd60e
036BD598  48 8B 40 10                      mov     rax, qword ptr [rax + 0x10]
036BD59C  66 0F 7F 45 00                   movdqa  xmmword ptr [rbp], xmm0
036BD5A1  48 85 C0                         test    rax, rax
036BD5A4  74 4C                            je      0x36bd5f2
036BD5A6  8B 00                            mov     eax, dword ptr [rax]
036BD5A8  85 C0                            test    eax, eax
036BD5AA  74 1B                            je      0x36bd5c7
036BD5AC  0F 1F 40 00                      nop     dword ptr [rax]
036BD5B0  49 8B 50 10                      mov     rdx, qword ptr [r8 + 0x10]
036BD5B4  8D 48 01                         lea     ecx, [rax + 1]
036BD5B7  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BD5BB  74 1E                            je      0x36bd5db
036BD5BD  49 8B 40 10                      mov     rax, qword ptr [r8 + 0x10]
036BD5C1  8B 00                            mov     eax, dword ptr [rax]
036BD5C3  85 C0                            test    eax, eax
036BD5C5  75 E9                            jne     0x36bd5b0
036BD5C7  0F 28 45 00                      movaps  xmm0, xmmword ptr [rbp]
036BD5CB  48 8D 4D 00                      lea     rcx, [rbp]
036BD5CF  66 0F 7F 45 20                   movdqa  xmmword ptr [rbp + 0x20], xmm0
036BD5D4  E8 07 B8 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD5D9  EB 38                            jmp     0x36bd613
036BD5DB  49 8B 48 10                      mov     rcx, qword ptr [r8 + 0x10]
036BD5DF  49 8B 40 08                      mov     rax, qword ptr [r8 + 8]
036BD5E3  48 89 4D 08                      mov     qword ptr [rbp + 8], rcx
036BD5E7  48 89 45 00                      mov     qword ptr [rbp], rax
036BD5EB  66 0F 6F 45 00                   movdqa  xmm0, xmmword ptr [rbp]
036BD5F0  EB 04                            jmp     0x36bd5f6
036BD5F2  48 8B 4D 08                      mov     rcx, qword ptr [rbp + 8]
036BD5F6  66 0F 7F 45 20                   movdqa  xmmword ptr [rbp + 0x20], xmm0
036BD5FB  48 85 C9                         test    rcx, rcx
036BD5FE  74 03                            je      0x36bd603
036BD600  F0 FF 01                         lock inc dword ptr [rcx]
036BD603  48 8D 4D 00                      lea     rcx, [rbp]
036BD607  E8 D4 B7 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD60C  EB 05                            jmp     0x36bd613
036BD60E  66 0F 7F 45 20                   movdqa  xmmword ptr [rbp + 0x20], xmm0
036BD613  48 8B 4D 20                      mov     rcx, qword ptr [rbp + 0x20]
036BD617  4C 8D 85 30 01 00 00             lea     r8, [rbp + 0x130]
036BD61E  0F 28 0D 4B 3D 34 01             movaps  xmm1, xmmword ptr [rip + 0x1343d4b]       ; .rdata 0x4a01370, hash 3176532114
036BD625  48 8D 95 F0 00 00 00             lea     rdx, [rbp + 0xf0]
036BD62C  0F 57 C0                         xorps   xmm0, xmm0
036BD62F  0F 29 8D 00 01 00 00             movaps  xmmword ptr [rbp + 0x100], xmm1
036BD636  0F 29 85 F0 00 00 00             movaps  xmmword ptr [rbp + 0xf0], xmm0
036BD63D  48 8B 01                         mov     rax, qword ptr [rcx]
036BD640  F3 0F 7F 85 30 01 00 00          movdqu  xmmword ptr [rbp + 0x130], xmm0
036BD648  FF 90 28 02 00 00                call    qword ptr [rax + 0x228]
036BD64E  48 8B 5D C0                      mov     rbx, qword ptr [rbp - 0x40]
036BD652  4C 8D A3 F6 03 00 00             lea     r12, [rbx + 0x3f6]
036BD659  41 38 3C 24                      cmp     byte ptr [r12], dil
036BD65D  75 33                            jne     0x36bd692
036BD65F  48 8B 83 60 03 00 00             mov     rax, qword ptr [rbx + 0x360]
036BD666  40 38 B8 C2 00 00 00             cmp     byte ptr [rax + 0xc2], dil
036BD66D  75 23                            jne     0x36bd692
036BD66F  49 8B 85 B0 00 00 00             mov     rax, qword ptr [r13 + 0xb0]
036BD676  48 85 C0                         test    rax, rax
036BD679  74 11                            je      0x36bd68c
036BD67B  0F 10 80 F0 00 00 00             movups  xmm0, xmmword ptr [rax + 0xf0]
036BD682  48 8D 4D 50                      lea     rcx, [rbp + 0x50]
036BD686  0F 29 45 50                      movaps  xmmword ptr [rbp + 0x50], xmm0
036BD68A  EB 0D                            jmp     0x36bd699
036BD68C  41 0F 28 C3                      movaps  xmm0, xmm11
036BD690  EB 0C                            jmp     0x36bd69e
036BD692  48 8D 8D 00 01 00 00             lea     rcx, [rbp + 0x100]
036BD699  E8 82 7E C2 FC                   call    0x2e5520                                  ; hash 3275426681
036BD69E  48 8D 8D 00 01 00 00             lea     rcx, [rbp + 0x100]
036BD6A5  F3 0F 11 44 24 78                movss   dword ptr [rsp + 0x78], xmm0
036BD6AB  E8 70 7F C2 FC                   call    0x2e5620                                  ; hash 3705932864
036BD6B0  48 8B 5D C0                      mov     rbx, qword ptr [rbp - 0x40]
036BD6B4  F3 0F 11 44 24 74                movss   dword ptr [rsp + 0x74], xmm0
036BD6BA  4C 8D B3 60 03 00 00             lea     r14, [rbx + 0x360]
036BD6C1  49 8B 06                         mov     rax, qword ptr [r14]
036BD6C4  F3 0F 10 80 F4 00 00 00          movss   xmm0, dword ptr [rax + 0xf4]
036BD6CC  0F 54 05 CD 4A 34 01             andps   xmm0, xmmword ptr [rip + 0x1344acd]       ; .rdata 0x4a021a0, hash 372969045
036BD6D3  0F 2F 05 9E 17 34 01             comiss  xmm0, dword ptr [rip + 0x134179e]         ; .rdata 0x49fee78, hash 653198378
036BD6DA  0F 86 91 00 00 00                jbe     0x36bd771
036BD6E0  40 38 BB D9 04 00 00             cmp     byte ptr [rbx + 0x4d9], dil
036BD6E7  0F 85 84 00 00 00                jne     0x36bd771
036BD6ED  89 BD 20 02 00 00                mov     dword ptr [rbp + 0x220], edi
036BD6F3  4C 8D 85 30 02 00 00             lea     r8, [rbp + 0x230]
036BD6FA  48 89 BD 30 02 00 00             mov     qword ptr [rbp + 0x230], rdi
036BD701  48 8D 95 20 02 00 00             lea     rdx, [rbp + 0x220]
036BD708  48 8B 03                         mov     rax, qword ptr [rbx]
036BD70B  48 8B CB                         mov     rcx, rbx
036BD70E  FF 90 70 02 00 00                call    qword ptr [rax + 0x270]
036BD714  48 8B 8E C8 00 00 00             mov     rcx, qword ptr [rsi + 0xc8]
036BD71B  48 8B 9B B0 04 00 00             mov     rbx, qword ptr [rbx + 0x4b0]
036BD722  48 8B 7E 50                      mov     rdi, qword ptr [rsi + 0x50]
036BD726  48 8B 01                         mov     rax, qword ptr [rcx]
036BD729  FF 10                            call    qword ptr [rax]
036BD72B  4D 8B 47 08                      mov     r8, qword ptr [r15 + 8]
036BD72F  4C 8D 8D 20 02 00 00             lea     r9, [rbp + 0x220]
036BD736  48 8B CF                         mov     rcx, rdi
036BD739  48 8B 50 10                      mov     rdx, qword ptr [rax + 0x10]
036BD73D  48 89 54 24 28                   mov     qword ptr [rsp + 0x28], rdx
036BD742  48 8D 55 30                      lea     rdx, [rbp + 0x30]
036BD746  48 89 5C 24 20                   mov     qword ptr [rsp + 0x20], rbx
036BD74B  E8 70 52 E8 FE                   call    0x25429c0                                 ; hash 2761697535
036BD750  F3 0F 10 45 30                   movss   xmm0, dword ptr [rbp + 0x30]
036BD755  F3 0F 10 4D 34                   movss   xmm1, dword ptr [rbp + 0x34]
036BD75A  F3 0F 11 44 24 40                movss   dword ptr [rsp + 0x40], xmm0
036BD760  F3 0F 10 45 38                   movss   xmm0, dword ptr [rbp + 0x38]
036BD765  F3 0F 11 44 24 48                movss   dword ptr [rsp + 0x48], xmm0
036BD76B  F3 0F 11 4C 24 44                movss   dword ptr [rsp + 0x44], xmm1
036BD771  48 8B 8E A8 00 00 00             mov     rcx, qword ptr [rsi + 0xa8]
036BD778  4C 8D 44 24 40                   lea     r8, [rsp + 0x40]
036BD77D  49 8B 57 08                      mov     rdx, qword ptr [r15 + 8]
036BD781  48 8B 01                         mov     rax, qword ptr [rcx]
036BD784  FF 90 B0 01 00 00                call    qword ptr [rax + 0x1b0]
036BD78A  48 8B 46 10                      mov     rax, qword ptr [rsi + 0x10]
036BD78E  0F 57 C0                         xorps   xmm0, xmm0
036BD791  F3 0F 7F 45 10                   movdqu  xmmword ptr [rbp + 0x10], xmm0
036BD796  4C 8B 40 58                      mov     r8, qword ptr [rax + 0x58]
036BD79A  49 8B 40 10                      mov     rax, qword ptr [r8 + 0x10]
036BD79E  48 85 C0                         test    rax, rax
036BD7A1  74 24                            je      0x36bd7c7
036BD7A3  8B 00                            mov     eax, dword ptr [rax]
036BD7A5  85 C0                            test    eax, eax
036BD7A7  74 1E                            je      0x36bd7c7
036BD7A9  0F 1F 80 00 00 00 00             nop     dword ptr [rax]
036BD7B0  49 8B 50 10                      mov     rdx, qword ptr [r8 + 0x10]
036BD7B4  8D 48 01                         lea     ecx, [rax + 1]
036BD7B7  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BD7BB  74 62                            je      0x36bd81f
036BD7BD  49 8B 40 10                      mov     rax, qword ptr [r8 + 0x10]
036BD7C1  8B 00                            mov     eax, dword ptr [rax]
036BD7C3  85 C0                            test    eax, eax
036BD7C5  75 E9                            jne     0x36bd7b0
036BD7C7  0F 57 C0                         xorps   xmm0, xmm0
036BD7CA  66 0F 7F 44 24 60                movdqa  xmmword ptr [rsp + 0x60], xmm0
036BD7D0  48 8D 4D 10                      lea     rcx, [rbp + 0x10]
036BD7D4  E8 07 B6 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD7D9  48 8B 86 C0 00 00 00             mov     rax, qword ptr [rsi + 0xc0]
036BD7E0  0F 57 C0                         xorps   xmm0, xmm0
036BD7E3  F3 0F 7F 45 40                   movdqu  xmmword ptr [rbp + 0x40], xmm0
036BD7E8  48 85 C0                         test    rax, rax
036BD7EB  0F 84 AD 00 00 00                je      0x36bd89e
036BD7F1  8B 00                            mov     eax, dword ptr [rax]
036BD7F3  85 C0                            test    eax, eax
036BD7F5  0F 84 A3 00 00 00                je      0x36bd89e
036BD7FB  0F 1F 44 00 00                   nop     dword ptr [rax + rax]
036BD800  48 8B 96 C0 00 00 00             mov     rdx, qword ptr [rsi + 0xc0]
036BD807  8D 48 01                         lea     ecx, [rax + 1]
036BD80A  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BD80E  48 8B 86 C0 00 00 00             mov     rax, qword ptr [rsi + 0xc0]
036BD815  74 78                            je      0x36bd88f
036BD817  8B 00                            mov     eax, dword ptr [rax]
036BD819  85 C0                            test    eax, eax
036BD81B  75 E3                            jne     0x36bd800
036BD81D  EB 7F                            jmp     0x36bd89e
036BD81F  49 8B 78 08                      mov     rdi, qword ptr [r8 + 8]
036BD823  49 8B 58 10                      mov     rbx, qword ptr [r8 + 0x10]
036BD827  48 89 5D 18                      mov     qword ptr [rbp + 0x18], rbx
036BD82B  48 89 7D 10                      mov     qword ptr [rbp + 0x10], rdi
036BD82F  48 85 FF                         test    rdi, rdi
036BD832  74 93                            je      0x36bd7c7
036BD834  48 8B 07                         mov     rax, qword ptr [rdi]
036BD837  48 8B CF                         mov     rcx, rdi
036BD83A  FF 50 08                         call    qword ptr [rax + 8]
036BD83D  48 8B 15 04 CD 90 01             mov     rdx, qword ptr [rip + 0x190cd04]          ; .data 0x4fca548, hash 3563131396
036BD844  48 8B C8                         mov     rcx, rax
036BD847  E8 84 7D C4 FC                   call    0x3055d0                                  ; hash 3847883720
036BD84C  84 C0                            test    al, al
036BD84E  0F 84 73 FF FF FF                je      0x36bd7c7
036BD854  48 85 DB                         test    rbx, rbx
036BD857  74 0B                            je      0x36bd864
036BD859  F0 FF 03                         lock inc dword ptr [rbx]
036BD85C  48 8B 5D 18                      mov     rbx, qword ptr [rbp + 0x18]
036BD860  48 8B 7D 10                      mov     rdi, qword ptr [rbp + 0x10]
036BD864  33 C0                            xor     eax, eax
036BD866  48 89 5C 24 68                   mov     qword ptr [rsp + 0x68], rbx
036BD86B  48 8D 8D D8 00 00 00             lea     rcx, [rbp + 0xd8]
036BD872  48 89 85 E0 00 00 00             mov     qword ptr [rbp + 0xe0], rax
036BD879  48 89 85 D8 00 00 00             mov     qword ptr [rbp + 0xd8], rax
036BD880  48 89 7C 24 60                   mov     qword ptr [rsp + 0x60], rdi
036BD885  E8 56 B5 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD88A  E9 41 FF FF FF                   jmp     0x36bd7d0
036BD88F  48 89 45 48                      mov     qword ptr [rbp + 0x48], rax
036BD893  48 8B 86 B8 00 00 00             mov     rax, qword ptr [rsi + 0xb8]
036BD89A  48 89 45 40                      mov     qword ptr [rbp + 0x40], rax
036BD89E  48 8B 4D 20                      mov     rcx, qword ptr [rbp + 0x20]
036BD8A2  48 8D 95 40 01 00 00             lea     rdx, [rbp + 0x140]
036BD8A9  48 8B 01                         mov     rax, qword ptr [rcx]
036BD8AC  FF 90 10 02 00 00                call    qword ptr [rax + 0x210]
036BD8B2  48 8B 4D 40                      mov     rcx, qword ptr [rbp + 0x40]
036BD8B6  48 39 08                         cmp     qword ptr [rax], rcx
036BD8B9  48 8D 8D 40 01 00 00             lea     rcx, [rbp + 0x140]
036BD8C0  0F 94 C3                         sete    bl
036BD8C3  E8 18 B5 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD8C8  48 8D 4D 40                      lea     rcx, [rbp + 0x40]
036BD8CC  E8 0F B5 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BD8D1  84 DB                            test    bl, bl
036BD8D3  74 46                            je      0x36bd91b
036BD8D5  48 8B 4E 58                      mov     rcx, qword ptr [rsi + 0x58]
036BD8D9  0F 28 44 24 60                   movaps  xmm0, xmmword ptr [rsp + 0x60]
036BD8DE  48 8B 01                         mov     rax, qword ptr [rcx]
036BD8E1  66 0F 7F 85 50 01 00 00          movdqa  xmmword ptr [rbp + 0x150], xmm0
036BD8E9  4C 8B 88 F0 02 00 00             mov     r9, qword ptr [rax + 0x2f0]
036BD8F0  48 8B 44 24 68                   mov     rax, qword ptr [rsp + 0x68]
036BD8F5  48 85 C0                         test    rax, rax
036BD8F8  74 04                            je      0x36bd8fe
036BD8FA  F0 FF 40 04                      lock inc dword ptr [rax + 4]
036BD8FE  48 8D 44 24 40                   lea     rax, [rsp + 0x40]
036BD903  41 0F 28 D8                      movaps  xmm3, xmm8
036BD907  4C 8D 44 24 70                   lea     r8, [rsp + 0x70]
036BD90C  48 89 44 24 20                   mov     qword ptr [rsp + 0x20], rax
036BD911  48 8D 95 50 01 00 00             lea     rdx, [rbp + 0x150]
036BD918  41 FF D1                         call    r9
036BD91B  48 8B 4E 58                      mov     rcx, qword ptr [rsi + 0x58]
036BD91F  0F 28 44 24 60                   movaps  xmm0, xmmword ptr [rsp + 0x60]
036BD924  48 8B 01                         mov     rax, qword ptr [rcx]
036BD927  66 0F 7F 85 60 01 00 00          movdqa  xmmword ptr [rbp + 0x160], xmm0
036BD92F  4C 8B 88 E8 02 00 00             mov     r9, qword ptr [rax + 0x2e8]
036BD936  48 8B 44 24 68                   mov     rax, qword ptr [rsp + 0x68]
036BD93B  48 85 C0                         test    rax, rax
036BD93E  74 04                            je      0x36bd944
036BD940  F0 FF 40 04                      lock inc dword ptr [rax + 4]
036BD944  48 8D 44 24 40                   lea     rax, [rsp + 0x40]
036BD949  41 0F 28 D8                      movaps  xmm3, xmm8
036BD94D  48 89 44 24 28                   mov     qword ptr [rsp + 0x28], rax
036BD952  4C 8D 44 24 70                   lea     r8, [rsp + 0x70]
036BD957  48 8D 44 24 50                   lea     rax, [rsp + 0x50]
036BD95C  48 8D 95 60 01 00 00             lea     rdx, [rbp + 0x160]
036BD963  48 89 44 24 20                   mov     qword ptr [rsp + 0x20], rax
036BD968  41 FF D1                         call    r9
036BD96B  48 8B 4E 58                      mov     rcx, qword ptr [rsi + 0x58]
036BD96F  0F 28 44 24 60                   movaps  xmm0, xmmword ptr [rsp + 0x60]
036BD974  48 8B 01                         mov     rax, qword ptr [rcx]
036BD977  66 0F 7F 85 70 01 00 00          movdqa  xmmword ptr [rbp + 0x170], xmm0
036BD97F  4C 8B 90 50 03 00 00             mov     r10, qword ptr [rax + 0x350]
036BD986  48 8B 44 24 68                   mov     rax, qword ptr [rsp + 0x68]
036BD98B  48 85 C0                         test    rax, rax
036BD98E  74 04                            je      0x36bd994
036BD990  F0 FF 40 04                      lock inc dword ptr [rax + 4]
036BD994  4C 8D 4C 24 40                   lea     r9, [rsp + 0x40]
036BD999  4C 8D 45 80                      lea     r8, [rbp - 0x80]
036BD99D  48 8D 95 70 01 00 00             lea     rdx, [rbp + 0x170]
036BD9A4  41 FF D2                         call    r10
036BD9A7  48 8B 8E 98 00 00 00             mov     rcx, qword ptr [rsi + 0x98]
036BD9AE  48 85 C9                         test    rcx, rcx
036BD9B1  74 73                            je      0x36bda26
036BD9B3  48 8B 01                         mov     rax, qword ptr [rcx]
036BD9B6  FF 90 E0 01 00 00                call    qword ptr [rax + 0x1e0]
036BD9BC  48 8B C8                         mov     rcx, rax
036BD9BF  49 8B D5                         mov     rdx, r13
036BD9C2  E8 69 ED 70 FE                   call    0x1dcc730                                 ; hash 2870747724
036BD9C7  48 8B C8                         mov     rcx, rax
036BD9CA  48 85 C0                         test    rax, rax
036BD9CD  74 57                            je      0x36bda26
036BD9CF  F3 0F 10 4C 24 40                movss   xmm1, dword ptr [rsp + 0x40]
036BD9D5  F3 0F 58 88 94 00 00 00          addss   xmm1, dword ptr [rax + 0x94]
036BD9DD  F3 0F 10 54 24 44                movss   xmm2, dword ptr [rsp + 0x44]
036BD9E3  F3 0F 10 44 24 48                movss   xmm0, dword ptr [rsp + 0x48]
036BD9E9  F3 0F 11 4C 24 40                movss   dword ptr [rsp + 0x40], xmm1
036BD9EF  F3 0F 58 90 98 00 00 00          addss   xmm2, dword ptr [rax + 0x98]
036BD9F7  F3 0F 11 54 24 44                movss   dword ptr [rsp + 0x44], xmm2
036BD9FD  F3 0F 58 80 9C 00 00 00          addss   xmm0, dword ptr [rax + 0x9c]
036BDA05  0F 14 CA                         unpcklps xmm1, xmm2
036BDA08  F2 0F 11 4C 24 40                movsd   qword ptr [rsp + 0x40], xmm1
036BDA0E  F3 0F 11 44 24 48                movss   dword ptr [rsp + 0x48], xmm0
036BDA14  F2 0F 11 88 A0 00 00 00          movsd   qword ptr [rax + 0xa0], xmm1
036BDA1C  8B 44 24 48                      mov     eax, dword ptr [rsp + 0x48]
036BDA20  89 81 A8 00 00 00                mov     dword ptr [rcx + 0xa8], eax
036BDA26  F3 0F 10 75 84                   movss   xmm6, dword ptr [rbp - 0x7c]
036BDA2B  F3 0F 10 7D 88                   movss   xmm7, dword ptr [rbp - 0x78]
036BDA30  41 80 3C 24 00                   cmp     byte ptr [r12], 0
036BDA35  F3 0F 58 74 24 44                addss   xmm6, dword ptr [rsp + 0x44]
036BDA3B  F3 0F 58 7C 24 48                addss   xmm7, dword ptr [rsp + 0x48]
036BDA41  4C 8B AC 24 E8 02 00 00          mov     r13, qword ptr [rsp + 0x2e8]
036BDA49  4C 8B A4 24 28 03 00 00          mov     r12, qword ptr [rsp + 0x328]
036BDA51  75 78                            jne     0x36bdacb
036BDA53  49 8B 06                         mov     rax, qword ptr [r14]
036BDA56  80 B8 C2 00 00 00 00             cmp     byte ptr [rax + 0xc2], 0
036BDA5D  75 6C                            jne     0x36bdacb
036BDA5F  49 8B 06                         mov     rax, qword ptr [r14]
036BDA62  0F 28 C7                         movaps  xmm0, xmm7
036BDA65  F3 0F 58 44 24 58                addss   xmm0, dword ptr [rsp + 0x58]
036BDA6B  48 8B 5D C0                      mov     rbx, qword ptr [rbp - 0x40]
036BDA6F  F3 0F 11 83 E4 04 00 00          movss   dword ptr [rbx + 0x4e4], xmm0
036BDA77  F3 0F 11 B3 E8 04 00 00          movss   dword ptr [rbx + 0x4e8], xmm6
036BDA7F  F3 0F 11 40 4C                   movss   dword ptr [rax + 0x4c], xmm0
036BDA84  49 8B 06                         mov     rax, qword ptr [r14]
036BDA87  F3 0F 11 70 68                   movss   dword ptr [rax + 0x68], xmm6
036BDA8C  48 8B 8E C8 00 00 00             mov     rcx, qword ptr [rsi + 0xc8]
036BDA93  48 8B 01                         mov     rax, qword ptr [rcx]
036BDA96  FF 10                            call    qword ptr [rax]
036BDA98  0F 28 C7                         movaps  xmm0, xmm7
036BDA9B  C6 44 24 30 01                   mov     byte ptr [rsp + 0x30], 1
036BDAA0  F3 0F 58 44 24 58                addss   xmm0, dword ptr [rsp + 0x58]
036BDAA6  41 0F 28 D3                      movaps  xmm2, xmm11
036BDAAA  48 8B 50 08                      mov     rdx, qword ptr [rax + 8]
036BDAAE  F3 0F 11 82 9C 00 00 00          movss   dword ptr [rdx + 0x9c], xmm0
036BDAB6  F3 0F 10 44 24 54                movss   xmm0, dword ptr [rsp + 0x54]
036BDABC  F3 0F 11 44 24 28                movss   dword ptr [rsp + 0x28], xmm0
036BDAC2  F3 44 0F 11 5C 24 20             movss   dword ptr [rsp + 0x20], xmm11
036BDAC9  EB 44                            jmp     0x36bdb0f
036BDACB  49 8B 06                         mov     rax, qword ptr [r14]
036BDACE  0F 28 D7                         movaps  xmm2, xmm7
036BDAD1  48 8B 5D C0                      mov     rbx, qword ptr [rbp - 0x40]
036BDAD5  C6 44 24 30 01                   mov     byte ptr [rsp + 0x30], 1
036BDADA  F3 0F 11 BB E4 04 00 00          movss   dword ptr [rbx + 0x4e4], xmm7
036BDAE2  F3 0F 11 B3 E8 04 00 00          movss   dword ptr [rbx + 0x4e8], xmm6
036BDAEA  F3 0F 11 78 4C                   movss   dword ptr [rax + 0x4c], xmm7
036BDAEF  49 8B 06                         mov     rax, qword ptr [r14]
036BDAF2  F3 0F 11 70 68                   movss   dword ptr [rax + 0x68], xmm6
036BDAF7  F3 0F 10 44 24 54                movss   xmm0, dword ptr [rsp + 0x54]
036BDAFD  F3 0F 10 4C 24 58                movss   xmm1, dword ptr [rsp + 0x58]
036BDB03  F3 0F 11 44 24 28                movss   dword ptr [rsp + 0x28], xmm0
036BDB09  F3 0F 11 4C 24 20                movss   dword ptr [rsp + 0x20], xmm1
036BDB0F  0F 28 DE                         movaps  xmm3, xmm6
036BDB12  41 0F 28 C8                      movaps  xmm1, xmm8
036BDB16  48 8B CB                         mov     rcx, rbx
036BDB19  E8 42 1E A3 FE                   call    0x20ef960                                 ; kRotateCameraHash
036BDB1E  F3 44 0F 10 05 6D 19 34 01       movss   xmm8, dword ptr [rip + 0x134196d]         ; .rdata 0x49ff494, hash 679281764
036BDB27  F3 45 0F 5E 07                   divss   xmm8, dword ptr [r15]
036BDB2C  48 8B 8E C8 00 00 00             mov     rcx, qword ptr [rsi + 0xc8]
036BDB33  48 8B 01                         mov     rax, qword ptr [rcx]
036BDB36  45 0F 28 C8                      movaps  xmm9, xmm8
036BDB3A  F3 44 0F 59 C6                   mulss   xmm8, xmm6
036BDB3F  F3 44 0F 59 CF                   mulss   xmm9, xmm7
036BDB44  FF 10                            call    qword ptr [rax]
036BDB46  4C 8B B4 24 E0 02 00 00          mov     r14, qword ptr [rsp + 0x2e0]
036BDB4E  0F 57 C0                         xorps   xmm0, xmm0
036BDB51  4C 8B C0                         mov     r8, rax
036BDB54  F3 0F 7F 85 98 00 00 00          movdqu  xmmword ptr [rbp + 0x98], xmm0
036BDB5C  48 8B 40 20                      mov     rax, qword ptr [rax + 0x20]
036BDB60  48 85 C0                         test    rax, rax
036BDB63  74 61                            je      0x36bdbc6
036BDB65  8B 00                            mov     eax, dword ptr [rax]
036BDB67  85 C0                            test    eax, eax
036BDB69  74 5B                            je      0x36bdbc6
036BDB6B  0F 1F 44 00 00                   nop     dword ptr [rax + rax]
036BDB70  49 8B 50 20                      mov     rdx, qword ptr [r8 + 0x20]
036BDB74  8D 48 01                         lea     ecx, [rax + 1]
036BDB77  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BDB7B  49 8B 40 20                      mov     rax, qword ptr [r8 + 0x20]
036BDB7F  74 08                            je      0x36bdb89
036BDB81  8B 00                            mov     eax, dword ptr [rax]
036BDB83  85 C0                            test    eax, eax
036BDB85  75 E9                            jne     0x36bdb70
036BDB87  EB 3D                            jmp     0x36bdbc6
036BDB89  49 8B 58 18                      mov     rbx, qword ptr [r8 + 0x18]
036BDB8D  48 89 85 A0 00 00 00             mov     qword ptr [rbp + 0xa0], rax
036BDB94  48 89 9D 98 00 00 00             mov     qword ptr [rbp + 0x98], rbx
036BDB9B  48 85 DB                         test    rbx, rbx
036BDB9E  74 26                            je      0x36bdbc6
036BDBA0  48 8B 15 61 74 DD 01             mov     rdx, qword ptr [rip + 0x1dd7461]          ; .data 0x5495008, hash 985473573
036BDBA7  41 0F 28 D1                      movaps  xmm2, xmm9
036BDBAB  48 8B CB                         mov     rcx, rbx
036BDBAE  E8 3D 0E 1F FE                   call    0x18ae9f0                                 ; hash 3216184875
036BDBB3  48 8B 15 56 74 DD 01             mov     rdx, qword ptr [rip + 0x1dd7456]          ; .data 0x5495010, hash 2178360044
036BDBBA  41 0F 28 D0                      movaps  xmm2, xmm8
036BDBBE  48 8B CB                         mov     rcx, rbx
036BDBC1  E8 2A 0E 1F FE                   call    0x18ae9f0                                 ; hash 3216184875
036BDBC6  48 8D 8D 98 00 00 00             lea     rcx, [rbp + 0x98]
036BDBCD  E8 0E B2 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BDBD2  48 8B 4E 58                      mov     rcx, qword ptr [rsi + 0x58]
036BDBD6  0F 28 44 24 60                   movaps  xmm0, xmmword ptr [rsp + 0x60]
036BDBDB  44 0F 28 8C 24 A0 02 00 00       movaps  xmm9, xmmword ptr [rsp + 0x2a0]
036BDBE4  44 0F 28 84 24 B0 02 00 00       movaps  xmm8, xmmword ptr [rsp + 0x2b0]
036BDBED  48 8B 01                         mov     rax, qword ptr [rcx]
036BDBF0  66 0F 7F 85 80 01 00 00          movdqa  xmmword ptr [rbp + 0x180], xmm0
036BDBF8  4C 8B 80 98 02 00 00             mov     r8, qword ptr [rax + 0x298]
036BDBFF  48 8B 44 24 68                   mov     rax, qword ptr [rsp + 0x68]
036BDC04  48 85 C0                         test    rax, rax
036BDC07  74 04                            je      0x36bdc0d
036BDC09  F0 FF 40 04                      lock inc dword ptr [rax + 4]
036BDC0D  48 8D 95 80 01 00 00             lea     rdx, [rbp + 0x180]
036BDC14  41 FF D0                         call    r8
036BDC17  48 8B D8                         mov     rbx, rax
036BDC1A  48 85 C0                         test    rax, rax
036BDC1D  0F 84 F8 00 00 00                je      0x36bdd1b
036BDC23  48 8B 8E C8 00 00 00             mov     rcx, qword ptr [rsi + 0xc8]
036BDC2A  48 8B 11                         mov     rdx, qword ptr [rcx]
036BDC2D  FF 12                            call    qword ptr [rdx]
036BDC2F  4C 8B C0                         mov     r8, rax
036BDC32  0F 57 C0                         xorps   xmm0, xmm0
036BDC35  F3 0F 7F 45 60                   movdqu  xmmword ptr [rbp + 0x60], xmm0
036BDC3A  48 8B 40 20                      mov     rax, qword ptr [rax + 0x20]
036BDC3E  48 85 C0                         test    rax, rax
036BDC41  0F 84 CB 00 00 00                je      0x36bdd12
036BDC47  8B 00                            mov     eax, dword ptr [rax]
036BDC49  85 C0                            test    eax, eax
036BDC4B  0F 84 C1 00 00 00                je      0x36bdd12
036BDC51  49 8B 50 20                      mov     rdx, qword ptr [r8 + 0x20]
036BDC55  8D 48 01                         lea     ecx, [rax + 1]
036BDC58  F0 0F B1 0A                      lock cmpxchg dword ptr [rdx], ecx
036BDC5C  49 8B 40 20                      mov     rax, qword ptr [r8 + 0x20]
036BDC60  74 0B                            je      0x36bdc6d
036BDC62  8B 00                            mov     eax, dword ptr [rax]
036BDC64  85 C0                            test    eax, eax
036BDC66  75 E9                            jne     0x36bdc51
036BDC68  E9 A5 00 00 00                   jmp     0x36bdd12
036BDC6D  48 89 45 68                      mov     qword ptr [rbp + 0x68], rax
036BDC71  49 8B 40 18                      mov     rax, qword ptr [r8 + 0x18]
036BDC75  48 89 45 60                      mov     qword ptr [rbp + 0x60], rax
036BDC79  48 85 C0                         test    rax, rax
036BDC7C  0F 84 90 00 00 00                je      0x36bdd12
036BDC82  48 8D 8B 41 02 00 00             lea     rcx, [rbx + 0x241]
036BDC89  41 0F 28 F3                      movaps  xmm6, xmm11
036BDC8D  41 0F 28 FB                      movaps  xmm7, xmm11
036BDC91  E8 AA DB 0D 00                   call    0x379b840                                 ; hash 1301483273
036BDC96  80 BB A0 01 00 00 00             cmp     byte ptr [rbx + 0x1a0], 0
036BDC9D  74 10                            je      0x36bdcaf
036BDC9F  F3 0F 10 BB 60 01 00 00          movss   xmm7, dword ptr [rbx + 0x160]
036BDCA7  F3 0F 10 B3 64 01 00 00          movss   xmm6, dword ptr [rbx + 0x164]
036BDCAF  B8 FF FF FF FF                   mov     eax, 0xffffffff
036BDCB4  F0 0F C0 83 41 02 00 00          lock xadd byte ptr [rbx + 0x241], al
036BDCBC  48 8B 7D 60                      mov     rdi, qword ptr [rbp + 0x60]
036BDCC0  0F 28 D7                         movaps  xmm2, xmm7
036BDCC3  48 8B 15 56 73 DD 01             mov     rdx, qword ptr [rip + 0x1dd7356]          ; .data 0x5495020, hash 519512536
036BDCCA  48 8B CF                         mov     rcx, rdi
036BDCCD  E8 1E 0D 1F FE                   call    0x18ae9f0                                 ; hash 3216184875
036BDCD2  48 8B 15 4F 73 DD 01             mov     rdx, qword ptr [rip + 0x1dd734f]          ; .data 0x5495028, hash 1702240927
036BDCD9  0F 28 D6                         movaps  xmm2, xmm6
036BDCDC  48 8B CF                         mov     rcx, rdi
036BDCDF  E8 0C 0D 1F FE                   call    0x18ae9f0                                 ; hash 3216184875
036BDCE4  80 BB 50 02 00 00 00             cmp     byte ptr [rbx + 0x250], 0
036BDCEB  75 09                            jne     0x36bdcf6
036BDCED  80 BB 51 02 00 00 00             cmp     byte ptr [rbx + 0x251], 0
036BDCF4  74 09                            je      0x36bdcff
036BDCF6  F3 44 0F 10 1D 95 17 34 01       movss   xmm11, dword ptr [rip + 0x1341795]        ; .rdata 0x49ff494, hash 679281764
036BDCFF  48 8B 15 12 73 DD 01             mov     rdx, qword ptr [rip + 0x1dd7312]          ; .data 0x5495018, hash 2054366607
036BDD06  41 0F 28 D3                      movaps  xmm2, xmm11
036BDD0A  48 8B CF                         mov     rcx, rdi
036BDD0D  E8 DE 0C 1F FE                   call    0x18ae9f0                                 ; hash 3216184875
036BDD12  48 8D 4D 60                      lea     rcx, [rbp + 0x60]
036BDD16  E8 C5 B0 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BDD1B  48 8D 4C 24 60                   lea     rcx, [rsp + 0x60]
036BDD20  E8 BB B0 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BDD25  48 8D 4D 20                      lea     rcx, [rbp + 0x20]
036BDD29  E8 B2 B0 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BDD2E  48 8D 4D C0                      lea     rcx, [rbp - 0x40]
036BDD32  E8 A9 B0 BC FC                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
036BDD37  44 0F 28 9C 24 90 02 00 00       movaps  xmm11, xmmword ptr [rsp + 0x290]
036BDD40  0F 28 BC 24 C0 02 00 00          movaps  xmm7, xmmword ptr [rsp + 0x2c0]
036BDD48  0F 28 B4 24 D0 02 00 00          movaps  xmm6, xmmword ptr [rsp + 0x2d0]
036BDD50  48 81 C4 F0 02 00 00             add     rsp, 0x2f0
036BDD57  41 5F                            pop     r15
036BDD59  5F                               pop     rdi
036BDD5A  5E                               pop     rsi
036BDD5B  5B                               pop     rbx
036BDD5C  5D                               pop     rbp
036BDD5D  C3                               ret
```

### kSetWeatherHash

`bool SetWeather(system, CName state, CName source, float blendTime, uint32_t priority)`: starts a transition to a weather state.

| | |
|---|---|
| Source | `native\src\World.cpp:118` |
| Hash | 2334794340 |
| Secondary hash | `67f27f0cd40b22a368e230a51cc6402a25c61cb4c6461ea32d28eb6647f2b658` |
| Address list | `0001:017565f0` |
| RVA | `0x17575F0` (`0x1417575F0` at the preferred base) |
| Size | 800 bytes, 198 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 20 55 56 57 48 8D 6C 24 C9 48 81 EC E0 00 00 00
```

```asm
017575F0  48 89 5C 24 20                   mov     qword ptr [rsp + 0x20], rbx
017575F5  55                               push    rbp
017575F6  56                               push    rsi
017575F7  57                               push    rdi
017575F8  48 8D 6C 24 C9                   lea     rbp, [rsp - 0x37]
017575FD  48 81 EC E0 00 00 00             sub     rsp, 0xe0
01757604  80 B9 84 00 00 00 00             cmp     byte ptr [rcx + 0x84], 0
0175760B  49 8B F8                         mov     rdi, r8
0175760E  0F 29 B4 24 D0 00 00 00          movaps  xmmword ptr [rsp + 0xd0], xmm6
01757616  48 8B DA                         mov     rbx, rdx
01757619  0F 28 F3                         movaps  xmm6, xmm3
0175761C  48 8B F1                         mov     rsi, rcx
0175761F  74 09                            je      0x175762a
01757621  44 8B 81 88 00 00 00             mov     r8d, dword ptr [rcx + 0x88]
01757628  EB 07                            jmp     0x1757631
0175762A  44 8B 81 90 00 00 00             mov     r8d, dword ptr [rcx + 0x90]
01757631  4C 89 B4 24 08 01 00 00          mov     qword ptr [rsp + 0x108], r14
01757639  48 8D 55 E7                      lea     rdx, [rbp - 0x19]
0175763D  4C 89 BC 24 10 01 00 00          mov     qword ptr [rsp + 0x110], r15
01757645  E8 06 FD FF FF                   call    0x1757350                                 ; hash 3215794229
0175764A  48 8B 45 E7                      mov     rax, qword ptr [rbp - 0x19]
0175764E  48 85 C0                         test    rax, rax
01757651  0F 84 88 00 00 00                je      0x17576df
01757657  45 33 FF                         xor     r15d, r15d
0175765A  4C 39 B8 A0 00 00 00             cmp     qword ptr [rax + 0xa0], r15
01757661  74 09                            je      0x175766c
01757663  48 8B 88 C0 00 00 00             mov     rcx, qword ptr [rax + 0xc0]
0175766A  EB 03                            jmp     0x175766f
0175766C  49 8B CF                         mov     rcx, r15
0175766F  48 3B CB                         cmp     rcx, rbx
01757672  75 09                            jne     0x175767d
01757674  48 3B BE 98 00 00 00             cmp     rdi, qword ptr [rsi + 0x98]
0175767B  74 62                            je      0x17576df
0175767D  48 8B CE                         mov     rcx, rsi
01757680  45 8B F7                         mov     r14d, r15d
01757683  E8 68 13 00 00                   call    0x17589f0                                 ; hash 2214270382
01757688  85 C0                            test    eax, eax
0175768A  74 53                            je      0x17576df
0175768C  0F 1F 40 00                      nop     dword ptr [rax]
01757690  45 8B C6                         mov     r8d, r14d
01757693  48 8D 55 C7                      lea     rdx, [rbp - 0x39]
01757697  48 8B CE                         mov     rcx, rsi
0175769A  E8 B1 FC FF FF                   call    0x1757350                                 ; hash 3215794229
0175769F  48 8B 45 C7                      mov     rax, qword ptr [rbp - 0x39]
017576A3  48 85 C0                         test    rax, rax
017576A6  0F 84 54 02 00 00                je      0x1757900
017576AC  4C 39 B8 A0 00 00 00             cmp     qword ptr [rax + 0xa0], r15
017576B3  74 09                            je      0x17576be
017576B5  48 8B 80 C0 00 00 00             mov     rax, qword ptr [rax + 0xc0]
017576BC  EB 03                            jmp     0x17576c1
017576BE  49 8B C7                         mov     rax, r15
017576C1  48 3B C3                         cmp     rax, rbx
017576C4  74 52                            je      0x1757718
017576C6  48 8D 4D C7                      lea     rcx, [rbp - 0x39]
017576CA  E8 11 17 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
017576CF  48 8B CE                         mov     rcx, rsi
017576D2  41 FF C6                         inc     r14d
017576D5  E8 16 13 00 00                   call    0x17589f0                                 ; hash 2214270382
017576DA  44 3B F0                         cmp     r14d, eax
017576DD  72 B1                            jb      0x1757690
017576DF  32 DB                            xor     bl, bl
017576E1  48 8D 4D E7                      lea     rcx, [rbp - 0x19]
017576E5  E8 F6 16 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
017576EA  4C 8B BC 24 10 01 00 00          mov     r15, qword ptr [rsp + 0x110]
017576F2  0F B6 C3                         movzx   eax, bl
017576F5  48 8B 9C 24 18 01 00 00          mov     rbx, qword ptr [rsp + 0x118]
017576FD  4C 8B B4 24 08 01 00 00          mov     r14, qword ptr [rsp + 0x108]
01757705  0F 28 B4 24 D0 00 00 00          movaps  xmm6, xmmword ptr [rsp + 0xd0]
0175770D  48 81 C4 E0 00 00 00             add     rsp, 0xe0
01757714  5F                               pop     rdi
01757715  5E                               pop     rsi
01757716  5D                               pop     rbp
01757717  C3                               ret
01757718  8B 45 7F                         mov     eax, dword ptr [rbp + 0x7f]
0175771B  0F 28 DE                         movaps  xmm3, xmm6
0175771E  C6 44 24 30 01                   mov     byte ptr [rsp + 0x30], 1
01757723  4C 8B C7                         mov     r8, rdi
01757726  89 44 24 28                      mov     dword ptr [rsp + 0x28], eax
0175772A  41 8B D6                         mov     edx, r14d
0175772D  48 8B CE                         mov     rcx, rsi
01757730  44 89 7C 24 20                   mov     dword ptr [rsp + 0x20], r15d
01757735  E8 D6 01 00 00                   call    0x1757910                                 ; hash 2987664085
0175773A  48 8B 05 DF E4 86 03             mov     rax, qword ptr [rip + 0x386e4df]          ; .data 0x4fc5c20, hash 2549221846
01757741  4C 8B B0 C8 00 00 00             mov     r14, qword ptr [rax + 0xc8]
01757748  4D 85 F6                         test    r14, r14
0175774B  0F 84 9F 01 00 00                je      0x17578f0
01757751  44 38 3D 92 78 EE 03             cmp     byte ptr [rip + 0x3ee7892], r15b          ; .data 0x563efea, hash 1925714783
01757758  48 BF A7 E7 53 AA 36 4D 4C DE    movabs  rdi, 0xde4c4d36aa53e7a7
01757762  75 3A                            jne     0x175779e
01757764  48 8D 0D A5 C1 F3 02             lea     rcx, [rip + 0x2f3c1a5]                    ; .rdata 0x4693910, hash 26349015
0175776B  49 8B C7                         mov     rax, r15
0175776E  48 89 4D B7                      mov     qword ptr [rbp - 0x49], rcx
01757772  48 FF C0                         inc     rax
01757775  44 38 3C 08                      cmp     byte ptr [rax + rcx], r15b
01757779  75 F7                            jne     0x1757772
0175777B  F2 0F 10 45 B7                   movsd   xmm0, qword ptr [rbp - 0x49]
01757780  48 8D 55 97                      lea     rdx, [rbp - 0x69]
01757784  48 8B CF                         mov     rcx, rdi
01757787  F2 0F 11 45 97                   movsd   qword ptr [rbp - 0x69], xmm0
0175778C  89 45 BF                         mov     dword ptr [rbp - 0x41], eax
0175778F  89 45 9F                         mov     dword ptr [rbp - 0x61], eax
01757792  E8 A9 4E B4 FE                   call    0x29c640                                  ; hash 90379021
01757797  C6 05 4C 78 EE 03 01             mov     byte ptr [rip + 0x3ee784c], 1             ; .data 0x563efea, hash 1925714783
0175779E  48 8B 0D 4B B1 86 03             mov     rcx, qword ptr [rip + 0x386b14b]          ; .data 0x4fc28f0, hash 3414757799
017577A5  4C 8D 45 D7                      lea     r8, [rbp - 0x29]
017577A9  48 8B 05 88 AE 86 03             mov     rax, qword ptr [rip + 0x386ae88]          ; .data 0x4fc2638, hash 208869251
017577B0  48 8D 55 A7                      lea     rdx, [rbp - 0x59]
017577B4  48 89 7D DF                      mov     qword ptr [rbp - 0x21], rdi
017577B8  48 89 45 D7                      mov     qword ptr [rbp - 0x29], rax
017577BC  48 8D 79 08                      lea     rdi, [rcx + 8]
017577C0  48 8B CF                         mov     rcx, rdi
017577C3  E8 68 3C D3 FE                   call    0x48b430                                  ; hash 2927253491
017577C8  F6 47 20 01                      test    byte ptr [rdi + 0x20], 1
017577CC  74 08                            je      0x17577d6
017577CE  48 8B CF                         mov     rcx, rdi
017577D1  E8 5A 3D D3 FE                   call    0x48b530                                  ; hash 2948675368
017577D6  8B 4D AF                         mov     ecx, dword ptr [rbp - 0x51]
017577D9  48 8B 45 A7                      mov     rax, qword ptr [rbp - 0x59]
017577DD  3B 4F 0C                         cmp     ecx, dword ptr [rdi + 0xc]
017577E0  75 09                            jne     0x17577eb
017577E2  48 3B C7                         cmp     rax, rdi
017577E5  0F 84 05 01 00 00                je      0x17578f0
017577EB  48 8B F9                         mov     rdi, rcx
017577EE  48 C1 E7 04                      shl     rdi, 4
017577F2  48 03 78 10                      add     rdi, qword ptr [rax + 0x10]
017577F6  48 8B 0F                         mov     rcx, qword ptr [rdi]
017577F9  48 85 C9                         test    rcx, rcx
017577FC  0F 84 DD 00 00 00                je      0x17578df
01757802  48 8B 01                         mov     rax, qword ptr [rcx]
01757805  FF 50 08                         call    qword ptr [rax + 8]
01757808  48 8B 15 29 AE 86 03             mov     rdx, qword ptr [rip + 0x386ae29]          ; .data 0x4fc2638, hash 208869251
0175780F  48 8B C8                         mov     rcx, rax
01757812  E8 B9 DD BA FE                   call    0x3055d0                                  ; hash 3847883720
01757817  84 C0                            test    al, al
01757819  0F 84 C0 00 00 00                je      0x17578df
0175781F  48 8B 47 08                      mov     rax, qword ptr [rdi + 8]
01757823  48 8B 37                         mov     rsi, qword ptr [rdi]
01757826  48 85 C0                         test    rax, rax
01757829  74 03                            je      0x175782e
0175782B  F0 FF 00                         lock inc dword ptr [rax]
0175782E  48 8D 4D A7                      lea     rcx, [rbp - 0x59]
01757832  48 89 45 9F                      mov     qword ptr [rbp - 0x61], rax
01757836  4C 89 7D AF                      mov     qword ptr [rbp - 0x51], r15
0175783A  48 89 75 97                      mov     qword ptr [rbp - 0x69], rsi
0175783E  4C 89 7D A7                      mov     qword ptr [rbp - 0x59], r15
01757842  E8 99 15 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
01757847  48 85 F6                         test    rsi, rsi
0175784A  0F 84 97 00 00 00                je      0x17578e7
01757850  48 8D 4D 97                      lea     rcx, [rbp - 0x69]
01757854  E8 87 15 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
01757859  49 8B BE 00 01 00 00             mov     rdi, qword ptr [r14 + 0x100]
01757860  4C 8D 45 77                      lea     r8, [rbp + 0x77]
01757864  48 89 5D 57                      mov     qword ptr [rbp + 0x57], rbx
01757868  48 8D 55 57                      lea     rdx, [rbp + 0x57]
0175786C  48 8B 5E 38                      mov     rbx, qword ptr [rsi + 0x38]
01757870  44 89 7D 77                      mov     dword ptr [rbp + 0x77], r15d
01757874  48 8D 4B 58                      lea     rcx, [rbx + 0x58]
01757878  E8 23 A5 C2 FE                   call    0x381da0                                  ; hash 2424184238, 1270493260, 3999343644
0175787D  84 C0                            test    al, al
0175787F  74 15                            je      0x1757896
01757881  8B 4D 77                         mov     ecx, dword ptr [rbp + 0x77]
01757884  48 8B 43 68                      mov     rax, qword ptr [rbx + 0x68]
01757888  48 8D 14 C8                      lea     rdx, [rax + rcx*8]
0175788C  48 85 D2                         test    rdx, rdx
0175788F  74 05                            je      0x1757896
01757891  48 8B 02                         mov     rax, qword ptr [rdx]
01757894  EB 03                            jmp     0x1757899
01757896  49 8B C7                         mov     rax, r15
01757899  48 8B 1F                         mov     rbx, qword ptr [rdi]
0175789C  48 8D 4D F7                      lea     rcx, [rbp - 9]
017578A0  0F 57 C0                         xorps   xmm0, xmm0
017578A3  48 89 45 F7                      mov     qword ptr [rbp - 9], rax
017578A7  F3 0F 11 45 07                   movss   dword ptr [rbp + 7], xmm0
017578AC  4C 89 7D FF                      mov     qword ptr [rbp - 1], r15
017578B0  4C 89 7D 0F                      mov     qword ptr [rbp + 0xf], r15
017578B4  44 89 7D 17                      mov     dword ptr [rbp + 0x17], r15d
017578B8  44 88 7D 1B                      mov     byte ptr [rbp + 0x1b], r15b
017578BC  E8 6F B5 2A FF                   call    0xa02e30                                  ; hash 3873052339
017578C1  45 33 C0                         xor     r8d, r8d
017578C4  48 8B D0                         mov     rdx, rax
017578C7  48 8B CB                         mov     rcx, rbx
017578CA  E8 81 B2 2A FF                   call    0xa02b50                                  ; hash 3054703992
017578CF  48 8D 4D C7                      lea     rcx, [rbp - 0x39]
017578D3  B3 01                            mov     bl, 1
017578D5  E8 06 15 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
017578DA  E9 02 FE FF FF                   jmp     0x17576e1
017578DF  0F 57 C0                         xorps   xmm0, xmm0
017578E2  F3 0F 7F 45 97                   movdqu  xmmword ptr [rbp - 0x69], xmm0
017578E7  48 8D 4D 97                      lea     rcx, [rbp - 0x69]
017578EB  E8 F0 14 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
017578F0  48 8D 4D C7                      lea     rcx, [rbp - 0x39]
017578F4  B3 01                            mov     bl, 1
017578F6  E8 E5 14 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
017578FB  E9 E1 FD FF FF                   jmp     0x17576e1
01757900  32 DB                            xor     bl, bl
01757902  48 8D 4D C7                      lea     rcx, [rbp - 0x39]
01757906  E8 D5 14 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
0175790B  E9 D1 FD FF FF                   jmp     0x17576e1
```

### kWeatherTickHash

`void Tick(system, float timeOfDayInHours)`: runs the weather cycle on every frame. Hooked.

| | |
|---|---|
| Source | `native\src\World.cpp:119` |
| Hash | 3840414342 |
| Secondary hash | `f0db75205ab6e8db1bc921119577dfce3a3bbcd0fbd129fccc6faf6a9ae9d6b9` |
| Address list | `0001:01755670` |
| RVA | `0x1756670` (`0x141756670` at the preferred base) |
| Size | 636 bytes, 143 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 81 EC 90 00 00 00 80 B9 ?? ?? ?? ?? 00 48 8B D9 44 0F 29 5C 24 30
```

```asm
01756670  40 53                            push    rbx
01756672  48 81 EC 90 00 00 00             sub     rsp, 0x90
01756679  80 B9 8C 00 00 00 00             cmp     byte ptr [rcx + 0x8c], 0
01756680  48 8B D9                         mov     rbx, rcx
01756683  44 0F 29 5C 24 30                movaps  xmmword ptr [rsp + 0x30], xmm11
01756689  44 0F 28 D9                      movaps  xmm11, xmm1
0175668D  0F 84 3E 02 00 00                je      0x17568d1
01756693  E8 58 23 00 00                   call    0x17589f0                                 ; hash 2214270382
01756698  85 C0                            test    eax, eax
0175669A  0F 84 31 02 00 00                je      0x17568d1
017566A0  48 8B 43 60                      mov     rax, qword ptr [rbx + 0x60]
017566A4  0F 29 7C 24 70                   movaps  xmmword ptr [rsp + 0x70], xmm7
017566A9  44 0F 29 44 24 60                movaps  xmmword ptr [rsp + 0x60], xmm8
017566AF  44 0F 29 4C 24 50                movaps  xmmword ptr [rsp + 0x50], xmm9
017566B5  44 0F 29 54 24 40                movaps  xmmword ptr [rsp + 0x40], xmm10
017566BB  F3 44 0F 10 15 B0 91 2A 03       movss   xmm10, dword ptr [rip + 0x32a91b0]        ; .rdata 0x49ff874, hash 653919276
017566C4  48 85 C0                         test    rax, rax
017566C7  74 0A                            je      0x17566d3
017566C9  F3 0F 10 80 40 01 00 00          movss   xmm0, dword ptr [rax + 0x140]
017566D1  EB 04                            jmp     0x17566d7
017566D3  41 0F 28 C2                      movaps  xmm0, xmm10
017566D7  41 0F 28 FB                      movaps  xmm7, xmm11
017566DB  F3 0F 5C F8                      subss   xmm7, xmm0
017566DF  0F 28 C7                         movaps  xmm0, xmm7
017566E2  E8 25 34 39 02                   call    0x3ae9b0c                                 ; hash 188416731
017566E7  85 C0                            test    eax, eax
017566E9  74 0A                            je      0x17566f5
017566EB  F3 0F 10 05 CD 97 2A 03          movss   xmm0, dword ptr [rip + 0x32a97cd]         ; .rdata 0x49ffec0, hash 697042058
017566F3  EB 08                            jmp     0x17566fd
017566F5  F3 0F 10 05 D7 91 2A 03          movss   xmm0, dword ptr [rip + 0x32a91d7]         ; .rdata 0x49ff8d4, hash 672400475
017566FD  F3 44 0F 10 0D 9A BA 2A 03       movss   xmm9, dword ptr [rip + 0x32aba9a]         ; .rdata 0x4a021a0, hash 372969045
01756706  0F 28 D7                         movaps  xmm2, xmm7
01756709  F3 0F 5C D0                      subss   xmm2, xmm0
0175670D  0F 28 CF                         movaps  xmm1, xmm7
01756710  41 0F 54 C9                      andps   xmm1, xmm9
01756714  0F 28 C2                         movaps  xmm0, xmm2
01756717  41 0F 54 C1                      andps   xmm0, xmm9
0175671B  0F 2F C8                         comiss  xmm1, xmm0
0175671E  72 03                            jb      0x1756723
01756720  0F 28 FA                         movaps  xmm7, xmm2
01756723  45 0F 57 C0                      xorps   xmm8, xmm8
01756727  0F 29 B4 24 80 00 00 00          movaps  xmmword ptr [rsp + 0x80], xmm6
0175672F  41 0F 2F F8                      comiss  xmm7, xmm8
01756733  0F 86 C2 00 00 00                jbe     0x17567fb
01756739  F3 0F 10 B3 A8 00 00 00          movss   xmm6, dword ptr [rbx + 0xa8]
01756741  0F 28 C7                         movaps  xmm0, xmm7
01756744  F3 0F 5C 73 70                   subss   xmm6, dword ptr [rbx + 0x70]
01756749  41 0F 54 C1                      andps   xmm0, xmm9
0175674D  F3 41 0F 5F F0                   maxss   xmm6, xmm8
01756752  0F 2F C6                         comiss  xmm0, xmm6
01756755  0F 86 4D 01 00 00                jbe     0x17568a8
0175675B  0F 1F 44 00 00                   nop     dword ptr [rax + rax]
01756760  41 0F 2F F0                      comiss  xmm6, xmm8
01756764  0F 86 8D 00 00 00                jbe     0x17567f7
0175676A  48 8B 4B 60                      mov     rcx, qword ptr [rbx + 0x60]
0175676E  48 85 C9                         test    rcx, rcx
01756771  74 0A                            je      0x175677d
01756773  F3 0F 10 89 40 01 00 00          movss   xmm1, dword ptr [rcx + 0x140]
0175677B  EB 04                            jmp     0x1756781
0175677D  41 0F 28 CA                      movaps  xmm1, xmm10
01756781  F3 0F 58 CE                      addss   xmm1, xmm6
01756785  E8 26 04 75 FF                   call    0xea6bb0                                  ; kKeepTimeHash
0175678A  8B 93 80 00 00 00                mov     edx, dword ptr [rbx + 0x80]
01756790  F3 0F 5C FE                      subss   xmm7, xmm6
01756794  FF C2                            inc     edx
01756796  48 8B CB                         mov     rcx, rbx
01756799  E8 A2 1B 00 00                   call    0x1758340                                 ; hash 1428100262
0175679E  80 BB 84 00 00 00 00             cmp     byte ptr [rbx + 0x84], 0
017567A5  0F 57 C0                         xorps   xmm0, xmm0
017567A8  F3 0F 7F 44 24 20                movdqu  xmmword ptr [rsp + 0x20], xmm0
017567AE  74 08                            je      0x17567b8
017567B0  8B 93 88 00 00 00                mov     edx, dword ptr [rbx + 0x88]
017567B6  EB 06                            jmp     0x17567be
017567B8  8B 93 90 00 00 00                mov     edx, dword ptr [rbx + 0x90]
017567BE  4C 8D 44 24 20                   lea     r8, [rsp + 0x20]
017567C3  48 8B CB                         mov     rcx, rbx
017567C6  E8 D5 29 00 00                   call    0x17591a0                                 ; hash 2564632219
017567CB  84 C0                            test    al, al
017567CD  74 0A                            je      0x17567d9
017567CF  F3 0F 10 B3 A8 00 00 00          movss   xmm6, dword ptr [rbx + 0xa8]
017567D7  EB 04                            jmp     0x17567dd
017567D9  41 0F 28 F0                      movaps  xmm6, xmm8
017567DD  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
017567E2  E8 F9 25 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
017567E7  0F 28 C7                         movaps  xmm0, xmm7
017567EA  41 0F 54 C1                      andps   xmm0, xmm9
017567EE  0F 2F C6                         comiss  xmm0, xmm6
017567F1  0F 87 69 FF FF FF                ja      0x1756760
017567F7  41 0F 2F F8                      comiss  xmm7, xmm8
017567FB  0F 83 A7 00 00 00                jae     0x17568a8
01756801  F3 0F 10 73 70                   movss   xmm6, dword ptr [rbx + 0x70]
01756806  0F 28 C7                         movaps  xmm0, xmm7
01756809  41 0F 54 C1                      andps   xmm0, xmm9
0175680D  0F 2F C6                         comiss  xmm0, xmm6
01756810  0F 86 92 00 00 00                jbe     0x17568a8
01756816  48 8B 4B 60                      mov     rcx, qword ptr [rbx + 0x60]
0175681A  48 85 C9                         test    rcx, rcx
0175681D  74 0A                            je      0x1756829
0175681F  F3 0F 10 89 40 01 00 00          movss   xmm1, dword ptr [rcx + 0x140]
01756827  EB 04                            jmp     0x175682d
01756829  41 0F 28 CA                      movaps  xmm1, xmm10
0175682D  F3 0F 5C CE                      subss   xmm1, xmm6
01756831  E8 7A 03 75 FF                   call    0xea6bb0                                  ; kKeepTimeHash
01756836  8B 93 80 00 00 00                mov     edx, dword ptr [rbx + 0x80]
0175683C  F3 0F 58 FE                      addss   xmm7, xmm6
01756840  FF CA                            dec     edx
01756842  48 8B CB                         mov     rcx, rbx
01756845  E8 F6 1A 00 00                   call    0x1758340                                 ; hash 1428100262
0175684A  80 BB 84 00 00 00 00             cmp     byte ptr [rbx + 0x84], 0
01756851  0F 57 C0                         xorps   xmm0, xmm0
01756854  F3 0F 7F 44 24 20                movdqu  xmmword ptr [rsp + 0x20], xmm0
0175685A  74 08                            je      0x1756864
0175685C  8B 93 88 00 00 00                mov     edx, dword ptr [rbx + 0x88]
01756862  EB 06                            jmp     0x175686a
01756864  8B 93 90 00 00 00                mov     edx, dword ptr [rbx + 0x90]
0175686A  4C 8D 44 24 20                   lea     r8, [rsp + 0x20]
0175686F  48 8B CB                         mov     rcx, rbx
01756872  E8 29 29 00 00                   call    0x17591a0                                 ; hash 2564632219
01756877  84 C0                            test    al, al
01756879  74 0A                            je      0x1756885
0175687B  F3 0F 10 B3 A8 00 00 00          movss   xmm6, dword ptr [rbx + 0xa8]
01756883  EB 04                            jmp     0x1756889
01756885  41 0F 28 F0                      movaps  xmm6, xmm8
01756889  48 8D 4C 24 20                   lea     rcx, [rsp + 0x20]
0175688E  E8 4D 25 B3 FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
01756893  0F 28 C7                         movaps  xmm0, xmm7
01756896  F3 0F 11 73 70                   movss   dword ptr [rbx + 0x70], xmm6
0175689B  41 0F 54 C1                      andps   xmm0, xmm9
0175689F  0F 2F C6                         comiss  xmm0, xmm6
017568A2  0F 87 6E FF FF FF                ja      0x1756816
017568A8  F3 0F 58 7B 70                   addss   xmm7, dword ptr [rbx + 0x70]
017568AD  44 0F 28 54 24 40                movaps  xmm10, xmmword ptr [rsp + 0x40]
017568B3  44 0F 28 4C 24 50                movaps  xmm9, xmmword ptr [rsp + 0x50]
017568B9  44 0F 28 44 24 60                movaps  xmm8, xmmword ptr [rsp + 0x60]
017568BF  0F 28 B4 24 80 00 00 00          movaps  xmm6, xmmword ptr [rsp + 0x80]
017568C7  F3 0F 11 7B 70                   movss   dword ptr [rbx + 0x70], xmm7
017568CC  0F 28 7C 24 70                   movaps  xmm7, xmmword ptr [rsp + 0x70]
017568D1  48 8B 4B 60                      mov     rcx, qword ptr [rbx + 0x60]
017568D5  41 0F 28 CB                      movaps  xmm1, xmm11
017568D9  44 0F 28 5C 24 30                movaps  xmm11, xmmword ptr [rsp + 0x30]
017568DF  48 81 C4 90 00 00 00             add     rsp, 0x90
017568E6  5B                               pop     rbx
017568E7  E9 C4 02 75 FF                   jmp     0xea6bb0                                  ; kKeepTimeHash
```

### kKeepTimeHash

Passes the time of day on to the environment system: what the weather tick does when the cycle is switched off.

| | |
|---|---|
| Source | `native\src\World.cpp:120` |
| Hash | 989664331 |
| Secondary hash | `b4ec02926e71c5cf274a3f0a324a7d7993171e8adad21d6524679ad1934f56cc` |
| Address list | `0001:00ea5bb0` |
| RVA | `0xEA6BB0` (`0x140EA6BB0` at the preferred base) |
| Size | 221 bytes, 49 instructions |

Signature, at the function's start + 0x0:

```
40 53 48 83 EC 40 0F 29 74 24 30 48 8B D9 0F 28 F1 44 0F 29 44 24 20
```

```asm
00EA6BB0  40 53                            push    rbx
00EA6BB2  48 83 EC 40                      sub     rsp, 0x40
00EA6BB6  0F 29 74 24 30                   movaps  xmmword ptr [rsp + 0x30], xmm6
00EA6BBB  48 8B D9                         mov     rbx, rcx
00EA6BBE  0F 28 F1                         movaps  xmm6, xmm1
00EA6BC1  44 0F 29 44 24 20                movaps  xmmword ptr [rsp + 0x20], xmm8
00EA6BC7  F3 0F 5C B1 40 01 00 00          subss   xmm6, dword ptr [rcx + 0x140]
00EA6BCF  44 0F 28 C1                      movaps  xmm8, xmm1
00EA6BD3  0F 28 C6                         movaps  xmm0, xmm6
00EA6BD6  E8 31 2F C4 02                   call    0x3ae9b0c                                 ; hash 188416731
00EA6BDB  F3 0F 10 2D F1 8C B5 03          movss   xmm5, dword ptr [rip + 0x3b58cf1]         ; .rdata 0x49ff8d4, hash 672400475
00EA6BE3  85 C0                            test    eax, eax
00EA6BE5  74 0A                            je      0xea6bf1
00EA6BE7  F3 0F 10 05 D1 92 B5 03          movss   xmm0, dword ptr [rip + 0x3b592d1]         ; .rdata 0x49ffec0, hash 697042058
00EA6BEF  EB 03                            jmp     0xea6bf4
00EA6BF1  0F 28 C5                         movaps  xmm0, xmm5
00EA6BF4  0F 28 D6                         movaps  xmm2, xmm6
00EA6BF7  0F 28 CE                         movaps  xmm1, xmm6
00EA6BFA  0F 54 0D 9F B5 B5 03             andps   xmm1, xmmword ptr [rip + 0x3b5b59f]       ; .rdata 0x4a021a0, hash 372969045
00EA6C01  F3 0F 5C D0                      subss   xmm2, xmm0
00EA6C05  0F 28 C2                         movaps  xmm0, xmm2
00EA6C08  0F 54 05 91 B5 B5 03             andps   xmm0, xmmword ptr [rip + 0x3b5b591]       ; .rdata 0x4a021a0, hash 372969045
00EA6C0F  0F 2F C8                         comiss  xmm1, xmm0
00EA6C12  72 03                            jb      0xea6c17
00EA6C14  0F 28 F2                         movaps  xmm6, xmm2
00EA6C17  48 8D 4B 48                      lea     rcx, [rbx + 0x48]
00EA6C1B  41 B8 01 00 00 00                mov     r8d, 1
00EA6C21  0F 28 CE                         movaps  xmm1, xmm6
00EA6C24  E8 E7 12 00 00                   call    0xea7f10                                  ; hash 1775641246
00EA6C29  0F 28 CD                         movaps  xmm1, xmm5
00EA6C2C  41 0F 28 C0                      movaps  xmm0, xmm8
00EA6C30  E8 73 31 2B 03                   call    0x4159da8                                 ; hash 103940621
00EA6C35  0F 28 C8                         movaps  xmm1, xmm0
00EA6C38  F3 0F 11 83 40 01 00 00          movss   dword ptr [rbx + 0x140], xmm0
00EA6C40  F3 0F 5C 8B 44 01 00 00          subss   xmm1, dword ptr [rbx + 0x144]
00EA6C48  0F 54 0D 51 B5 B5 03             andps   xmm1, xmmword ptr [rip + 0x3b5b551]       ; .rdata 0x4a021a0, hash 372969045
00EA6C4F  0F 2F 0D 9E 85 B5 03             comiss  xmm1, dword ptr [rip + 0x3b5859e]         ; .rdata 0x49ff1f4, hash 678823011
00EA6C56  76 18                            jbe     0xea6c70
00EA6C58  48 8B 0D 81 BF 11 04             mov     rcx, qword ptr [rip + 0x411bf81]          ; .data 0x4fc2be0, hash 1931610229
00EA6C5F  48 8B 01                         mov     rax, qword ptr [rcx]
00EA6C62  FF 90 F8 00 00 00                call    qword ptr [rax + 0xf8]
00EA6C68  F3 0F 10 83 40 01 00 00          movss   xmm0, dword ptr [rbx + 0x140]
00EA6C70  44 0F 28 44 24 20                movaps  xmm8, xmmword ptr [rsp + 0x20]
00EA6C76  F3 0F 5C C6                      subss   xmm0, xmm6
00EA6C7A  0F 28 74 24 30                   movaps  xmm6, xmmword ptr [rsp + 0x30]
00EA6C7F  F3 0F 11 83 44 01 00 00          movss   dword ptr [rbx + 0x144], xmm0
00EA6C87  48 83 C4 40                      add     rsp, 0x40
00EA6C8B  5B                               pop     rbx
00EA6C8C  C3                               ret
```

### kTimeUpdateHash

`void Update(system, float delta, context)`: the per-frame update of gameTimeSystem. Hooked.

| | |
|---|---|
| Source | `native\src\World.cpp:121` |
| Hash | 4103279179 |
| Secondary hash | `afe50261c39460954b1dad13f5647b4c44cda02a50673538dafc2df3d78a9931` |
| Address list | `0001:01f8fc40` |
| RVA | `0x1F90C40` (`0x141F90C40` at the preferred base) |
| Size | 2291 bytes, 546 instructions |

Signature, at the function's start + 0x0:

```
48 8B C4 55 53 56 57 41 56 48 8D 68 B8 48 81 EC 20 01 00 00
```

```asm
01F90C40  48 8B C4                         mov     rax, rsp
01F90C43  55                               push    rbp
01F90C44  53                               push    rbx
01F90C45  56                               push    rsi
01F90C46  57                               push    rdi
01F90C47  41 56                            push    r14
01F90C49  48 8D 68 B8                      lea     rbp, [rax - 0x48]
01F90C4D  48 81 EC 20 01 00 00             sub     rsp, 0x120
01F90C54  4C 89 78 C8                      mov     qword ptr [rax - 0x38], r15
01F90C58  4C 8B F1                         mov     r14, rcx
01F90C5B  0F 29 70 B8                      movaps  xmmword ptr [rax - 0x48], xmm6
01F90C5F  48 83 C1 68                      add     rcx, 0x68
01F90C63  F3 41 0F 10 30                   movss   xmm6, dword ptr [r8]
01F90C68  49 8B F0                         mov     rsi, r8
01F90C6B  44 0F 29 48 98                   movaps  xmmword ptr [rax - 0x68], xmm9
01F90C70  44 0F 28 C9                      movaps  xmm9, xmm1
01F90C74  E8 07 AD 80 01                   call    0x379b980                                 ; hash 4056026290
01F90C79  0F 5A C6                         cvtps2pd xmm0, xmm6
01F90C7C  33 FF                            xor     edi, edi
01F90C7E  49 8D 8E 80 00 00 00             lea     rcx, [r14 + 0x80]
01F90C85  F2 0F 59 05 7B 11 FB 02          mulsd   xmm0, qword ptr [rip + 0x2fb117b]         ; .data 0x4f41e08, hash 3151104823
01F90C8D  F2 48 0F 2C C0                   cvttsd2si rax, xmm0
01F90C92  49 01 46 60                      add     qword ptr [r14 + 0x60], rax
01F90C96  8B C7                            mov     eax, edi
01F90C98  41 86 46 68                      xchg    byte ptr [r14 + 0x68], al
01F90C9C  E8 DF AC 80 01                   call    0x379b980                                 ; hash 4056026290
01F90CA1  0F 57 C0                         xorps   xmm0, xmm0
01F90CA4  49 8D 8E 90 00 00 00             lea     rcx, [r14 + 0x90]
01F90CAB  F3 41 0F 5A C1                   cvtss2sd xmm0, xmm9
01F90CB0  F2 0F 59 05 50 11 FB 02          mulsd   xmm0, qword ptr [rip + 0x2fb1150]         ; .data 0x4f41e08, hash 3151104823
01F90CB8  F2 48 0F 2C C0                   cvttsd2si rax, xmm0
01F90CBD  49 01 46 78                      add     qword ptr [r14 + 0x78], rax
01F90CC1  8B C7                            mov     eax, edi
01F90CC3  41 86 86 80 00 00 00             xchg    byte ptr [r14 + 0x80], al
01F90CCA  F3 0F 10 36                      movss   xmm6, dword ptr [rsi]
01F90CCE  E8 AD AC 80 01                   call    0x379b980                                 ; hash 4056026290
01F90CD3  0F 5A C6                         cvtps2pd xmm0, xmm6
01F90CD6  F2 0F 59 05 2A 11 FB 02          mulsd   xmm0, qword ptr [rip + 0x2fb112a]         ; .data 0x4f41e08, hash 3151104823
01F90CDE  F2 48 0F 2C C0                   cvttsd2si rax, xmm0
01F90CE3  49 01 86 88 00 00 00             add     qword ptr [r14 + 0x88], rax
01F90CEA  8B C7                            mov     eax, edi
01F90CEC  41 86 86 90 00 00 00             xchg    byte ptr [r14 + 0x90], al
01F90CF3  41 8B 86 C0 31 06 00             mov     eax, dword ptr [r14 + 0x631c0]
01F90CFA  85 C0                            test    eax, eax
01F90CFC  74 44                            je      0x1f90d42
01F90CFE  66 90                            nop
01F90D00  0F 57 C0                         xorps   xmm0, xmm0
01F90D03  48 8D 54 24 70                   lea     rdx, [rsp + 0x70]
01F90D08  49 8D 8E 40 31 03 00             lea     rcx, [r14 + 0x33140]
01F90D0F  F3 0F 7F 44 24 70                movdqu  xmmword ptr [rsp + 0x70], xmm0
01F90D15  E8 E6 55 00 00                   call    0x1f96300                                 ; hash 622931800
01F90D1A  41 B8 01 00 00 00                mov     r8d, 1
01F90D20  48 8D 54 24 70                   lea     rdx, [rsp + 0x70]
01F90D25  49 8B CE                         mov     rcx, r14
01F90D28  E8 C3 3D 00 00                   call    0x1f94af0                                 ; hash 2682788900
01F90D2D  48 8D 4C 24 70                   lea     rcx, [rsp + 0x70]
01F90D32  E8 A9 80 2F FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
01F90D37  41 8B 86 C0 31 06 00             mov     eax, dword ptr [r14 + 0x631c0]
01F90D3E  85 C0                            test    eax, eax
01F90D40  75 BE                            jne     0x1f90d00
01F90D42  41 8B 86 40 EB 06 00             mov     eax, dword ptr [r14 + 0x6eb40]
01F90D49  85 C0                            test    eax, eax
01F90D4B  74 3E                            je      0x1f90d8b
01F90D4D  0F 1F 00                         nop     dword ptr [rax]
01F90D50  0F 57 C0                         xorps   xmm0, xmm0
01F90D53  48 8D 55 80                      lea     rdx, [rbp - 0x80]
01F90D57  49 8D 8E C0 BA 06 00             lea     rcx, [r14 + 0x6bac0]
01F90D5E  F3 0F 7F 45 80                   movdqu  xmmword ptr [rbp - 0x80], xmm0
01F90D63  E8 88 56 00 00                   call    0x1f963f0                                 ; hash 4180684567
01F90D68  45 33 C0                         xor     r8d, r8d
01F90D6B  48 8D 55 80                      lea     rdx, [rbp - 0x80]
01F90D6F  49 8B CE                         mov     rcx, r14
01F90D72  E8 79 3D 00 00                   call    0x1f94af0                                 ; hash 2682788900
01F90D77  48 8D 4D 80                      lea     rcx, [rbp - 0x80]
01F90D7B  E8 60 80 2F FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
01F90D80  41 8B 86 40 EB 06 00             mov     eax, dword ptr [r14 + 0x6eb40]
01F90D87  85 C0                            test    eax, eax
01F90D89  75 C5                            jne     0x1f90d50
01F90D8B  41 8B 86 48 BA 06 00             mov     eax, dword ptr [r14 + 0x6ba48]
01F90D92  85 C0                            test    eax, eax
01F90D94  0F 84 38 01 00 00                je      0x1f90ed2
01F90D9A  49 8D B6 30 01 03 00             lea     rsi, [r14 + 0x30130]
01F90DA1  49 8D 9E 20 01 00 00             lea     rbx, [r14 + 0x120]
01F90DA8  0F 1F 84 00 00 00 00 00          nop     dword ptr [rax + rax]
01F90DB0  48 8D 55 58                      lea     rdx, [rbp + 0x58]
01F90DB4  49 8D 8E 00 32 06 00             lea     rcx, [r14 + 0x63200]
01F90DBB  E8 E0 4F 00 00                   call    0x1f95da0                                 ; hash 1036330016
01F90DC0  44 0F B7 03                      movzx   r8d, word ptr [rbx]
01F90DC4  0F B7 16                         movzx   edx, word ptr [rsi]
01F90DC7  44 8B 55 58                      mov     r10d, dword ptr [rbp + 0x58]
01F90DCB  0F 1F 44 00 00                   nop     dword ptr [rax + rax]
01F90DD0  66 83 FA FF                      cmp     dx, -1
01F90DD4  74 7A                            je      0x1f90e50
01F90DD6  0F BF C2                         movsx   eax, dx
01F90DD9  8B C8                            mov     ecx, eax
01F90DDB  4C 8D 0C 40                      lea     r9, [rax + rax*2]
01F90DDF  4A 8B 44 CE 10                   mov     rax, qword ptr [rsi + r9*8 + 0x10]
01F90DE4  44 39 90 88 00 00 00             cmp     dword ptr [rax + 0x88], r10d
01F90DEB  74 08                            je      0x1f90df5
01F90DED  42 0F B7 54 CE 0A                movzx   edx, word ptr [rsi + r9*8 + 0xa]
01F90DF3  EB DB                            jmp     0x1f90dd0
01F90DF5  48 8D 04 49                      lea     rax, [rcx + rcx*2]
01F90DF9  44 0F BF 4C C6 08                movsx   r9d, word ptr [rsi + rax*8 + 8]
01F90DFF  44 0F BF 44 C6 0A                movsx   r8d, word ptr [rsi + rax*8 + 0xa]
01F90E05  66 41 83 F9 FF                   cmp     r9w, -1
01F90E0A  75 06                            jne     0x1f90e12
01F90E0C  66 44 89 06                      mov     word ptr [rsi], r8w
01F90E10  EB 0D                            jmp     0x1f90e1f
01F90E12  41 8B C1                         mov     eax, r9d
01F90E15  48 8D 04 40                      lea     rax, [rax + rax*2]
01F90E19  66 44 89 44 C6 0A                mov     word ptr [rsi + rax*8 + 0xa], r8w
01F90E1F  66 41 83 F8 FF                   cmp     r8w, -1
01F90E24  75 12                            jne     0x1f90e38
01F90E26  48 8B CE                         mov     rcx, rsi
01F90E29  66 44 89 4E 02                   mov     word ptr [rsi + 2], r9w
01F90E2E  E8 4D 5F 00 00                   call    0x1f96d80                                 ; hash 1997610559
01F90E33  E9 8B 00 00 00                   jmp     0x1f90ec3
01F90E38  41 8B C0                         mov     eax, r8d
01F90E3B  48 8B CE                         mov     rcx, rsi
01F90E3E  48 8D 04 40                      lea     rax, [rax + rax*2]
01F90E42  66 44 89 4C C6 08                mov     word ptr [rsi + rax*8 + 8], r9w
01F90E48  E8 33 5F 00 00                   call    0x1f96d80                                 ; hash 1997610559
01F90E4D  EB 74                            jmp     0x1f90ec3
01F90E4F  90                               nop
01F90E50  66 41 83 F8 FF                   cmp     r8w, -1
01F90E55  74 6C                            je      0x1f90ec3
01F90E57  41 0F BF C0                      movsx   eax, r8w
01F90E5B  8B C8                            mov     ecx, eax
01F90E5D  48 8D 14 40                      lea     rdx, [rax + rax*2]
01F90E61  48 8B 44 D3 10                   mov     rax, qword ptr [rbx + rdx*8 + 0x10]
01F90E66  44 39 90 88 00 00 00             cmp     dword ptr [rax + 0x88], r10d
01F90E6D  74 08                            je      0x1f90e77
01F90E6F  44 0F B7 44 D3 0A                movzx   r8d, word ptr [rbx + rdx*8 + 0xa]
01F90E75  EB D9                            jmp     0x1f90e50
01F90E77  48 8D 04 49                      lea     rax, [rcx + rcx*2]
01F90E7B  44 0F BF 4C C3 08                movsx   r9d, word ptr [rbx + rax*8 + 8]
01F90E81  0F BF 54 C3 0A                   movsx   edx, word ptr [rbx + rax*8 + 0xa]
01F90E86  66 41 83 F9 FF                   cmp     r9w, -1
01F90E8B  75 05                            jne     0x1f90e92
01F90E8D  66 89 13                         mov     word ptr [rbx], dx
01F90E90  EB 0C                            jmp     0x1f90e9e
01F90E92  41 8B C1                         mov     eax, r9d
01F90E95  48 8D 04 40                      lea     rax, [rax + rax*2]
01F90E99  66 89 54 C3 0A                   mov     word ptr [rbx + rax*8 + 0xa], dx
01F90E9E  66 83 FA FF                      cmp     dx, -1
01F90EA2  75 07                            jne     0x1f90eab
01F90EA4  66 44 89 4B 02                   mov     word ptr [rbx + 2], r9w
01F90EA9  EB 0C                            jmp     0x1f90eb7
01F90EAB  8B C2                            mov     eax, edx
01F90EAD  48 8D 04 40                      lea     rax, [rax + rax*2]
01F90EB1  66 44 89 4C C3 08                mov     word ptr [rbx + rax*8 + 8], r9w
01F90EB7  41 0F B7 D0                      movzx   edx, r8w
01F90EBB  48 8B CB                         mov     rcx, rbx
01F90EBE  E8 CD 5B 00 00                   call    0x1f96a90                                 ; hash 2472877696
01F90EC3  41 8B 86 48 BA 06 00             mov     eax, dword ptr [r14 + 0x6ba48]
01F90ECA  85 C0                            test    eax, eax
01F90ECC  0F 85 DE FE FF FF                jne     0x1f90db0
01F90ED2  41 8B 86 8C EB 06 00             mov     eax, dword ptr [r14 + 0x6eb8c]
01F90ED9  83 E8 01                         sub     eax, 1
01F90EDC  4C 63 F8                         movsxd  r15, eax
01F90EDF  0F 88 E5 00 00 00                js      0x1f90fca
01F90EE5  4C 89 A4 24 18 01 00 00          mov     qword ptr [rsp + 0x118], r12
01F90EED  0F 1F 00                         nop     dword ptr [rax]
01F90EF0  49 8B 86 80 EB 06 00             mov     rax, qword ptr [r14 + 0x6eb80]
01F90EF7  49 8B D6                         mov     rdx, r14
01F90EFA  4A 8B 0C F8                      mov     rcx, qword ptr [rax + r15*8]
01F90EFE  48 8B 01                         mov     rax, qword ptr [rcx]
01F90F01  FF 50 18                         call    qword ptr [rax + 0x18]
01F90F04  49 8B 86 80 EB 06 00             mov     rax, qword ptr [r14 + 0x6eb80]
01F90F0B  4A 8B 0C F8                      mov     rcx, qword ptr [rax + r15*8]
01F90F0F  48 8B 01                         mov     rax, qword ptr [rcx]
01F90F12  FF 50 10                         call    qword ptr [rax + 0x10]
01F90F15  84 C0                            test    al, al
01F90F17  0F 84 9B 00 00 00                je      0x1f90fb8
01F90F1D  49 8B 8E 80 EB 06 00             mov     rcx, qword ptr [r14 + 0x6eb80]
01F90F24  45 8B A6 8C EB 06 00             mov     r12d, dword ptr [r14 + 0x6eb8c]
01F90F2B  49 FF CC                         dec     r12
01F90F2E  4A 8D 14 F9                      lea     rdx, [rcx + r15*8]
01F90F32  4E 8D 24 E1                      lea     r12, [rcx + r12*8]
01F90F36  49 3B D4                         cmp     rdx, r12
01F90F39  73 40                            jae     0x1f90f7b
01F90F3B  49 8B 04 24                      mov     rax, qword ptr [r12]
01F90F3F  49 89 3C 24                      mov     qword ptr [r12], rdi
01F90F43  48 8B 1A                         mov     rbx, qword ptr [rdx]
01F90F46  48 89 02                         mov     qword ptr [rdx], rax
01F90F49  48 85 DB                         test    rbx, rbx
01F90F4C  74 2D                            je      0x1f90f7b
01F90F4E  48 8B 03                         mov     rax, qword ptr [rbx]
01F90F51  48 8B CB                         mov     rcx, rbx
01F90F54  FF 10                            call    qword ptr [rax]
01F90F56  4C 8B 03                         mov     r8, qword ptr [rbx]
01F90F59  33 D2                            xor     edx, edx
01F90F5B  48 8B CB                         mov     rcx, rbx
01F90F5E  48 8B F0                         mov     rsi, rax
01F90F61  41 FF 50 08                      call    qword ptr [r8 + 8]
01F90F65  4C 8B 06                         mov     r8, qword ptr [rsi]
01F90F68  48 8D 55 B0                      lea     rdx, [rbp - 0x50]
01F90F6C  48 8B CE                         mov     rcx, rsi
01F90F6F  48 89 5D B0                      mov     qword ptr [rbp - 0x50], rbx
01F90F73  48 89 7D B8                      mov     qword ptr [rbp - 0x48], rdi
01F90F77  41 FF 50 20                      call    qword ptr [r8 + 0x20]
01F90F7B  49 8B 34 24                      mov     rsi, qword ptr [r12]
01F90F7F  48 85 F6                         test    rsi, rsi
01F90F82  74 2D                            je      0x1f90fb1
01F90F84  48 8B 06                         mov     rax, qword ptr [rsi]
01F90F87  48 8B CE                         mov     rcx, rsi
01F90F8A  FF 10                            call    qword ptr [rax]
01F90F8C  4C 8B 06                         mov     r8, qword ptr [rsi]
01F90F8F  33 D2                            xor     edx, edx
01F90F91  48 8B CE                         mov     rcx, rsi
01F90F94  48 8B D8                         mov     rbx, rax
01F90F97  41 FF 50 08                      call    qword ptr [r8 + 8]
01F90F9B  4C 8B 03                         mov     r8, qword ptr [rbx]
01F90F9E  48 8D 55 C0                      lea     rdx, [rbp - 0x40]
01F90FA2  48 8B CB                         mov     rcx, rbx
01F90FA5  48 89 75 C0                      mov     qword ptr [rbp - 0x40], rsi
01F90FA9  48 89 7D C8                      mov     qword ptr [rbp - 0x38], rdi
01F90FAD  41 FF 50 20                      call    qword ptr [r8 + 0x20]
01F90FB1  41 FF 8E 8C EB 06 00             dec     dword ptr [r14 + 0x6eb8c]
01F90FB8  49 83 EF 01                      sub     r15, 1
01F90FBC  0F 89 2E FF FF FF                jns     0x1f90ef0
01F90FC2  4C 8B A4 24 18 01 00 00          mov     r12, qword ptr [rsp + 0x118]
01F90FCA  49 8B 8E E8 00 00 00             mov     rcx, qword ptr [r14 + 0xe8]
01F90FD1  48 8B 01                         mov     rax, qword ptr [rcx]
01F90FD4  FF 90 D8 00 00 00                call    qword ptr [rax + 0xd8]
01F90FDA  84 C0                            test    al, al
01F90FDC  0F 85 82 02 00 00                jne     0x1f91264
01F90FE2  48 8B 0D 1F FD 2B 03             mov     rcx, qword ptr [rip + 0x32bfd1f]          ; .data 0x5250d08
01F90FE9  48 85 C9                         test    rcx, rcx
01F90FEC  0F 84 76 01 00 00                je      0x1f91168
01F90FF2  8B 41 58                         mov     eax, dword ptr [rcx + 0x58]
01F90FF5  85 C0                            test    eax, eax
01F90FF7  0F 84 6B 01 00 00                je      0x1f91168
01F90FFD  40 38 79 5C                      cmp     byte ptr [rcx + 0x5c], dil
01F91001  0F 85 61 01 00 00                jne     0x1f91168
01F91007  49 8B 06                         mov     rax, qword ptr [r14]
01F9100A  48 8D 55 50                      lea     rdx, [rbp + 0x50]
01F9100E  49 8B CE                         mov     rcx, r14
01F91011  44 0F 29 84 24 F0 00 00 00       movaps  xmmword ptr [rsp + 0xf0], xmm8
01F9101A  FF 90 C8 01 00 00                call    qword ptr [rax + 0x1c8]
01F91020  0F 57 C0                         xorps   xmm0, xmm0
01F91023  45 0F 57 C0                      xorps   xmm8, xmm8
01F91027  44 8B 10                         mov     r10d, dword ptr [rax]
01F9102A  41 8B C2                         mov     eax, r10d
01F9102D  99                               cdq
01F9102E  F7 3D 94 7B D5 02                idiv    dword ptr [rip + 0x2d57b94]               ; .data 0x4ce8bc8, hash 1232799361
01F91034  8B C2                            mov     eax, edx
01F91036  99                               cdq
01F91037  F7 3D 3B 7B D5 02                idiv    dword ptr [rip + 0x2d57b3b]               ; .data 0x4ce8b78, hash 1452345109
01F9103D  44 8B C8                         mov     r9d, eax
01F91040  41 8B C2                         mov     eax, r10d
01F91043  99                               cdq
01F91044  F7 3D DE 7A D5 02                idiv    dword ptr [rip + 0x2d57ade]               ; .data 0x4ce8b28, hash 1104741921
01F9104A  F3 4D 0F 2A C1                   cvtsi2ss xmm8, r9
01F9104F  8B C2                            mov     eax, edx
01F91051  99                               cdq
01F91052  F7 3D 70 7B D5 02                idiv    dword ptr [rip + 0x2d57b70]               ; .data 0x4ce8bc8, hash 1232799361
01F91058  F3 44 0F 59 05 EF DF A6 02       mulss   xmm8, dword ptr [rip + 0x2a6dfef]         ; .rdata 0x49ff050, hash 685835402
01F91061  8B C8                            mov     ecx, eax
01F91063  41 8B C2                         mov     eax, r10d
01F91066  99                               cdq
01F91067  F7 3D 0B 7B D5 02                idiv    dword ptr [rip + 0x2d57b0b]               ; .data 0x4ce8b78, hash 1452345109
01F9106D  F3 48 0F 2A C1                   cvtsi2ss xmm0, rcx
01F91072  B8 C5 B3 A2 91                   mov     eax, 0x91a2b3c5
01F91077  69 CA 10 27 00 00                imul    ecx, edx, 0x2710
01F9107D  F3 44 0F 58 C0                   addss   xmm8, xmm0
01F91082  0F 57 C0                         xorps   xmm0, xmm0
01F91085  F7 E1                            mul     ecx
01F91087  C1 EA 0B                         shr     edx, 0xb
01F9108A  8B C2                            mov     eax, edx
01F9108C  F3 48 0F 2A C0                   cvtsi2ss xmm0, rax
01F91091  48 8B 05 70 FC 2B 03             mov     rax, qword ptr [rip + 0x32bfc70]          ; .data 0x5250d08
01F91098  48 8B 48 30                      mov     rcx, qword ptr [rax + 0x30]
01F9109C  48 8B 58 28                      mov     rbx, qword ptr [rax + 0x28]
01F910A0  F3 0F 59 05 6C DE A6 02          mulss   xmm0, dword ptr [rip + 0x2a6de6c]         ; .rdata 0x49fef14, hash 690881700
01F910A8  48 89 5D D0                      mov     qword ptr [rbp - 0x30], rbx
01F910AC  48 89 4D D8                      mov     qword ptr [rbp - 0x28], rcx
01F910B0  F3 44 0F 58 C0                   addss   xmm8, xmm0
01F910B5  48 85 C9                         test    rcx, rcx
01F910B8  74 03                            je      0x1f910bd
01F910BA  F0 FF 01                         lock inc dword ptr [rcx]
01F910BD  40 38 3D 89 FD 6A 03             cmp     byte ptr [rip + 0x36afd89], dil           ; .data 0x5640e4d, hash 1657672522
01F910C4  48 BE B1 DE 6F 09 CD FA 49 4C    movabs  rsi, 0x4c49facd096fdeb1
01F910CE  75 41                            jne     0x1f91111
01F910D0  48 8D 0D F9 26 7F 02             lea     rcx, [rip + 0x27f26f9]                    ; .rdata 0x47837d0, hash 2104234219
01F910D7  48 8B C7                         mov     rax, rdi
01F910DA  48 89 4C 24 30                   mov     qword ptr [rsp + 0x30], rcx
01F910DF  90                               nop
01F910E0  48 FF C0                         inc     rax
01F910E3  40 38 3C 08                      cmp     byte ptr [rax + rcx], dil
01F910E7  75 F7                            jne     0x1f910e0
01F910E9  F2 0F 10 44 24 30                movsd   xmm0, qword ptr [rsp + 0x30]
01F910EF  48 8D 54 24 40                   lea     rdx, [rsp + 0x40]
01F910F4  48 8B CE                         mov     rcx, rsi
01F910F7  F2 0F 11 44 24 40                movsd   qword ptr [rsp + 0x40], xmm0
01F910FD  89 44 24 38                      mov     dword ptr [rsp + 0x38], eax
01F91101  89 44 24 48                      mov     dword ptr [rsp + 0x48], eax
01F91105  E8 36 B5 30 FE                   call    0x29c640                                  ; hash 90379021
01F9110A  C6 05 3C FD 6A 03 01             mov     byte ptr [rip + 0x36afd3c], 1             ; .data 0x5640e4d, hash 1657672522
01F91111  48 8B 4B 40                      mov     rcx, qword ptr [rbx + 0x40]
01F91115  0F 57 F6                         xorps   xmm6, xmm6
01F91118  8B 43 4C                         mov     eax, dword ptr [rbx + 0x4c]
01F9111B  48 C1 E0 06                      shl     rax, 6
01F9111F  48 03 C1                         add     rax, rcx
01F91122  48 3B C8                         cmp     rcx, rax
01F91125  74 1C                            je      0x1f91143
01F91127  48 39 31                         cmp     qword ptr [rcx], rsi
01F9112A  74 0B                            je      0x1f91137
01F9112C  48 83 C1 40                      add     rcx, 0x40
01F91130  48 3B C8                         cmp     rcx, rax
01F91133  75 F2                            jne     0x1f91127
01F91135  EB 0C                            jmp     0x1f91143
01F91137  41 0F 28 C8                      movaps  xmm1, xmm8
01F9113B  E8 D0 65 E8 FE                   call    0xe17710                                  ; hash 2142967097
01F91140  0F 28 F0                         movaps  xmm6, xmm0
01F91143  48 8D 4D D0                      lea     rcx, [rbp - 0x30]
01F91147  E8 94 7C 2F FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
01F9114C  44 0F 28 84 24 F0 00 00 00       movaps  xmm8, xmmword ptr [rsp + 0xf0]
01F91155  0F 28 CE                         movaps  xmm1, xmm6
01F91158  0F 54 0D 41 10 A7 02             andps   xmm1, xmmword ptr [rip + 0x2a71041]       ; .rdata 0x4a021a0, hash 372969045
01F9115F  0F 2F 0D 6A DD A6 02             comiss  xmm1, dword ptr [rip + 0x2a6dd6a]         ; .rdata 0x49feed0, hash 681772242
01F91166  77 08                            ja      0x1f91170
01F91168  F3 0F 10 35 24 E3 A6 02          movss   xmm6, dword ptr [rip + 0x2a6e324]         ; .rdata 0x49ff494, hash 679281764
01F91170  F3 45 0F 59 8E 90 EB 06 00       mulss   xmm9, dword ptr [r14 + 0x6eb90]
01F91179  49 8D 4E 74                      lea     rcx, [r14 + 0x74]
01F9117D  F3 44 0F 59 CE                   mulss   xmm9, xmm6
01F91182  E8 F9 A7 80 01                   call    0x379b980                                 ; hash 4056026290
01F91187  F3 45 0F 58 4E 70                addss   xmm9, dword ptr [r14 + 0x70]
01F9118D  8B C7                            mov     eax, edi
01F9118F  49 8D 4E 74                      lea     rcx, [r14 + 0x74]
01F91193  F3 45 0F 11 4E 70                movss   dword ptr [r14 + 0x70], xmm9
01F91199  41 86 46 74                      xchg    byte ptr [r14 + 0x74], al
01F9119D  E8 9E A6 80 01                   call    0x379b840                                 ; hash 1301483273
01F911A2  F3 41 0F 10 46 70                movss   xmm0, dword ptr [r14 + 0x70]
01F911A8  41 BF FF FF FF FF                mov     r15d, 0xffffffff
01F911AE  41 8B C7                         mov     eax, r15d
01F911B1  F0 41 0F C0 46 74                lock xadd byte ptr [r14 + 0x74], al
01F911B7  0F 2F 05 D6 E2 A6 02             comiss  xmm0, dword ptr [rip + 0x2a6e2d6]         ; .rdata 0x49ff494, hash 679281764
01F911BE  0F 82 A0 00 00 00                jb      0x1f91264
01F911C4  49 8D 4E 74                      lea     rcx, [r14 + 0x74]
01F911C8  E8 73 A6 80 01                   call    0x379b840                                 ; hash 1301483273
01F911CD  F3 41 0F 10 4E 70                movss   xmm1, dword ptr [r14 + 0x70]
01F911D3  41 8B C7                         mov     eax, r15d
01F911D6  F0 41 0F C0 46 74                lock xadd byte ptr [r14 + 0x74], al
01F911DC  F3 0F 2C C9                      cvttss2si ecx, xmm1
01F911E0  81 F9 00 00 00 80                cmp     ecx, 0x80000000
01F911E6  74 1E                            je      0x1f91206
01F911E8  66 0F 6E C1                      movd    xmm0, ecx
01F911EC  0F 5B C0                         cvtdq2ps xmm0, xmm0
01F911EF  0F 2E C1                         ucomiss xmm0, xmm1
01F911F2  74 12                            je      0x1f91206
01F911F4  0F 14 C9                         unpcklps xmm1, xmm1
01F911F7  0F 50 C1                         movmskps eax, xmm1
01F911FA  83 E0 01                         and     eax, 1
01F911FD  2B C8                            sub     ecx, eax
01F911FF  66 0F 6E C9                      movd    xmm1, ecx
01F91203  0F 5B C9                         cvtdq2ps xmm1, xmm1
01F91206  49 8B 8E E8 00 00 00             mov     rcx, qword ptr [r14 + 0xe8]
01F9120D  4C 8B C7                         mov     r8, rdi
01F91210  F3 48 0F 2C F1                   cvttss2si rsi, xmm1
01F91215  48 8B 01                         mov     rax, qword ptr [rcx]
01F91218  8B D6                            mov     edx, esi
01F9121A  FF 90 00 01 00 00                call    qword ptr [rax + 0x100]
01F91220  49 8D 4E 74                      lea     rcx, [r14 + 0x74]
01F91224  E8 17 A6 80 01                   call    0x379b840                                 ; hash 1301483273
01F91229  F3 41 0F 10 76 70                movss   xmm6, dword ptr [r14 + 0x70]
01F9122F  F0 45 0F C0 7E 74                lock xadd byte ptr [r14 + 0x74], r15b
01F91235  49 8D 4E 74                      lea     rcx, [r14 + 0x74]
01F91239  E8 42 A7 80 01                   call    0x379b980                                 ; hash 4056026290
01F9123E  8B C6                            mov     eax, esi
01F91240  0F 57 C0                         xorps   xmm0, xmm0
01F91243  F3 48 0F 2A C0                   cvtsi2ss xmm0, rax
01F91248  8B C7                            mov     eax, edi
01F9124A  F3 0F 5C F0                      subss   xmm6, xmm0
01F9124E  F3 41 0F 11 76 70                movss   dword ptr [r14 + 0x70], xmm6
01F91254  41 86 46 74                      xchg    byte ptr [r14 + 0x74], al
01F91258  B8 01 00 00 00                   mov     eax, 1
01F9125D  41 87 86 E0 00 00 00             xchg    dword ptr [r14 + 0xe0], eax
01F91264  40 38 3D E4 FB 6A 03             cmp     byte ptr [rip + 0x36afbe4], dil           ; .data 0x5640e4f, hash 1951404910
01F9126B  48 BB 3D F8 C8 D1 C1 2A 36 D0    movabs  rbx, 0xd0362ac1d1c8f83d
01F91275  44 0F 28 8C 24 E0 00 00 00       movaps  xmm9, xmmword ptr [rsp + 0xe0]
01F9127E  0F 28 B4 24 00 01 00 00          movaps  xmm6, xmmword ptr [rsp + 0x100]
01F91286  4C 8B BC 24 10 01 00 00          mov     r15, qword ptr [rsp + 0x110]
01F9128E  75 41                            jne     0x1f912d1
01F91290  48 8D 0D B9 B6 5C 02             lea     rcx, [rip + 0x25cb6b9]                    ; .rdata 0x455c950, hash 2531002933
01F91297  48 8B C7                         mov     rax, rdi
01F9129A  48 89 4C 24 50                   mov     qword ptr [rsp + 0x50], rcx
01F9129F  90                               nop
01F912A0  48 FF C0                         inc     rax
01F912A3  40 38 3C 08                      cmp     byte ptr [rax + rcx], dil
01F912A7  75 F7                            jne     0x1f912a0
01F912A9  F2 0F 10 44 24 50                movsd   xmm0, qword ptr [rsp + 0x50]
01F912AF  48 8D 54 24 60                   lea     rdx, [rsp + 0x60]
01F912B4  48 8B CB                         mov     rcx, rbx
01F912B7  F2 0F 11 44 24 60                movsd   qword ptr [rsp + 0x60], xmm0
01F912BD  89 44 24 58                      mov     dword ptr [rsp + 0x58], eax
01F912C1  89 44 24 68                      mov     dword ptr [rsp + 0x68], eax
01F912C5  E8 76 B3 30 FE                   call    0x29c640                                  ; hash 90379021
01F912CA  C6 05 7E FB 6A 03 01             mov     byte ptr [rip + 0x36afb7e], 1             ; .data 0x5640e4f, hash 1951404910
01F912D1  48 8B D3                         mov     rdx, rbx
01F912D4  49 8B CE                         mov     rcx, r14
01F912D7  E8 14 3E 00 00                   call    0x1f950f0                                 ; hash 2584678520
01F912DC  B8 01 00 00 00                   mov     eax, 1
01F912E1  F0 41 0F B1 BE E0 00 00 00       lock cmpxchg dword ptr [r14 + 0xe0], edi
01F912EA  85 C0                            test    eax, eax
01F912EC  0F 84 33 02 00 00                je      0x1f91525
01F912F2  41 83 BE 28 01 03 00 00          cmp     dword ptr [r14 + 0x30128], 0
01F912FA  40 B7 01                         mov     dil, 1
01F912FD  0F 84 06 01 00 00                je      0x1f91409
01F91303  40 84 FF                         test    dil, dil
01F91306  0F 84 FD 00 00 00                je      0x1f91409
01F9130C  49 8B 8E E8 00 00 00             mov     rcx, qword ptr [r14 + 0xe8]
01F91313  49 8D B6 20 01 00 00             lea     rsi, [r14 + 0x120]
01F9131A  0F BF 06                         movsx   eax, word ptr [rsi]
01F9131D  48 8D 55 60                      lea     rdx, [rbp + 0x60]
01F91321  48 8D 04 40                      lea     rax, [rax + rax*2]
01F91325  48 8B 7C C6 10                   mov     rdi, qword ptr [rsi + rax*8 + 0x10]
01F9132A  48 8B 07                         mov     rax, qword ptr [rdi]
01F9132D  48 8B 98 20 01 00 00             mov     rbx, qword ptr [rax + 0x120]
01F91334  48 8B 01                         mov     rax, qword ptr [rcx]
01F91337  FF 90 F8 00 00 00                call    qword ptr [rax + 0xf8]
01F9133D  48 8B CF                         mov     rcx, rdi
01F91340  8B 10                            mov     edx, dword ptr [rax]
01F91342  FF D3                            call    rbx
01F91344  0F B6 F8                         movzx   edi, al
01F91347  3C 01                            cmp     al, 1
01F91349  75 0D                            jne     0x1f91358
01F9134B  48 8B CE                         mov     rcx, rsi
01F9134E  E8 4D 4B 00 00                   call    0x1f95ea0                                 ; hash 3512867966
01F91353  E9 A3 00 00 00                   jmp     0x1f913fb
01F91358  3C 02                            cmp     al, 2
01F9135A  0F 85 9B 00 00 00                jne     0x1f913fb
01F91360  41 83 BE 28 01 03 00 01          cmp     dword ptr [r14 + 0x30128], 1
01F91368  0F 86 8D 00 00 00                jbe     0x1f913fb
01F9136E  0F BF 06                         movsx   eax, word ptr [rsi]
01F91371  48 8D 55 68                      lea     rdx, [rbp + 0x68]
01F91375  48 8D 04 40                      lea     rax, [rax + rax*2]
01F91379  0F BF 4C C6 0A                   movsx   ecx, word ptr [rsi + rax*8 + 0xa]
01F9137E  48 8D 0C 49                      lea     rcx, [rcx + rcx*2]
01F91382  48 8B 4C CE 10                   mov     rcx, qword ptr [rsi + rcx*8 + 0x10]
01F91387  48 8B 01                         mov     rax, qword ptr [rcx]
01F9138A  FF 90 28 01 00 00                call    qword ptr [rax + 0x128]
01F91390  0F BF 0E                         movsx   ecx, word ptr [rsi]
01F91393  48 8B D8                         mov     rbx, rax
01F91396  48 8D 0C 49                      lea     rcx, [rcx + rcx*2]
01F9139A  48 8B 4C CE 10                   mov     rcx, qword ptr [rsi + rcx*8 + 0x10]
01F9139F  48 8B 11                         mov     rdx, qword ptr [rcx]
01F913A2  4C 8B 82 28 01 00 00             mov     r8, qword ptr [rdx + 0x128]
01F913A9  48 8D 54 24 20                   lea     rdx, [rsp + 0x20]
01F913AE  41 FF D0                         call    r8
01F913B1  8B 08                            mov     ecx, dword ptr [rax]
01F913B3  39 0B                            cmp     dword ptr [rbx], ecx
01F913B5  7D 44                            jge     0x1f913fb
01F913B7  0F BF 06                         movsx   eax, word ptr [rsi]
01F913BA  48 8D 14 40                      lea     rdx, [rax + rax*2]
01F913BE  48 8B 44 D6 10                   mov     rax, qword ptr [rsi + rdx*8 + 0x10]
01F913C3  48 89 45 90                      mov     qword ptr [rbp - 0x70], rax
01F913C7  48 8B 44 D6 18                   mov     rax, qword ptr [rsi + rdx*8 + 0x18]
01F913CC  48 89 45 98                      mov     qword ptr [rbp - 0x68], rax
01F913D0  48 85 C0                         test    rax, rax
01F913D3  74 03                            je      0x1f913d8
01F913D5  F0 FF 00                         lock inc dword ptr [rax]
01F913D8  48 8B CE                         mov     rcx, rsi
01F913DB  E8 C0 4A 00 00                   call    0x1f95ea0                                 ; hash 3512867966
01F913E0  41 B8 01 00 00 00                mov     r8d, 1
01F913E6  48 8D 55 90                      lea     rdx, [rbp - 0x70]
01F913EA  49 8B CE                         mov     rcx, r14
01F913ED  E8 FE 36 00 00                   call    0x1f94af0                                 ; hash 2682788900
01F913F2  48 8D 4D 90                      lea     rcx, [rbp - 0x70]
01F913F6  E8 E5 79 2F FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
01F913FB  41 83 BE 28 01 03 00 00          cmp     dword ptr [r14 + 0x30128], 0
01F91403  0F 85 FA FE FF FF                jne     0x1f91303
01F91409  41 83 BE 38 31 03 00 00          cmp     dword ptr [r14 + 0x33138], 0
01F91411  40 B7 01                         mov     dil, 1
01F91414  0F 84 0B 01 00 00                je      0x1f91525
01F9141A  66 0F 1F 44 00 00                nop     word ptr [rax + rax]
01F91420  40 84 FF                         test    dil, dil
01F91423  0F 84 FC 00 00 00                je      0x1f91525
01F91429  49 8B 8E E8 00 00 00             mov     rcx, qword ptr [r14 + 0xe8]
01F91430  49 8D B6 30 01 03 00             lea     rsi, [r14 + 0x30130]
01F91437  0F BF 06                         movsx   eax, word ptr [rsi]
01F9143A  48 8D 54 24 24                   lea     rdx, [rsp + 0x24]
01F9143F  48 8D 04 40                      lea     rax, [rax + rax*2]
01F91443  48 8B 7C C6 10                   mov     rdi, qword ptr [rsi + rax*8 + 0x10]
01F91448  48 8B 07                         mov     rax, qword ptr [rdi]
01F9144B  48 8B 98 20 01 00 00             mov     rbx, qword ptr [rax + 0x120]
01F91452  48 8B 01                         mov     rax, qword ptr [rcx]
01F91455  FF 90 F8 00 00 00                call    qword ptr [rax + 0xf8]
01F9145B  48 8B CF                         mov     rcx, rdi
01F9145E  8B 10                            mov     edx, dword ptr [rax]
01F91460  FF D3                            call    rbx
01F91462  0F B6 F8                         movzx   edi, al
01F91465  3C 01                            cmp     al, 1
01F91467  75 0D                            jne     0x1f91476
01F91469  48 8B CE                         mov     rcx, rsi
01F9146C  E8 AF 4B 00 00                   call    0x1f96020                                 ; hash 3073580093
01F91471  E9 A1 00 00 00                   jmp     0x1f91517
01F91476  3C 02                            cmp     al, 2
01F91478  0F 85 99 00 00 00                jne     0x1f91517
01F9147E  41 83 BE 38 31 03 00 01          cmp     dword ptr [r14 + 0x33138], 1
01F91486  0F 86 8B 00 00 00                jbe     0x1f91517
01F9148C  0F BF 06                         movsx   eax, word ptr [rsi]
01F9148F  48 8D 54 24 28                   lea     rdx, [rsp + 0x28]
01F91494  48 8D 04 40                      lea     rax, [rax + rax*2]
01F91498  0F BF 4C C6 0A                   movsx   ecx, word ptr [rsi + rax*8 + 0xa]
01F9149D  48 8D 0C 49                      lea     rcx, [rcx + rcx*2]
01F914A1  48 8B 4C CE 10                   mov     rcx, qword ptr [rsi + rcx*8 + 0x10]
01F914A6  48 8B 01                         mov     rax, qword ptr [rcx]
01F914A9  FF 90 28 01 00 00                call    qword ptr [rax + 0x128]
01F914AF  0F BF 0E                         movsx   ecx, word ptr [rsi]
01F914B2  48 8B D8                         mov     rbx, rax
01F914B5  48 8D 0C 49                      lea     rcx, [rcx + rcx*2]
01F914B9  48 8B 4C CE 10                   mov     rcx, qword ptr [rsi + rcx*8 + 0x10]
01F914BE  48 8B 11                         mov     rdx, qword ptr [rcx]
01F914C1  4C 8B 82 28 01 00 00             mov     r8, qword ptr [rdx + 0x128]
01F914C8  48 8D 54 24 2C                   lea     rdx, [rsp + 0x2c]
01F914CD  41 FF D0                         call    r8
01F914D0  8B 08                            mov     ecx, dword ptr [rax]
01F914D2  39 0B                            cmp     dword ptr [rbx], ecx
01F914D4  7D 41                            jge     0x1f91517
01F914D6  0F BF 06                         movsx   eax, word ptr [rsi]
01F914D9  48 8D 14 40                      lea     rdx, [rax + rax*2]
01F914DD  48 8B 44 D6 10                   mov     rax, qword ptr [rsi + rdx*8 + 0x10]
01F914E2  48 89 45 A0                      mov     qword ptr [rbp - 0x60], rax
01F914E6  48 8B 44 D6 18                   mov     rax, qword ptr [rsi + rdx*8 + 0x18]
01F914EB  48 89 45 A8                      mov     qword ptr [rbp - 0x58], rax
01F914EF  48 85 C0                         test    rax, rax
01F914F2  74 03                            je      0x1f914f7
01F914F4  F0 FF 00                         lock inc dword ptr [rax]
01F914F7  48 8B CE                         mov     rcx, rsi
01F914FA  E8 21 4B 00 00                   call    0x1f96020                                 ; hash 3073580093
01F914FF  45 33 C0                         xor     r8d, r8d
01F91502  48 8D 55 A0                      lea     rdx, [rbp - 0x60]
01F91506  49 8B CE                         mov     rcx, r14
01F91509  E8 E2 35 00 00                   call    0x1f94af0                                 ; hash 2682788900
01F9150E  48 8D 4D A0                      lea     rcx, [rbp - 0x60]
01F91512  E8 C9 78 2F FE                   call    0x288de0                                  ; hash 1228612078, 4224525254, 2988384290, ...
01F91517  41 83 BE 38 31 03 00 00          cmp     dword ptr [r14 + 0x33138], 0
01F9151F  0F 85 FB FE FF FF                jne     0x1f91420
01F91525  48 81 C4 20 01 00 00             add     rsp, 0x120
01F9152C  41 5E                            pop     r14
01F9152E  5F                               pop     rdi
01F9152F  5E                               pop     rsi
01F91530  5B                               pop     rbx
01F91531  5D                               pop     rbp
01F91532  C3                               ret
```

### kFillEnvironmentHash

`void Fill(environment, context)`: fills the environment context of the frame, the blended area parameters among it. Hooked.

| | |
|---|---|
| Source | `native\src\World.cpp:122` |
| Hash | 4266402138 |
| Secondary hash | `39cac961245aca53a9f5cafc43d7b4f42f1f105fe7f4bad258d0b3ee6dab895c` |
| Address list | `0001:00ea5a50` |
| RVA | `0xEA6A50` (`0x140EA6A50` at the preferred base) |
| Size | 340 bytes, 82 instructions |

Signature, at the function's start + 0x0:

```
48 89 5C 24 18 56 57 41 56 48 83 EC 30 F3 0F 10 91
```

```asm
00EA6A50  48 89 5C 24 18                   mov     qword ptr [rsp + 0x18], rbx
00EA6A55  56                               push    rsi
00EA6A56  57                               push    rdi
00EA6A57  41 56                            push    r14
00EA6A59  48 83 EC 30                      sub     rsp, 0x30
00EA6A5D  F3 0F 10 91 40 01 00 00          movss   xmm2, dword ptr [rcx + 0x140]
00EA6A65  4C 8B F2                         mov     r14, rdx
00EA6A68  48 8D 91 20 01 00 00             lea     rdx, [rcx + 0x120]
00EA6A6F  48 8B D9                         mov     rbx, rcx
00EA6A72  49 8B CE                         mov     rcx, r14
00EA6A75  E8 C6 0E 0F 00                   call    0xf97940                                  ; hash 3859621386
00EA6A7A  8B 83 44 01 00 00                mov     eax, dword ptr [rbx + 0x144]
00EA6A80  48 8D 4C 24 50                   lea     rcx, [rsp + 0x50]
00EA6A85  41 89 86 CC 01 00 00             mov     dword ptr [r14 + 0x1cc], eax
00EA6A8C  8B 83 48 01 00 00                mov     eax, dword ptr [rbx + 0x148]
00EA6A92  41 89 86 D0 01 00 00             mov     dword ptr [r14 + 0x1d0], eax
00EA6A99  8B 83 4C 01 00 00                mov     eax, dword ptr [rbx + 0x14c]
00EA6A9F  41 89 86 D4 01 00 00             mov     dword ptr [r14 + 0x1d4], eax
00EA6AA6  33 C0                            xor     eax, eax
00EA6AA8  48 89 44 24 50                   mov     qword ptr [rsp + 0x50], rax
00EA6AAD  FF 15 75 8B 3B 03                call    qword ptr [rip + 0x33b8b75]               ; .rdata 0x425f628
00EA6AB3  48 8B 44 24 50                   mov     rax, qword ptr [rsp + 0x50]
00EA6AB8  0F 57 C0                         xorps   xmm0, xmm0
00EA6ABB  48 2B 83 50 01 00 00             sub     rax, qword ptr [rbx + 0x150]
00EA6AC2  41 B8 02 00 00 00                mov     r8d, 2
00EA6AC8  F2 48 0F 2A C0                   cvtsi2sd xmm0, rax
00EA6ACD  F2 0F 5E 05 33 B3 09 04          divsd   xmm0, qword ptr [rip + 0x409b333]         ; .data 0x4f41e08, hash 3151104823
00EA6AD5  66 0F 5A C8                      cvtpd2ps xmm1, xmm0
00EA6AD9  F3 0F 10 05 FF EC E4 03          movss   xmm0, dword ptr [rip + 0x3e4ecff]         ; .data 0x4cf57e0
00EA6AE1  0F 2F C1                         comiss  xmm0, xmm1
00EA6AE4  F3 41 0F 10 8E B8 01 00 00       movss   xmm1, dword ptr [r14 + 0x1b8]
00EA6AED  0F 97 C0                         seta    al
00EA6AF0  41 88 86 5F 0F 00 00             mov     byte ptr [r14 + 0xf5f], al
00EA6AF7  8B 83 58 01 00 00                mov     eax, dword ptr [rbx + 0x158]
00EA6AFD  48 83 C3 48                      add     rbx, 0x48
00EA6B01  48 8B CB                         mov     rcx, rbx
00EA6B04  41 89 86 34 03 00 00             mov     dword ptr [r14 + 0x334], eax
00EA6B0B  E8 00 14 00 00                   call    0xea7f10                                  ; hash 1775641246
00EA6B10  48 8D B3 88 00 00 00             lea     rsi, [rbx + 0x88]
00EA6B17  48 8B CE                         mov     rcx, rsi
00EA6B1A  FF 15 28 8B 3B 03                call    qword ptr [rip + 0x33b8b28]               ; .rdata 0x425f648
00EA6B20  8B BB 80 00 00 00                mov     edi, dword ptr [rbx + 0x80]
00EA6B26  48 C1 E7 04                      shl     rdi, 4
00EA6B2A  48 03 FB                         add     rdi, rbx
00EA6B2D  48 3B DF                         cmp     rbx, rdi
00EA6B30  74 5B                            je      0xea6b8d
00EA6B32  48 89 6C 24 58                   mov     qword ptr [rsp + 0x58], rbp
00EA6B37  33 ED                            xor     ebp, ebp
00EA6B39  39 6B 0C                         cmp     dword ptr [rbx + 0xc], ebp
00EA6B3C  76 41                            jbe     0xea6b7f
00EA6B3E  66 90                            nop
00EA6B40  48 8B 0B                         mov     rcx, qword ptr [rbx]
00EA6B43  8B C5                            mov     eax, ebp
00EA6B45  48 C1 E0 06                      shl     rax, 6
00EA6B49  4C 8B 44 08 10                   mov     r8, qword ptr [rax + rcx + 0x10]
00EA6B4E  4D 85 C0                         test    r8, r8
00EA6B51  74 17                            je      0xea6b6a
00EA6B53  48 83 C0 18                      add     rax, 0x18
00EA6B57  49 8B D6                         mov     rdx, r14
00EA6B5A  48 03 C8                         add     rcx, rax
00EA6B5D  E8 EE 15 0F 00                   call    0xf98150                                  ; hash 3558877217
00EA6B62  84 C0                            test    al, al
00EA6B64  75 04                            jne     0xea6b6a
00EA6B66  FF C5                            inc     ebp
00EA6B68  EB 10                            jmp     0xea6b7a
00EA6B6A  44 8B C5                         mov     r8d, ebp
00EA6B6D  48 8D 54 24 20                   lea     rdx, [rsp + 0x20]
00EA6B72  48 8B CB                         mov     rcx, rbx
00EA6B75  E8 96 16 00 00                   call    0xea8210                                  ; hash 4265558139
00EA6B7A  3B 6B 0C                         cmp     ebp, dword ptr [rbx + 0xc]
00EA6B7D  72 C1                            jb      0xea6b40
00EA6B7F  48 83 C3 10                      add     rbx, 0x10
00EA6B83  48 3B DF                         cmp     rbx, rdi
00EA6B86  75 AF                            jne     0xea6b37
00EA6B88  48 8B 6C 24 58                   mov     rbp, qword ptr [rsp + 0x58]
00EA6B8D  48 8B CE                         mov     rcx, rsi
00EA6B90  48 8B 5C 24 60                   mov     rbx, qword ptr [rsp + 0x60]
00EA6B95  48 83 C4 30                      add     rsp, 0x30
00EA6B99  41 5E                            pop     r14
00EA6B9B  5F                               pop     rdi
00EA6B9C  5E                               pop     rsi
00EA6B9D  48 FF 25 AC 8A 3B 03             jmp     qword ptr [rip + 0x33b8aac]               ; .rdata 0x425f650
```

## Virtual tables

### kEnvironmentVtableHash

The virtual table of worldRuntimeSystemEnvironment.

| | |
|---|---|
| Source | `native\src\DebugView.cpp:38`, `native\src\World.cpp:116` |
| Hash | 705695411 |
| Secondary hash | `29133f1abb009db504c33161aaae8ee995cedb1033e07f2f75778c067d078f6c` |
| Address list | `0002:0030b988` |
| RVA | `0x456A988` (`0x14456A988` at the preferred base) |

Code refers to it in 2 places: `0xEA62D8`, `0xEA660F`.

Signature of code which refers to the table, with the `lea` at signature + 0x0:

```
48 8D 05 ?? ?? ?? ?? 48 89 01 48 8D 05 ?? ?? ?? ?? 48 89 59 30 48 89 59 38
```

The table is where that `lea` points: the address of the `lea` + 7 + the 32-bit number in its last four bytes. The code is in the function at `0xEA6290`:

```asm
00EA62D8  48 8D 05 A9 46 6C 03             lea     rax, [rip + 0x36c46a9]                    ; .rdata 0x456a988, kEnvironmentVtableHash
00EA62DF  48 89 01                         mov     qword ptr [rcx], rax
00EA62E2  48 8D 05 D7 77 56 03             lea     rax, [rip + 0x35677d7]                    ; .rdata 0x440dac0, hash 1586563000
00EA62E9  48 89 59 30                      mov     qword ptr [rcx + 0x30], rbx
00EA62ED  48 89 59 38                      mov     qword ptr [rcx + 0x38], rbx
```

### kWeatherVtableHash

The virtual table of the weather system.

| | |
|---|---|
| Source | `native\src\World.cpp:115` |
| Hash | 112137041 |
| Secondary hash | `bbc5242ceba58ef31d758eecd43ddaa4c804af9af123dba599267ac7c5ff49cc` |
| Address list | `0002:00434ba0` |
| RVA | `0x4693BA0` (`0x144693BA0` at the preferred base) |

Code refers to it in 2 places: `0x1756328`, `0x175658F`.

Signature of code which refers to the table, with the `lea` at signature + 0x0:

```
48 8D 05 ?? ?? ?? ?? 48 89 01 48 8D 05 ?? ?? ?? ?? 48 89 41 48 48 89 69 30
```

The table is where that `lea` points: the address of the `lea` + 7 + the 32-bit number in its last four bytes. The code is in the function at `0x17562E0`:

```asm
01756328  48 8D 05 71 D8 F3 02             lea     rax, [rip + 0x2f3d871]                    ; .rdata 0x4693ba0, kWeatherVtableHash
0175632F  48 89 01                         mov     qword ptr [rcx], rax
01756332  48 8D 05 F7 D9 F3 02             lea     rax, [rip + 0x2f3d9f7]                    ; .rdata 0x4693d30, hash 1895569757
01756339  48 89 41 48                      mov     qword ptr [rcx + 0x48], rax
0175633D  48 89 69 30                      mov     qword ptr [rcx + 0x30], rbp
```

### kTimeSystemVtableHash

The virtual table of gameTimeSystem.

| | |
|---|---|
| Source | `native\src\World.cpp:117` |
| Hash | 1763051579 |
| Secondary hash | `db50d8bf00705b4729fa22b1ed94a6c63346e7706517745c8a1837f5e834725d` |
| Address list | `0002:00525338` |
| RVA | `0x4784338` (`0x144784338` at the preferred base) |

Code refers to it in 2 places: `0x1F8F340`, `0x1F8F5BF`.

Signature of code which refers to the table, with the `lea` at signature + 0x0:

```
48 8D 05 ?? ?? ?? ?? 48 89 69 50 33 D2 48 89 69 58 41 B8 00 00 03 00
```

The table is where that `lea` points: the address of the `lea` + 7 + the 32-bit number in its last four bytes. The code is in the function at `0x1F8F2E0`:

```asm
01F8F340  48 8D 05 F1 4F 7F 02             lea     rax, [rip + 0x27f4ff1]                    ; .rdata 0x4784338, kTimeSystemVtableHash
01F8F347  48 89 69 50                      mov     qword ptr [rcx + 0x50], rbp
01F8F34B  33 D2                            xor     edx, edx
01F8F34D  48 89 69 58                      mov     qword ptr [rcx + 0x58], rbp
01F8F351  41 B8 00 00 03 00                mov     r8d, 0x30000
```
